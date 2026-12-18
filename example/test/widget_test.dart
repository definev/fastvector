import 'package:fastlottie/fastlottie.dart';
import 'package:fastlottie_example/main.dart';
import 'package:fastlottie_example/models/motion_sets.dart';
import 'package:fastlottie_example/models/sample_catalog.dart';
import 'package:fastlottie_example/tabs/dotlottie_tab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 80; i++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 25));
  }
}

void main() {
  test('Every motion icon animates and UI styles hit real slots', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final entry in motionSets.entries) {
      expect(entry.value, hasLength(24));
      for (final sample in entry.value) {
        final comp = await FastLottieComposition.loadAsset(
          sample.assetPath,
          options: const FastLottieOptions(indexProperties: true),
        );
        expect(comp.isStatic, isFalse, reason: sample.assetPath);
        if (entry.key == MotionSet.interface) {
          expect(
            comp.bindings.map((b) => b.slot),
            containsAll(['color.primary', 'style.outline.width']),
            reason: sample.id,
          );
        }
      }
    }
  });
  test('all 235 catalog assets decode and compile cleanly', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(sampleAnimations, hasLength(235));
    for (final sample in sampleAnimations) {
      final comp = await FastLottieComposition.loadAsset(sample.assetPath);
      expect(comp.width, greaterThan(0), reason: sample.assetPath);
      expect(comp.height, greaterThan(0), reason: sample.assetPath);
    }
  });

  test('reef.lottie has three distinct animations and three themes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bytes = Uint8List.sublistView(
      await rootBundle.load(DotLottieTab.asset),
    );
    final manifest = DotLottieManifest.fromBytes(bytes);
    expect(manifest.animationIds, ['Octopus', 'Crab', 'Whale']);
    final keys = <String>{};
    for (final id in manifest.animationIds) {
      final themes = manifest.themeIdsFor(id);
      expect(themes, ['Coral', 'Lagoon', 'Aurora']);
      for (final theme in themes) {
        final comp = FastLottieComposition.fromBytes(
          bytes,
          options: FastLottieOptions(
            animationId: id,
            indexProperties: true,
            style: FastLottieStyle(themeId: theme),
          ),
        );
        expect(comp.isStatic, isFalse);
        expect(
          comp.bindings.map((b) => b.slot),
          containsAll(['body', 'light', 'shade', 'accent']),
        );
        expect(keys.add(comp.contentKey), isTrue, reason: '$id / $theme');
      }
    }
  });

  testWidgets('dotLottie keeps the paused frame across theme changes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DotLottieTab())),
    );
    Future<FastLottie> selected(String id, String theme) async {
      final match = find.byWidgetPredicate(
        (w) =>
            w is FastLottie &&
            w.composition.options.animationId == id &&
            w.composition.options.style.themeId == theme,
      );
      await _pumpUntilFound(tester, match);
      return tester.widget<FastLottie>(match);
    }

    Map<String, num> colors(FastLottie w) => {
      for (final v in w.composition.options.style.values)
        v.target.names.single: v.samples.single,
    };
    final octopus = await selected('Octopus', 'Coral');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    final frame = octopus.controller!.value;
    expect(frame, greaterThan(0));
    await tester.tap(find.text('Lagoon'));
    final lagoon = await selected('Octopus', 'Lagoon');
    expect(lagoon.controller!.value, frame);
    expect(
      lagoon.composition.contentKey,
      isNot(octopus.composition.contentKey),
    );
    expect(lagoon.composition.sharesAnimationWith(octopus.composition), isTrue);
    expect(find.byTooltip('Compiles: 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Body · Blue'));
    await tester.pump();
    final blue = await selected('Octopus', 'Lagoon');
    expect(colors(blue), {'body': 0x529aff});
    expect(blue.composition.contentKey, isNot(lagoon.composition.contentKey));
    expect(blue.controller!.value, frame);
    await tester.tap(find.text('Light'));
    await tester.pump();
    await tester.tap(find.byTooltip('Light · Mint'));
    await tester.pump();
    await tester.tap(find.text('Aurora'));
    await tester.pump();
    final custom = await selected('Octopus', 'Aurora');
    expect(colors(custom), {'body': 0x529aff, 'light': 0x49ebaf});
    expect(custom.composition.sharesAnimationWith(octopus.composition), isTrue);
    await tester.tap(find.text('Body'));
    await tester.pump();
    await tester.tap(find.byTooltip('Body · Blue'));
    await tester.pump();
    expect(colors((await selected('Octopus', 'Aurora'))), {'light': 0x49ebaf});
    await tester.ensureVisible(find.byTooltip('Reset colors'));
    await tester.pump();
    await tester.tap(find.byTooltip('Reset colors'));
    await tester.pump();
    await tester.tap(find.text('Lagoon'));
    await tester.pump();
    final reset = await selected('Octopus', 'Lagoon');
    expect(reset.composition.contentKey, lagoon.composition.contentKey);
    expect(reset.controller!.value, frame);
    expect(find.byTooltip('Compiles: 1'), findsOneWidget);
    final scale = tester.widget<Slider>(
      find.byKey(const Key('dotlottie-scale')),
    );
    scale.onChanged!(.75);
    await tester.pump();
    final scaled = await selected('Octopus', 'Lagoon');
    expect(scaled.composition.contentKey, isNot(reset.composition.contentKey));
    expect(scaled.composition.sharesAnimationWith(octopus.composition), isTrue);
    expect(scaled.controller!.value, frame);
    expect(find.byTooltip('Compiles: 1'), findsOneWidget);
    scale.onChanged!(1);
    await tester.pump();
    await tester.drag(
      find.byKey(const Key('reef-player')),
      const Offset(-145, 0),
    );
    await tester.pump();
    await selected('Crab', 'Lagoon');
    await tester.tap(find.text('Whale'));
    final whale = await selected('Whale', 'Lagoon');
    expect(whale.controller!.value, 0);
    await tester.tap(find.text('Aurora'));
    await selected('Whale', 'Aurora');
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(whale.controller!.value, greaterThan(0));
    await tester.tap(find.byKey(const Key('dotlottie-progress')));
    await tester.pump();
    expect(whale.controller!.value, closeTo(.5, .05));
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.text('Octopus'));
    await tester.pump();
    final cached = await selected('Octopus', 'Aurora');
    expect(cached.composition.sharesAnimationWith(octopus.composition), isTrue);
    expect(find.byTooltip('Compiles: 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Browse, save and inspect a sticker on a phone', (tester) async {
    await tester.binding.setSurfaceSize(const Size(375, 812));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FastLottieExampleApp());
    await tester.tap(find.byTooltip('Pause previews'));
    await tester.pump();
    expect(find.byTooltip('Play previews'), findsOneWidget);
    await tester.tap(find.byTooltip('Credits'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Google Noto Emoji'), findsOneWidget);
    expect(find.text('Meteocons'), findsOneWidget);
    expect(find.text('Generative Icons'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.tap(find.text('Stickers').last);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Fox');
    await tester.pump();
    final fox = find.byKey(const ValueKey('emoji_1f98a'));
    await tester.longPress(fox);
    await tester.pump();
    await tester.tap(find.byTooltip('Favorites'));
    await tester.pump();
    await tester.tap(find.byTooltip('Poster'));
    await tester.pump();
    expect(find.byTooltip('Animate'), findsOneWidget);
    await tester.tap(fox);
    await _pumpUntilFound(tester, find.text('Split'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Split'));
    await tester.pump();
    expect(find.text('Raster'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Next frame'));
    await tester.pump();
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.byTooltip('Reverse playback'));
    await tester.pump();
    await tester.tap(find.text('Baked'));
    await tester.pump();
    await _pumpUntilFound(tester, find.byType(FastLottieView));
    expect(
      tester
          .widget<FastLottieView>(find.byType(FastLottieView))
          .player
          .rasterBytes,
      inInclusiveRange(1, 16 << 20),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });

  testWidgets('Icons support tap, wave, loop and style edits', (tester) async {
    await tester.pumpWidget(const FastLottieExampleApp());
    await tester.tap(find.text('Icons'));
    await tester.pump();
    await _pumpUntilFound(tester, find.byType(FastLottie));
    await tester.tap(find.text('Wave'));
    await tester.pump();
    await tester.tap(find.text('Fill'));
    await tester.pump();
    await tester.tap(find.text('Line'));
    await tester.pump();
    expect(find.text('Rainbow'), findsOneWidget);
    await tester.tap(find.text('UI'));
    await tester.pump();
    await _pumpUntilFound(
      tester,
      find.byWidgetPredicate(
        (w) => w is FastLottie && w.composition.width == 32,
      ),
    );
    final gift = find.byKey(const ValueKey('ui-gift'));
    await _pumpUntilFound(
      tester,
      find.descendant(of: gift, matching: find.byType(FastLottie)),
    );
    await tester.tap(gift);
    await tester.pump();
    expect(find.text('Gift'), findsOneWidget);
    await tester.tap(find.byTooltip('Pine'));
    await tester.pump();
    await tester.tap(find.text('Loop'));
    await tester.pump();
    await tester.tap(find.text('Tap'));
    await tester.pump();
    tester.widget<Slider>(find.byKey(const Key('icon-stroke'))).onChanged!(
      2.75,
    );
    await tester.pump();
    final icon = tester.widget<FastLottie>(
      find.descendant(of: gift, matching: find.byType(FastLottie)),
    );
    expect(icon.composition.options.style.values.last.samples.single, 2.75);
    await tester.tap(gift);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(icon.controller!.value, greaterThan(0));
    expect(
      icon.composition.options.style.values.first.samples.single,
      0x006b50,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Labs expose shared rendering and visibility policies', (
    tester,
  ) async {
    await tester.pumpWidget(const FastLottieExampleApp());
    await tester.tap(find.text('Labs'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Shared cache'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Shared cache'));
    await _pumpUntilFound(tester, find.text('Vector'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.text('Vector'));
    await tester.pump();
    await tester.tap(find.text('64'));
    await _pumpUntilFound(tester, find.byType(FastLottie));
    await tester.pump();
    final players = tester.widgetList<FastLottie>(find.byType(FastLottie));
    expect(players, hasLength(64));
    expect(players.map((p) => p.composition).toSet(), hasLength(1));
    await tester.tap(find.text('Clear cache'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Playback scope'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Playback scope'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('2 / 36'), findsOneWidget);
    await tester.tap(find.text('Hide all'));
    await tester.pump();
    expect(find.text('36'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Source errors recover and lenient mode surfaces warnings', (
    tester,
  ) async {
    await tester.pumpWidget(const FastLottieExampleApp());
    await tester.tap(find.text('Labs'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Source lab'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Source lab'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    await _pumpUntilFound(tester, find.textContaining('frames ·'));
    await tester.tap(find.text('Extra field'));
    await _pumpUntilFound(tester, find.text('Retry'));
    expect(find.textContaining(r'$.extra', findRichText: true), findsWidgets);
    await tester.tap(find.text('Lenient'));
    await _pumpUntilFound(
      tester,
      find.textContaining('Ignored extra metadata', findRichText: true),
    );
    expect(
      find.textContaining('Ignored extra metadata', findRichText: true),
      findsWidgets,
    );
    await tester.tap(find.text('Reset'));
    await tester.pump();
    await _pumpUntilFound(tester, find.textContaining('frames ·'));
    expect(find.textContaining(r'$.extra', findRichText: true), findsNothing);
    await tester.tap(find.text('URL'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'bad-link');
    await tester.tap(find.text('Run'));
    await tester.pump();
    expect(
      find.textContaining('Enter an HTTPS URL', findRichText: true),
      findsWidgets,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
