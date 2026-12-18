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

  test(
    'cosmos.lottie has three distinct animations and three themes',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final bytes = Uint8List.sublistView(
        await rootBundle.load(DotLottieTab.asset),
      );
      final manifest = DotLottieManifest.fromBytes(bytes);
      expect(manifest.animationIds, ['Orbit', 'Rocket', 'Star']);
      final keys = <String>{};
      for (final id in manifest.animationIds) {
        final themes = manifest.themeIdsFor(id);
        expect(themes, ['Coral', 'Lagoon', 'Aurora']);
        for (final theme in themes) {
          final comp = FastLottieComposition.fromBytes(
            bytes,
            options: FastLottieOptions(
              animationId: id,
              style: FastLottieStyle(themeId: theme),
            ),
          );
          expect(comp.isStatic, isFalse);
          expect(keys.add(comp.contentKey), isTrue, reason: '$id / $theme');
        }
      }
    },
  );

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
    final orbit = await selected('Orbit', 'Coral');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    final frame = orbit.controller!.value;
    expect(frame, greaterThan(0));
    await tester.tap(find.text('Lagoon'));
    final lagoon = await selected('Orbit', 'Lagoon');
    expect(lagoon.controller!.value, frame);
    expect(lagoon.composition.contentKey, isNot(orbit.composition.contentKey));
    expect(lagoon.composition.sharesAnimationWith(orbit.composition), isTrue);
    expect(find.text('Compiles: 1'), findsOneWidget);
    await tester.tap(find.byTooltip('Body · Blue'));
    await tester.pump();
    final blue = await selected('Orbit', 'Lagoon');
    expect(colors(blue), {'body': 0x529aff});
    expect(blue.composition.contentKey, isNot(lagoon.composition.contentKey));
    expect(blue.controller!.value, frame);
    await tester.tap(find.byTooltip('Light · Mint'));
    await tester.pump();
    await tester.tap(find.text('Aurora'));
    await tester.pump();
    final custom = await selected('Orbit', 'Aurora');
    expect(colors(custom), {'body': 0x529aff, 'light': 0x49ebaf});
    expect(custom.composition.sharesAnimationWith(orbit.composition), isTrue);
    await tester.tap(find.byTooltip('Body · Blue'));
    await tester.pump();
    expect(colors((await selected('Orbit', 'Aurora'))), {'light': 0x49ebaf});
    await tester.tap(find.text('Reset colors'));
    await tester.pump();
    await tester.tap(find.text('Lagoon'));
    await tester.pump();
    final reset = await selected('Orbit', 'Lagoon');
    expect(reset.composition.contentKey, lagoon.composition.contentKey);
    expect(reset.controller!.value, frame);
    expect(find.text('Compiles: 1'), findsOneWidget);
    final scale = tester.widget<Slider>(
      find.byKey(const Key('dotlottie-scale')),
    );
    scale.onChanged!(.75);
    await tester.pump();
    final scaled = await selected('Orbit', 'Lagoon');
    expect(scaled.composition.contentKey, isNot(reset.composition.contentKey));
    expect(scaled.composition.sharesAnimationWith(orbit.composition), isTrue);
    expect(scaled.controller!.value, frame);
    expect(find.text('Compiles: 1'), findsOneWidget);
    scale.onChanged!(1);
    await tester.pump();
    await tester.tap(find.text('Rocket'));
    await tester.pump();
    await tester.tap(find.text('Star'));
    final star = await selected('Star', 'Lagoon');
    expect(star.controller!.value, 0);
    await tester.tap(find.text('Aurora'));
    await selected('Star', 'Aurora');
    await tester.tap(find.byTooltip('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(star.controller!.value, greaterThan(0));
    await tester.tap(find.byKey(const Key('dotlottie-progress')));
    await tester.pump();
    expect(star.controller!.value, closeTo(.5, .05));
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.text('Orbit'));
    await tester.pump();
    final cached = await selected('Orbit', 'Aurora');
    expect(cached.composition.sharesAnimationWith(orbit.composition), isTrue);
    expect(find.text('Compiles: 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'showcase tabs, credits, pipeline modes, and error diagnostics work cleanly',
    (tester) async {
      await tester.pumpWidget(const FastLottieExampleApp());
      await _pumpUntilFound(tester, find.text('Grinning Face'));

      // Tab 1: Sticker & UI Grid renders controls, filters, and author credits.
      expect(find.text('Showing 235 of 235 bundled assets.'), findsOneWidget);
      expect(find.text('Credits'), findsOneWidget);

      await tester.tap(find.text('Poster'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('0.5×'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Clear Cache'));
      await tester.pump(const Duration(milliseconds: 50));

      // Open Author Credits sheet and check upstream authors & licenses.
      await tester.tap(find.text('Credits'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Asset Credits & Open-Source Licenses'), findsOneWidget);
      expect(find.textContaining('Google LLC'), findsOneWidget);
      expect(find.textContaining('useAnimations'), findsWidgets);
      expect(find.textContaining('Airbnb'), findsWidgets);
      await tester.tap(find.text('Close'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Tab 2: Render Tiers, Frame Scrubber, and UnsupportedLottieException demo.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Render Tiers'),
        ),
      );
      await _pumpUntilFound(tester, find.text('Play Once'));
      expect(find.text('Tier B · Shared Raster'), findsOneWidget);

      await tester.ensureVisible(find.text('Tier C · Direct Vector'));
      await tester.tap(find.text('Tier C · Direct Vector'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('Vector PictureCache'), findsOneWidget);

      await tester.ensureVisible(find.text('Test Unsupported Feature'));
      await tester.pump();
      await tester.tap(find.text('Test Unsupported Feature'));
      await _pumpUntilFound(
        tester,
        find.textContaining(r'$.layers[0].shapes[1].ty'),
      );
      await tester.ensureVisible(find.text('Recover & Retry'));
      await tester.pump();
      expect(find.textContaining(r'$.layers[0].shapes[1].ty'), findsOneWidget);
      await tester.tap(find.text('Recover & Retry'));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 25));
      }
      expect(find.text('Recover & Retry'), findsNothing);

      // Tab 3: Playback Scope lifecycle feed.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Playback Scope'),
        ),
      );
      await _pumpUntilFound(tester, find.text('#1 · Grinning Face'));
      expect(find.text('All Hidden'), findsOneWidget);
      await tester.tap(find.text('All Hidden'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Hidden: 36'), findsOneWidget);

      await tester.tap(find.text('dotLottie'));
      await _pumpUntilFound(
        tester,
        find.byKey(const Key('dotlottie-progress')),
      );
      expect(find.text('cosmos.lottie'), findsOneWidget);
      expect(find.byType(FastLottie), findsOneWidget);

      // Dispose cleanly so workers and repeating timers tear down cleanly.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
