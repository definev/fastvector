import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Directory get _repoRoot {
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/benchmark/fastsvg/manifest.json').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Could not locate repo root from ${Directory.current}');
    }
    dir = parent;
  }
  return dir;
}

Future<Uint32List> _renderFlutter(
  FastSvgScene scene,
  int width,
  int height, {
  FastSvgDrawContext context = const FastSvgDrawContext(),
}) async {
  FlutterVectorImageCache? localCache;
  final handles = <FlutterVectorImageHandle>[];
  var effectiveCtx = context;
  if (scene.hasRasterImages && context.resolvedImages.isEmpty) {
    localCache = FlutterVectorImageCache();
    final resolved = <int, VectorImage>{};
    for (var i = 0; i < scene.images.length; i++) {
      final bytes = scene.images[i].encodedBytes;
      if (bytes == null) continue;
      final h = await localCache.decodeGpu(bytes);
      if (h != null) {
        h.pin();
        handles.add(h);
        resolved[i] = h.vectorImage;
      }
    }
    effectiveCtx = FastSvgDrawContext(
      currentColor: context.currentColor,
      tint: context.tint,
      tokens: context.tokens,
      idOverrides: context.idOverrides,
      classOverrides: context.classOverrides,
      palette: context.palette,
      strokeWidthScale: context.strokeWidthScale,
      resolvedImages: resolved,
    );
  }
  final recorder = ui.PictureRecorder();
  final uiCanvas = ui.Canvas(recorder);
  final vecCanvas = FlutterVectorCanvas(uiCanvas, imageCache: localCache);
  scene.draw(
    vecCanvas,
    viewport: Rect2D.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    context: effectiveCtx,
  );
  vecCanvas.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final surface = await FlutterPixelBridge.fromImage(image);
    try {
      return Uint32List.fromList(surface.buffer.typedList);
    } finally {
      surface.dispose();
    }
  } finally {
    image.dispose();
    for (final h in handles) {
      h.unpin();
    }
    localCache?.clear();
  }
}

double _meanChannelDiff(Uint32List a, Uint32List b) {
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    final pa = a[i], pb = b[i];
    if ((pa >>> 24) == 0 && (pb >>> 24) == 0) continue;
    for (var shift = 0; shift <= 24; shift += 8) {
      sum += (((pa >>> shift) & 255) - ((pb >>> shift) & 255)).abs();
    }
  }
  return sum / (a.length * 4);
}

final class _CountingPathFactory implements VectorPathFactory {
  _CountingPathFactory(this._inner);
  final VectorPathFactory _inner;
  int createCount = 0;

  @override
  VectorPath create() {
    createCount++;
    return _inner.create();
  }

  @override
  VectorPath combine(PathOp2D op, VectorPath a, VectorPath b) =>
      _inner.combine(op, a, b);
}

final class _CountingCanvas with VectorCanvasEffects implements VectorCanvas {
  _CountingCanvas(ui.Canvas canvas, this._countingPaths)
    : _inner = FlutterVectorCanvas(canvas);
  final FlutterVectorCanvas _inner;
  final _CountingPathFactory _countingPaths;

  @override
  VectorBackendCapabilities get capabilities => _inner.capabilities;

  @override
  VectorPathFactory get paths => _countingPaths;

  @override
  void save() => _inner.save();

  @override
  void restore() => _inner.restore();

  @override
  void clipRect(Rect2D rect) => _inner.clipRect(rect);

  @override
  void clipPath(VectorPath path) => _inner.clipPath(path);

  @override
  void saveLayer(Rect2D? bounds, VectorPaint paint) =>
      _inner.saveLayer(bounds, paint);

  @override
  void translate(double dx, double dy) => _inner.translate(dx, dy);

  @override
  void transform(Affine2D transform) => _inner.transform(transform);

  @override
  void drawRect(Rect2D rect, VectorPaint paint) => _inner.drawRect(rect, paint);

  @override
  void drawRoundedRect(
    Rect2D rect,
    double radius,
    VectorPaint paint, {
    double? radiusY,
  }) => _inner.drawRoundedRect(rect, radius, paint, radiusY: radiusY);

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) =>
      _inner.drawBezierPath(path, paint);

  @override
  void drawImageRect(
    VectorImage image,
    Rect2D src,
    Rect2D dst,
    VectorPaint paint,
  ) => _inner.drawImageRect(image, src, dst, paint);

  @override
  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) => _inner.drawPolyPath(path, paint, fillRule: fillRule);

  @override
  void saveBlurLayer(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY, {
    VectorColorFilter? colorFilter,
  }) => _inner.saveBlurLayer(bounds, sigmaX, sigmaY, colorFilter: colorFilter);

  @override
  void dispose() => _inner.dispose();
}

