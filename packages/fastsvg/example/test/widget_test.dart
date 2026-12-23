import 'dart:convert';

import 'package:fastsvg/fastsvg.dart';
import 'package:fastsvg_example/main.dart';
import 'package:fastsvg_example/demos/postcard.dart';
import 'package:fastsvg_example/demos/wave.dart';
import 'package:fastsvg_example/data/prints.dart';
import 'package:fastsvg_example/data/symbols.dart';
import 'package:fastsvg_example/data/alpine.dart';
import 'package:fastsvg_example/demos/archive.dart';
import 'package:fastsvg_example/demos/experiments.dart';
import 'package:fastsvg_example/demos/icons.dart';
import 'package:fastsvg_example/demos/morph.dart';
import 'package:fastsvg_example/services/remote_svg_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Exhibits compile without diagnostics', () {
    for (final source in [
      alpine,
      flower,
      stamp(),
      for (final demo in Experiment.values) demo.sample(),
      for (var i = 1; i <= 3; i++) ribbon(effect: i),
      textile(0, 1, 0, 2),
      for (final set in morphSets)
        for (final item in set.items) item.svg,
    ]) {
      final scene = FastSvgDocument.parse(source);
      final preview = source.length <= 120 ? source : source.substring(0, 120);
      expect(scene.diagnostics, isEmpty, reason: preview);
    }
  });
  test('Every bundled print decodes', () async {
    for (final name in archiveFiles.keys) {
      final xml = await rootBundle.loadString(pathFor(name));
      expect(FastSvgDocument.parse(xml).children, isNotEmpty, reason: name);
    }
  });
  for (final width in [360.0, 1024.0]) {
    testWidgets('Gallery, node overrides, editor and diagnostics at $width', (
      t,
    ) async {
      t.view.physicalSize = Size(width, 810);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const FastSvgShowcaseApp());
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Night'));
      await t.pumpAndSettle();
      expect(
        t
            .widgetList<FastSvg>(find.byType(FastSvg))
            .firstWhere((w) => w.controller != null)
            .controller!
            .tokens['--sky']!
            .argb,
        0xff16133e,
      );
      await t.tap(find.text('Tap to paint'));
      await t.pumpAndSettle();
      final art = find.byType(FastSvg);
      await t.tapAt(t.getCenter(art) - const Offset(10, 20));
      await t.pumpAndSettle();
      expect(find.text('#face'), findsOneWidget);
      await t.tap(find.byTooltip('Undo'));
      await t.pumpAndSettle();
      expect(find.text('Tap a petal'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.text('Playground'));
      await t.pumpAndSettle();
      await t.tap(find.text('Presets'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sandbox'));
      await t.pumpAndSettle();
      expect(find.textContaining('Blocked', findRichText: true), findsWidgets);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.code_off), findsOneWidget);
      await t.enterText(find.byType(TextField), flower);
      await t.pump(const Duration(milliseconds: 350));
      expect(find.byIcon(Icons.code_off), findsNothing);
    });
  }
  testWidgets('Icons work offline and load a pack on demand', (t) async {
    final client = MockClient(
      (req) async => http.Response(
        jsonEncode({
          'icons': {
            'rocket': {
              'body': '<circle cx="12" cy="12" r="9" fill="currentColor"/>',
            },
          },
        }),
        200,
      ),
    );
    addTearDown(client.close);
    await t.pumpWidget(
      FastSvgShowcaseApp(remoteRepository: RemoteSvgRepository(client: client)),
    );
    await t.tap(find.text('Icons'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Heart');
    await t.pumpAndSettle();
    await t.tap(find.text('Heart Pulse'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hierarchy'));
    await t.pumpAndSettle();
    expect(
      t.widget<FastSvg>(find.byType(FastSvg)).palette!.mode,
      FastSvgPaletteMode.hierarchical,
    );
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.text('Studio'));
    await t.pumpAndSettle();
    await t.tap(find.text('Lucide'));
    await t.pumpAndSettle();
    expect(find.text('rocket'), findsOneWidget);
  });

  testWidgets('A filter change opens as editable XML', (t) async {
    await t.pumpWidget(const MaterialApp(home: Effects(Experiment.silk)));
    await t.tap(find.text('Shadow'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Edit SVG'));
    await t.pumpAndSettle();
    final source = t.widget<TextField>(find.byType(TextField)).controller!.text;
    expect(source, contains('filter="url(#shadow)"'));
    expect(FastSvgDocument.parse(source).filters, isNotEmpty);
  });

  testWidgets(
    'The icon wave shares scenes and changes renderer during playback',
    (t) async {
      await t.pumpWidget(const MaterialApp(home: Wave()));
      final art = find.byType(FastSvg);
      expect(
        t.widgetList<FastSvg>(art).map((w) => w.scene).toSet(),
        hasLength(24),
      );
      await t.tap(find.byTooltip('Play'));
      await t.pump(const Duration(milliseconds: 200));
      await t.tap(find.text('Raster'));
      await t.pump();
      expect(
        t.widgetList<FastSvg>(art).map((w) => w.renderMode),
        everyElement(FastSvgRenderMode.raster),
      );
      await t.tap(find.text('Vector'));
      await t.pump();
      await t.tap(find.byTooltip('Pause'));
      await t.pumpAndSettle();
      expect(
        t.widgetList<FastSvg>(art).first.renderMode,
        FastSvgRenderMode.vector,
      );
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets('IconStudio toggles RTL mirroring with matchTextDirection', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(home: IconStudio('Palettes', semanticIcons[9].svg)),
    );
    await t.pumpAndSettle();

    final svgWidget = t.widget<FastSvg>(find.byType(FastSvg));
    expect(svgWidget.matchTextDirection, isTrue);

    await t.tap(find.byTooltip('Switch to RTL'));
    await t.pumpAndSettle();
    expect(find.byTooltip('Switch to LTR'), findsOneWidget);
  });

  testWidgets(
    'Archive and Compare share compiled scenes in FastSvgSceneCache',
    (t) async {
      FastSvgSceneCache.instance.clear();
      await t.pumpWidget(const MaterialApp(home: Scaffold(body: Archive())));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
      await t.pump();
      expect(FastSvgSceneCache.instance.length, greaterThan(0));

      await t.tap(find.text('Tiger'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
      expect(find.textContaining('paths'), findsOneWidget);
    },
  );

  for (final width in [320.0, 1080.0]) {
    testWidgets('Morph playback and endpoint editing at $width', (t) async {
      t.view.physicalSize = Size(width, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(theme: ThemeData.dark(), home: const MorphDemo()),
      );
      await t.tap(find.byTooltip('Auto cycle'));
      await t.pump(const Duration(milliseconds: 1000));
      expect(find.byTooltip('Pause cycle'), findsOneWidget);
      await t.tap(find.text('Scrub'));
      await t.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
      await t.tap(find.text('FROM'));
      await t.pumpAndSettle();
      await t.tap(find.text('Heart').first);
      await t.pumpAndSettle();
      expect(find.text('Heart'), findsNWidgets(2));
      await t.tap(find.byTooltip('Swap shapes'));
      await t.pumpAndSettle();
      expect(
        t.getCenter(find.text('Heart').last).dx,
        greaterThan(t.getCenter(find.byTooltip('Swap shapes')).dx),
      );
      await t.drag(
        find.byType(Slider),
        Offset(t.getSize(find.byType(Slider)).width, 0),
      );
      await t.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      await t.tap(find.text('Spring'));
      await t.pumpAndSettle();
      expect(find.byTooltip('Auto cycle'), findsOneWidget);
      expect(find.text('HEART'), findsOneWidget);
    });
  }
  testWidgets(
    'MorphDemo supports spring interruption, set switching, and scrub mode',
    (t) async {
      await t.pumpWidget(const MaterialApp(home: MorphDemo()));
      await t.pumpAndSettle();

      expect(find.byType(AnimatedFastSvgMorph), findsOneWidget);

      // Tap shapes rapidly to verify mid-flight spring interruption.
      await t.tap(find.text('Pause'));
      await t.pump(const Duration(milliseconds: 60));
      await t.tap(find.text('Star'));
      await t.pumpAndSettle();

      // Switch to Strokes (open paths + currentColor) and Weather (#id multi-layer).
      await t.tap(find.text('Strokes'));
      await t.pumpAndSettle();
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();

      await t.tap(find.text('Weather'));
      await t.pumpAndSettle();
      await t.tap(find.text('Moon'));
      await t.pumpAndSettle();

      // Switch to Scrub mode and verify FastSvgMorph + Slider.
      await t.tap(find.text('Scrub'));
      await t.pumpAndSettle();
      expect(find.byType(FastSvgMorph), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
