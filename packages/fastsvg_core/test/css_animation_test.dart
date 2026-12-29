import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

Uint32List _renderPixels(
  FastSvgScene scene, {
  int size = 48,
  FastSvgDrawContext context = const FastSvgDrawContext(),
}) {
  final backend = SoftwareVectorBackend();
  final surface = scene.renderToSurface(backend, size, size, context: context);
  final out = Uint32List.fromList(surface.buffer.typedList);
  surface.dispose();
  backend.dispose();
  return out;
}

int _countDifferentPixels(Uint32List a, Uint32List b) {
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) diff++;
  }
  return diff;
}

void main() {
  group('CSS Animation parsers and easing', () {
    test('parses cubic-bezier, keywords, steps, and var() fallback', () {
      expect(parseCssEasing('linear'), isA<CssLinearEasing>());
      expect(parseCssEasing('ease'), equals(CssEasing.ease));
      expect(parseCssEasing('ease-in-out'), equals(CssEasing.easeInOut));

      final cb = parseCssEasing('cubic-bezier(0.24, 1, 0.4, 1)')!;
      expect(cb.transform(0.0), closeTo(0.0, 1e-6));
      expect(cb.transform(1.0), closeTo(1.0, 1e-6));
      expect(cb.transform(0.5), greaterThan(0.75));

      final steps = parseCssEasing('steps(4, jump-end)')!;
      expect(steps.transform(0.0), closeTo(0.0, 1e-6));
      expect(steps.transform(0.24), closeTo(0.0, 1e-6));
      expect(steps.transform(0.26), closeTo(0.25, 1e-6));
      expect(steps.transform(0.76), closeTo(0.75, 1e-6));

      expect(
        parseCssEasing(
          'var(--ease-standard)',
          customProps: const {'--ease-standard': 'cubic-bezier(0.2, 0, 0, 1)'},
        ),
        equals(const CssCubicBezierEasing(0.2, 0, 0, 1)),
      );
      expect(parseCssEasing('var(--missing-ease)'), isNull);
    });

    test('parses animation shorthand with duration, easing, delay, infinite', () {
      final specs = parseCssAnimationSpecs(const {
        'animation':
            'icon-ai-pulse 550ms cubic-bezier(0.24, 1, 0.4, 1) 130ms, spin 2s linear infinite alternate',
      });
      expect(specs, hasLength(2));
      expect(specs[0].name, 'icon-ai-pulse');
      expect(specs[0].durationMs, 550.0);
      expect(specs[0].delayMs, 130.0);
      expect(specs[0].iterationCount, 1.0);
      expect(specs[0].easing, const CssCubicBezierEasing(0.24, 1, 0.4, 1));

      expect(specs[1].name, 'spin');
      expect(specs[1].durationMs, 2000.0);
      expect(specs[1].delayMs, 0.0);
      expect(specs[1].iterationCount, double.infinity);
      expect(specs[1].direction, CssAnimationDirection.alternate);
      expect(specs[1].easing, isA<CssLinearEasing>());
    });

    test('parses individual transforms and clip-path inset', () {
      final tr = parseCssTranslateProperty('-1.5px 2px')!;
      expect(tr.$1.value, closeTo(-1.5, 1e-6));
      expect(tr.$2.value, closeTo(2.0, 1e-6));

      final sc1 = parseCssScaleProperty('0.86')!;
      expect(sc1, (0.86, 0.86));
      final sc2 = parseCssScaleProperty('1 0.04')!;
      expect(sc2, (1.0, 0.04));

      final rot = parseCssRotateProperty('90deg')!;
      expect(rot, closeTo(math.pi / 2, 1e-6));

      final inset = parseCssClipInset('inset(0 100% 0 0)')!;
      final r = inset.resolveRect(const Rect2D.fromLTWH(2, 4, 20, 10));
      expect(r.isEmpty, isTrue);
      final insetOpen = parseCssClipInset('inset(0 50% 0 0)')!;
      final half = insetOpen.resolveRect(const Rect2D.fromLTWH(2, 4, 20, 10));
      expect(half.left, closeTo(2, 1e-6));
      expect(half.top, closeTo(4, 1e-6));
      expect(half.width, closeTo(10, 1e-6));
      expect(half.height, closeTo(10, 1e-6));
    });
  });

  group('CSS Animation scene compilation and rendering', () {
    test('autoplay CSS keyframes animate scale, rotate, and opacity', () {
      const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
  <style>
    .box {
      transform-box: view-box;
      transform-origin: 50% 50%;
      animation: pulse 1000ms linear infinite;
    }
    @keyframes pulse {
      50% { scale: 0.5; rotate: 45deg; opacity: 0.3; }
    }
  </style>
  <rect class="box" x="4" y="4" width="16" height="16" fill="#000"/>
</svg>
''';
      final scene = FastSvgDocument.parse(svg);
      expect(scene.hasAnimations, isTrue);
      expect(scene.hasAutoplayAnimations, isTrue);
      expect(scene.hasTriggeredAnimations, isFalse);
      expect(scene.hasInfiniteAnimations(), isTrue);
      expect(scene.animationDuration(), isNull);

      final pxStatic = _renderPixels(scene);
      final px0 = _renderPixels(
        scene,
        context: const FastSvgDrawContext(animationTime: Duration.zero),
      );
      final pxMid = _renderPixels(
        scene,
        context: const FastSvgDrawContext(
          animationTime: Duration(milliseconds: 500),
        ),
      );
      final pxEnd = _renderPixels(
        scene,
        context: const FastSvgDrawContext(
          animationTime: Duration(milliseconds: 1000),
        ),
      );

      expect(_countDifferentPixels(pxStatic, px0), 0);
      expect(_countDifferentPixels(px0, pxMid), greaterThan(100));
      expect(_countDifferentPixels(px0, pxEnd), 0);
    });

    test(
      'host trigger [data-gesture="play"] gates animation & respects reducedMotion',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-ai" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
.vi-icon-ai .vi-part-star { transform-box: view-box; transform-origin: 50% 50%; }
[data-gesture="play"] .vi-icon-ai .vi-part-star { animation: icon-ai-pulse 550ms cubic-bezier(0.24, 1, 0.4, 1); }
@keyframes icon-ai-pulse { 35% { scale: 0.5; } 70% { scale: 1.2; } }
@media (prefers-reduced-motion: reduce) { .vi-icon, .vi-icon * { animation: none !important; } }
</style>
  <rect class="vi-part-star" x="6" y="6" width="12" height="12" fill="currentColor"/>
</svg>
''';
        final scene = FastSvgDocument.parse(svg);
        expect(scene.diagnostics, isEmpty);
        expect(scene.hasAnimations, isTrue);
        expect(scene.hasAutoplayAnimations, isFalse);
        expect(scene.hasTriggeredAnimations, isTrue);
        expect(scene.disablesAnimationsOnReducedMotion, isTrue);
        expect(
          scene.animationDuration(triggerActive: true),
          const Duration(milliseconds: 550),
        );

        final pxIdle = _renderPixels(scene);
        final pxUntriggered = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 192),
            triggerActive: false,
          ),
        );
        final pxTriggered = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 192),
            triggerActive: true,
          ),
        );
        final pxReduced = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 192),
            triggerActive: true,
            reducedMotion: true,
          ),
        );
        final pxDone = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 600),
            triggerActive: true,
          ),
        );

        expect(_countDifferentPixels(pxIdle, pxUntriggered), 0);
        expect(_countDifferentPixels(pxIdle, pxTriggered), greaterThan(50));
        expect(_countDifferentPixels(pxIdle, pxReduced), 0);
        expect(_countDifferentPixels(pxIdle, pxDone), 0);
      },
    );

    test(
      'animates stroke-dashoffset inherited through <g> inside <mask> + root <svg> scale',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" class="vi-icon vi-icon-check_circle-solid" width="24" height="24" viewBox="0 0 24 24" fill="none">
<style>
.vi-icon-check_circle-solid { transform-origin: 50% 50%; }
[data-gesture="play"] .vi-icon-check_circle-solid { animation: icon-pop 550ms cubic-bezier(0.24, 1, 0.4, 1) 130ms; }
.vi-icon-check_circle-solid .vi-hole-check { stroke-dasharray: 14; }
[data-gesture="play"] .vi-icon-check_circle-solid .vi-hole-check { animation: icon-check-draw 550ms cubic-bezier(0.24, 1, 0.4, 1) 130ms; }
@keyframes icon-pop { 28% { scale: 0.7; } 60% { scale: 1.07; } }
@keyframes icon-check-draw { 0% { stroke-dashoffset: 14; } 80%, 100% { stroke-dashoffset: 0; } }
@media (prefers-reduced-motion: reduce) { .vi-icon, .vi-icon * { animation: none !important; } }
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
''';
        final scene = FastSvgDocument.parse(svg);
        expect(scene.diagnostics, isEmpty);
        expect(
          scene.animationDuration(triggerActive: true),
          const Duration(milliseconds: 680),
        );

        final pxRest = _renderPixels(scene);
        // During 130ms delay (fill-mode: none), icon stays at rest.
        final pxDelay = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 50),
            triggerActive: true,
          ),
        );
        // At 130ms (0% of draw), stroke-dashoffset=14 hides the checkmark cutout!
        final pxStart = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 130),
            triggerActive: true,
          ),
        );
        // At 284ms (~28% into 550ms), root scale is shrunk AND check partially drawn.
        final pxPop = _renderPixels(
          scene,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 284),
            triggerActive: true,
          ),
        );

        expect(_countDifferentPixels(pxRest, pxDelay), 0);
        expect(_countDifferentPixels(pxRest, pxStart), greaterThan(20));
        expect(_countDifferentPixels(pxStart, pxPop), greaterThan(100));
      },
    );

    test(
      'animates clip-path inset(...) and CSS transform skewX/scaleY/none',
      () {
        const picSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
<style>
.m { animation: reveal 1000ms linear; }
@keyframes reveal { 0% { clip-path: inset(0 100% 0 0); } 50%, 100% { clip-path: inset(0 0 0 0); } }
</style>
<rect class="m" x="2" y="2" width="20" height="20" fill="#000"/>
</svg>
''';
        final pic = FastSvgDocument.parse(picSvg);
        final px0 = _renderPixels(
          pic,
          context: const FastSvgDrawContext(animationTime: Duration.zero),
        );
        final px25 = _renderPixels(
          pic,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 250),
          ),
        );
        final px50 = _renderPixels(
          pic,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 500),
          ),
        );
        // At t=0 inset(0 100% 0 0) clips everything away -> all transparent.
        expect(px0.every((b) => b == 0), isTrue);
        expect(_countDifferentPixels(px0, px25), greaterThan(100));
        expect(_countDifferentPixels(px25, px50), greaterThan(100));

        const folderSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