void main() {
  test(
    'CSS geometry, switch, pathLength and marker context paint on Flutter',
    () async {
      final scene = FastSvgDocument.parse('''
<svg width="16" height="8">
<style>switch > rect:first-child { width:4px; height:2px; fill:lime }</style>
<switch><rect transform="rotate(180)" transform-box="fill-box" transform-origin="center"/><rect width="16" height="8"/></switch>
<marker id="m" markerUnits="userSpaceOnUse" orient="100grad"><rect width="2" height="2" fill="context-stroke"/></marker>
<path stroke="red" stroke-width="2" d="M0 4H16" pathLength="4" stroke-dasharray="1 1" marker-end="url(#m)"/>
</svg>''');
      final pixels = await _renderFlutter(scene, 16, 8);
      expect(
        [pixels[1], pixels[65], pixels[70], pixels[95]],
        [0xff00ff00, 0xffff0000, 0, 0xffff0000],
      );
    },
  );

  testWidgets('root metadata labels respect explicit overrides and opt out', (
    tester,
  ) async {
    const svg =
        '<svg width="4" height="4"><title>A &amp; B</title><desc><![CDATA[Icon]]></desc><rect width="4" height="4"/></svg>';
    Future<void> show({String? label, bool exclude = false}) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FastSvg.string(
            svg,
            semanticsLabel: label,
            excludeFromSemantics: exclude,
            renderMode: FastSvgRenderMode.vector,
          ),
        ),
      );
      await tester.pump();
    }

    await show();
    expect(find.bySemanticsLabel('A & B\nIcon'), findsOneWidget);
    await show(label: 'Override');
    expect(find.bySemanticsLabel('Override'), findsOneWidget);
    await show(exclude: true);
    expect(find.bySemanticsLabel('A & B\nIcon'), findsNothing);
  });

  test('two-point subpaths have no fill, even with antialiasing', () async {
    for (final d in ['M2 4H14', 'M1 1L6 6', 'M1 1L6 6ZM2 4H14']) {
      final scene = FastSvgDocument.parse(
        '<svg width="16" height="8"><path d="$d"/></svg>',
      );
      for (final context in const [
        FastSvgDrawContext(),
        FastSvgDrawContext(tokens: {'--unused': Color32(0)}),
      ]) {
        expect(
          await _renderFlutter(scene, 16, 8, context: context),
          everyElement(0),
        );
      }
    }
  });

  test('square dots follow the tangent and stop before a partial gap', () async {
    final scene = FastSvgDocument.parse(
      '<svg width="20" height="20"><path stroke="black" stroke-width="8" '
      'stroke-linecap="square" stroke-dasharray="0 20" d="M6 6L16 16"/></svg>',
    );
    final pixels = await _renderFlutter(scene, 20, 20);
    expect(pixels[9 * 20 + 9], 0);
    expect(pixels[16 * 20 + 16], 0);
    expect(pixels[6 * 20 + 10] >>> 24, greaterThan(200));
  });
  test('overlapping dots are painted as a single translucent stroke', () async {
    final scene = FastSvgDocument.parse(
      '<svg width="16" height="8"><path stroke="black" stroke-width="6" '
      'stroke-linecap="round" stroke-opacity=".5" stroke-dasharray="0 2" d="M2 4H14"/></svg>',
    );
    final pixels = await _renderFlutter(scene, 16, 8);
    expect(pixels[4 * 16 + 7] >>> 24, closeTo(128, 1));
  });

  test(
    'Phase 2A/4 dual-backend parity: all 29 P0+P1+P2 fixtures (incl. logo, <image>, <pattern>) match between CPU and Flutter',
    () async {
      final root = _repoRoot;
      final manifest =
          jsonDecode(
                File(
                  '${root.path}/benchmark/fastsvg/manifest.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final fixtures = (manifest['fixtures'] as List)
          .cast<Map<String, dynamic>>();

      final cpuBackend = SoftwareVectorBackend(preferNative: true);
      try {
        var checked = 0;
        for (final entry in fixtures) {
          if (entry['expected'] != 'pass') continue;
          final id = entry['id'] as String;
          final w = entry['width'] as int;
          final h = entry['height'] as int;
          final svgFile = File('${root.path}/${entry['path']}');

          final scene = FastSvgDocument.parseBytes(
            svgFile.readAsBytesSync(),
            options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
          );

          final cpuSurface = scene.renderToSurface(cpuBackend, w, h);
          final cpuPixels = Uint32List.fromList(cpuSurface.buffer.typedList);
          cpuSurface.dispose();

          final fltPixels = await _renderFlutter(scene, w, h);
          final meanDiff = _meanChannelDiff(cpuPixels, fltPixels);
          expect(
            meanDiff,
            lessThan(2.0),
            reason:
                'CPU vs Flutter parity exceeded threshold for $id (mean=$meanDiff)',
          );
          checked++;
        }
        expect(checked, 29);
      } finally {
        cpuBackend.dispose();
      }
    },
  );

  test(
    'PR 10 gate: 1,000 currentColor redraws on Flutter reuse cached ui.Path (0 rebuilds)',
    () {
      final file = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/paint/15_current_color_icon.svg',
      );
      final scene = FastSvgDocument.parse(file.readAsStringSync());

      final probeRecorder = ui.PictureRecorder();
      final baseCanvas = FlutterVectorCanvas(ui.Canvas(probeRecorder));
      final countingFactory = _CountingPathFactory(baseCanvas.paths);
      baseCanvas.dispose();
      probeRecorder.endRecording().dispose();

      // First draw warms the per-geometry Expando<VectorPath> cache.
      {
        final rec = ui.PictureRecorder();
        final c = _CountingCanvas(ui.Canvas(rec), countingFactory);
        scene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 64, 64));
        c.dispose();
        rec.endRecording().dispose();
      }
      final createsAfterFirst = countingFactory.createCount;
      expect(createsAfterFirst, greaterThan(0));

      // 1,000 subsequent draws across 3 sizes & changing currentColor: 0 new paths!
      for (var i = 0; i < 1000; i++) {
        final size = (i % 3 == 0) ? 24.0 : (i % 3 == 1 ? 48.0 : 96.0);
        final color = Color32(0xFF000000 | ((i * 0x12345) & 0xFFFFFF));
        final rec = ui.PictureRecorder();
        final c = _CountingCanvas(ui.Canvas(rec), countingFactory);
        scene.draw(
          c,
          viewport: Rect2D.fromLTWH(0, 0, size, size),
          context: FastSvgDrawContext(currentColor: color),
        );
        c.dispose();
        rec.endRecording().dispose();
      }
      expect(countingFactory.createCount, createsAfterFirst);
    },
  );

  testWidgets(
    'FastSvg widget renders in vector and raster modes with semantics',
    (tester) async {
      final svg = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/paint/15_current_color_icon.svg',
      ).readAsStringSync();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: IconTheme(
            data: const IconThemeData(color: Color(0xFF00796B)),
            child: Row(
              children: [
                FastSvg.string(
                  svg,
                  width: 48,
                  height: 48,
                  semanticsLabel: 'Check icon',
                  renderMode: FastSvgRenderMode.vector,
                ),
                FastSvg.string(
                  svg,
                  width: 48,
                  height: 48,
                  tint: const Color(0xFFE53935),
                  renderMode: FastSvgRenderMode.raster,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.bySemanticsLabel('Check icon'), findsOneWidget);
    },
  );

  testWidgets(
    'FastSvgController repaints without widget rebuilds and onTapNode hits exact shapes',
    (tester) async {
      const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100">
  <style>
    :root { --accent: #2563EB; }
    .btn { fill: var(--accent); }
  </style>
  <rect id="left-btn" class="btn" x="0" y="0" width="45" height="100"/>
  <rect id="right-btn" class="btn" x="55" y="0" width="45" height="100"/>
</svg>''';
      final scene = FastSvgDocument.parse(svg);
      final controller = FastSvgController();
      addTearDown(controller.dispose);

      var parentBuilds = 0;
      FastSvgHitResult? lastHit;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (_) {
                parentBuilds++;
                return FastSvg.scene(
                  scene,
                  width: 100,
                  height: 100,
                  controller: controller,
                  onTapNode: (hit) => lastHit = hit,
                );
              },
            ),
          ),
        ),
      );
      expect(parentBuilds, 1);

      // Batch updates coalesce into a single repaint notification without rebuilding parent.
      var notifications = 0;
      controller.addListener(() => notifications++);
      controller.batch(() {
        controller.setToken('--accent', const Color(0xFFDC2626));
        controller.setIdOverride(
          'right-btn',
          const FastSvgNodeOverride(fill: Color32(0xFF10B981)),
        );
      });
      expect(notifications, 1);
      await tester.pump();
      expect(parentBuilds, 1);

      // Tap left and right buttons to verify hit-testing coordinates & IDs.
      await tester.tapAt(const Offset(20, 50));
      await tester.pump();
      expect(lastHit?.nodeId, 'left-btn');

      await tester.tapAt(const Offset(80, 50));
      await tester.pump();
      expect(lastHit?.nodeId, 'right-btn');

      // Hiding right-btn via controller causes tap at (80, 50) to miss.
      lastHit = null;
      controller.setIdOverride(
        'right-btn',
        const FastSvgNodeOverride(visible: false),
      );
      await tester.pump();
      await tester.tapAt(const Offset(80, 50));
      await tester.pump();
      expect(lastHit, isNull);
    },
  );
}
