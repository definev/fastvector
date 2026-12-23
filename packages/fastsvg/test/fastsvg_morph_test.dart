import 'package:fastsvg/fastsvg.dart';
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

  group('AnimatedFastSvgMorph (implicit & interruptible)', () {
    testWidgets('animates on scene change and invokes onEnd when settled', (
      tester,
    ) async {
      var endCount = 0;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedFastSvgMorph.string(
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
            child: AnimatedFastSvgMorph.string(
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
          child: AnimatedFastSvgMorph.scene(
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
            child: AnimatedFastSvgMorph.string(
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
  });
}