<style>
.flap { transform-box: view-box; transform-origin: 15% 83.333%; opacity: 0; animation: flap 550ms cubic-bezier(0.24, 1, 0.4, 1); }
@keyframes flap {
  0% { transform: skewX(14deg) scaleY(1.35); }
  12% { opacity: 1; transform: skewX(14deg) scaleY(1.35); }
  70% { transform: none; }
  78% { opacity: 1; }
  100% { transform: skewX(14deg) scaleY(1.35); }
}
</style>
<rect class="flap" x="4" y="10" width="16" height="10" fill="#000"/>
</svg>
''';
        final folder = FastSvgDocument.parse(folderSvg);
        final f0 = _renderPixels(
          folder,
          context: const FastSvgDrawContext(animationTime: Duration.zero),
        );
        final fMid = _renderPixels(
          folder,
          context: const FastSvgDrawContext(
            animationTime: Duration(milliseconds: 250),
          ),
        );
        expect(f0.every((b) => b == 0), isTrue);
        expect(_countDifferentPixels(f0, fMid), greaterThan(100));
      },
    );

    test('parses and animates all 124 Vita icons if local corpus exists', () {
      final root = Directory('/Users/vsf-duongbd5-l/Downloads/vita-icons-svg');
      if (!root.existsSync()) return;

      var totalFiles = 0;
      var animatedCount = 0;
      var changedMidframeCount = 0;
      final diagnosticsFound = <String>[];

      for (final sub in const ['animated', 'animated-solid']) {
        final dir = Directory('${root.path}/$sub');
        if (!dir.existsSync()) continue;
        final files =
            dir
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.svg'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));

        for (final file in files) {
          totalFiles++;
          final source = file.readAsStringSync();
          final scene = FastSvgDocument.parse(source);
          if (scene.diagnostics.isNotEmpty) {
            diagnosticsFound.add(
              '$sub/${file.uri.pathSegments.last}: ${scene.diagnostics}',
            );
          }
          expect(
            scene.hasAnimations,
            isTrue,
            reason: '$sub/${file.uri.pathSegments.last} should have animations',
          );
          expect(
            scene.hasTriggeredAnimations,
            isTrue,
            reason: '$sub/${file.uri.pathSegments.last} should be triggered',
          );
          final dur = scene.animationDuration(triggerActive: true);
          expect(
            dur,
            isNotNull,
            reason:
                '$sub/${file.uri.pathSegments.last} should have finite duration',
          );
          animatedCount++;

          // Sample at rest and several timestamps to confirm movement.
          final rest = _renderPixels(scene, size: 32);
          var anyChange = false;
          final durMs = dur!.inMilliseconds;
          for (final frac in const [0.25, 0.4, 0.55, 0.7]) {
            final t = Duration(milliseconds: (durMs * frac).round());
            final frame = _renderPixels(
              scene,
              size: 32,
              context: FastSvgDrawContext(
                animationTime: t,
                triggerActive: true,
              ),
            );
            if (_countDifferentPixels(rest, frame) > 0) {
              anyChange = true;
              break;
            }
          }
          if (anyChange) changedMidframeCount++;
        }
      }

      // Print diagnostics summary if any.
      expect(totalFiles, 124);
      expect(animatedCount, 124);
      expect(changedMidframeCount, 124);
      // Only eye.svg has calc() on stroke-width if anything.
      expect(diagnosticsFound.length, lessThanOrEqualTo(2));
    });
  });
}
