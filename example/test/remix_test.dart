import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie_example/labs/remix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Remix edits the dancer without restarting its timeline', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Remix())));
    for (var i = 0; i < 80 && find.byTooltip('Mint').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 25));
    }
    FastLottie dancer() => tester.widget<FastLottie>(find.byType(FastLottie));
    final bindings = dancer().composition.bindings;
    expect(bindings.any((b) => b.path.first == 'cipa 2'), isTrue);
    expect(
      bindings.map((b) => b.originalRgb),
      containsAll([0xffdf0a, 0xffb403, 0xf27ad4, 0xe256bf]),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 230));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    final paused = dancer().controller!.value;
    expect(paused, greaterThan(0));
    await tester.tap(find.byTooltip('Mint'));
    await tester.pump();
    await tester.tap(find.byTooltip('Color keyframes'));
    await tester.pump();
    final before = dancer().composition;
    await tester.dragFrom(
      tester.getCenter(find.byType(FastLottie)),
      const Offset(50, 30),
    );
    await tester.pump();
    final after = dancer().composition;
    expect(dancer().controller!.value, paused);
    expect(after.sharesAnimationWith(before), isTrue);
    expect(after.contentKey, isNot(before.contentKey));
    expect(after.options.style.values.any((v) => v.frames.length == 3), isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
