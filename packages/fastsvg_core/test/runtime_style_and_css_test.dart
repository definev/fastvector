import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

int _pixelAt(PixelBufferSurface surf, int x, int y) =>
    surf.buffer.typedList[y * surf.width + x];

void main() {
  group('CSS <style> cascade & selectors', () {
    test(
      'supports classes, IDs, combinators, specificity, !important, and CDATA',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 20" width="60" height="20">
  <defs>
    <style><![CDATA[
      /* Comments & @-rules are handled cleanly */
      @media screen { .unused { fill: #000; } }
      rect { fill: #111111; }
      .box { fill: #FF0000; }
      #special.box { fill: #00FF00; }
      g.wrap > rect.child { fill: #0000FF; }
      .important-win { fill: #FFFF00 !important; }
    ]]></style>
  </defs>
  <rect id="special" class="box" x="0" y="0" width="20" height="20" fill="#999999"/>
  <g class="wrap">
    <rect class="child" x="20" y="0" width="20" height="20"/>
  </g>
  <rect class="important-win" x="40" y="0" width="20" height="20" style="fill:#222222"/>
</svg>''';
        final scene = FastSvgDocument.parse(
          svg,
          options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
        );
        expect(scene.diagnostics, isEmpty);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = scene.renderToSurface(backend, 60, 20);
        try {
          // #special.box beats presentation attr fill="#999999" and .box
          expect(_pixelAt(surf, 10, 10), 0xFF00FF00);
          // g.wrap > rect.child direct child combinator
          expect(_pixelAt(surf, 30, 10), 0xFF0000FF);
          // !important in <style> beats normal inline style="fill:#222222"
          expect(_pixelAt(surf, 50, 10), 0xFFFFFF00);
        } finally {
          surf.dispose();
          backend.dispose();
        }
      },
    );

    test(
      'CSS var(--token) works in fills, gradient stops, and filter floods with O(1) runtime override',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 20" width="60" height="20">
  <defs>
    <style>
      :root {
        --brand: #FF0000;
        --stop-a: #00FF00;
      }
      .themed { fill: var(--brand, #888888); }
    </style>
    <linearGradient id="g">
      <stop offset="0" stop-color="var(--stop-a, #000000)"/>
      <stop offset="1" stop-color="var(--stop-a, #000000)"/>
    </linearGradient>
    <filter id="f" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
      <feFlood flood-color="var(--flood-c, #0000FF)"/>
    </filter>
  </defs>
  <rect class="themed" x="0" y="0" width="20" height="20"/>
  <rect x="20" y="0" width="20" height="20" fill="url(#g)"/>
  <rect x="40" y="0" width="20" height="20" filter="url(#f)"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        expect(scene.defaultTokens['--brand'], const Color32(0xFFFF0000));
        expect(scene.defaultTokens['--stop-a'], const Color32(0xFF00FF00));

        final backend = SoftwareVectorBackend(preferNative: false);
        try {
          // Default tokens
          final defSurf = scene.renderToSurface(backend, 60, 20);
          expect(_pixelAt(defSurf, 10, 10), 0xFFFF0000);
          expect(_pixelAt(defSurf, 30, 10), 0xFF00FF00);
          expect(_pixelAt(defSurf, 50, 10), 0xFF0000FF);
          defSurf.dispose();

          // Runtime token override — zero reparse
          final ovSurf = scene.renderToSurface(
            backend,
            60,
            20,
            context: const FastSvgDrawContext(
              tokens: {
                '--brand': Color32(0xFF00FFFF),
                '--stop-a': Color32(0xFFFF00FF),
                '--flood-c': Color32(0xFFFFFF00),
              },
            ),
          );
          expect(_pixelAt(ovSurf, 10, 10), 0xFF00FFFF);
          expect(_pixelAt(ovSurf, 30, 10), 0xFFFF00FF);
          expect(_pixelAt(ovSurf, 50, 10), 0xFFFFFF00);
          ovSurf.dispose();
        } finally {
          backend.dispose();
        }
      },
    );
  });

  group('Runtime node overrides & SF-Symbols palettes', () {
    test(
      'idOverrides and classOverrides update fill, visibility, opacity, and transform',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 20" width="60" height="20">
  <rect id="a" class="item" x="0" y="0" width="20" height="20" fill="#FF0000"/>
  <rect id="b" class="item" x="20" y="0" width="20" height="20" fill="#00FF00"/>
  <rect id="c" x="40" y="0" width="20" height="20" fill="#0000FF"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = scene.renderToSurface(
          backend,
          60,
          20,
          context: FastSvgDrawContext(
            classOverrides: const {
              'item': FastSvgNodeOverride(fill: Color32(0xFFFFFF00)),
            },
            idOverrides: {
              // #id overrides .class
              'a': const FastSvgNodeOverride(fill: Color32(0xFF00FFFF)),
              // Hide #b
              'b': const FastSvgNodeOverride(visible: false),
              // Shift #c left into x=20..40
              'c': const FastSvgNodeOverride(
                transform: Affine2D(1, 0, 0, 1, -20, 0),
              ),
            },
          ),
        );
        try {
          expect(_pixelAt(surf, 10, 10), 0xFF00FFFF);
          expect(_pixelAt(surf, 30, 10), 0xFF0000FF);
          expect(_pixelAt(surf, 50, 10), 0x00000000);
        } finally {
          surf.dispose();
          backend.dispose();
        }
      },
    );

    test(
      'FastSvgPalette supports monochrome, hierarchical, and 3-color palette modes',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 20" width="60" height="20">
  <rect data-role="primary" x="0" y="0" width="20" height="20" fill="#111111"/>
  <rect data-role="secondary" x="20" y="0" width="20" height="20" fill="#222222"/>
  <rect class="tertiary" x="40" y="0" width="20" height="20" fill="#333333"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        try {
          final mono = scene.renderToSurface(
            backend,
            60,
            20,
            context: const FastSvgDrawContext(
              palette: FastSvgPalette.monochrome(Color32(0xFFFF0000)),
            ),
          );
          expect(_pixelAt(mono, 10, 10), 0xFFFF0000);
          expect(_pixelAt(mono, 30, 10), 0xFFFF0000);
          expect(_pixelAt(mono, 50, 10), 0xFFFF0000);
          mono.dispose();

          final hier = scene.renderToSurface(
            backend,
            60,
            20,
            context: const FastSvgDrawContext(
              palette: FastSvgPalette.hierarchical(
                Color32(0xFF0000FF),
                secondaryOpacity: 0.5,
                tertiaryOpacity: 0.25,
              ),
            ),
          );
          expect(_pixelAt(hier, 10, 10) >>> 24, 255);
          expect(_pixelAt(hier, 30, 10) >>> 24, inInclusiveRange(126, 129));
          expect(_pixelAt(hier, 50, 10) >>> 24, inInclusiveRange(62, 65));
          hier.dispose();

          final pal = scene.renderToSurface(
            backend,
            60,
            20,
            context: const FastSvgDrawContext(
              palette: FastSvgPalette.palette(
                primary: Color32(0xFFFF0000),
                secondary: Color32(0xFF00FF00),
                tertiary: Color32(0xFF0000FF),
              ),
            ),
          );
          expect(_pixelAt(pal, 10, 10), 0xFFFF0000);
          expect(_pixelAt(pal, 30, 10), 0xFF00FF00);
          expect(_pixelAt(pal, 50, 10), 0xFF0000FF);
          pal.dispose();
        } finally {
          backend.dispose();
        }
      },
    );
  });

  group('Vector hit-testing', () {
    test(
      'honors reverse paint order, transforms, clips, evenOdd holes, strokes, and overrides',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100">
  <defs>
    <clipPath id="half"><rect x="0" y="0" width="50" height="100"/></clipPath>
  </defs>
  <g id="country-vn">
    <rect id="bg" x="0" y="0" width="100" height="100" fill="#EEEEEE"/>
    <path id="donut" fill="#FF0000" fill-rule="evenodd"
      d="M10 10 H90 V90 H10 Z M30 30 H70 V70 H30 Z"/>
  </g>
  <rect id="clipped" x="40" y="10" width="40" height="20" clip-path="url(#half)" fill="#00FF00"/>
  <path id="wire" d="M10 95 H90" fill="none" stroke="#0000FF" stroke-width="6"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);

        // Inside clipped rect (x=45 <= 50) hits #clipped on top of #donut.
        final h1 = scene.hitTest(const Offset2D(45, 20));
        expect(h1?.nodeId, 'clipped');

        // Outside clip (x=60 > 50) skips #clipped and hits #donut underneath.
        final h2 = scene.hitTest(const Offset2D(60, 20));
        expect(h2?.nodeId, 'donut');
        expect(h2?.ancestorIds, ['country-vn']);

        // Inside evenOdd hole of #donut (50, 50) falls through to #bg!
        final h3 = scene.hitTest(const Offset2D(50, 50));
        expect(h3?.nodeId, 'bg');
        expect(h3?.nearestId, 'bg');

        // Stroke-only path hit test at (50, 95) hits #wire.
        final h4 = scene.hitTest(const Offset2D(50, 95));
        expect(h4?.nodeId, 'wire');

        // Hiding #clipped via runtime override falls through to #donut at (45, 20).
        final h5 = scene.hitTest(
          const Offset2D(45, 20),
          context: const FastSvgDrawContext(
            idOverrides: {'clipped': FastSvgNodeOverride(visible: false)},
          ),
        );
        expect(h5?.nodeId, 'donut');

        // hitTestAll returns stack in reverse paint order at (45, 20).
        final all = scene.hitTestAll(const Offset2D(45, 20));
        expect(all.map((e) => e.nodeId).toList(), ['clipped', 'donut', 'bg']);
      },
    );

    test(
      'currentColor stroke inside rotated+scaled group stays visible with _FlatDrawPlan',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40" width="40" height="40">
  <g transform="translate(20 20) rotate(45) scale(2)">
    <path d="M-5 -4 H5" fill="none" stroke="currentColor" stroke-width="2"/>
    <path d="M-5 -1 H5" fill="none" stroke="currentColor" stroke-width="2"/>
    <path d="M-5 2 H5" fill="none" stroke="currentColor" stroke-width="2"/>
    <path d="M-5 5 H5" fill="none" stroke="currentColor" stroke-width="2"/>
  </g>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = PixelBufferSurface(40, 40);
        final rec = _OffscreenCapableCanvas(backend, backend.openCanvas(surf));
        addTearDown(() {
          rec.dispose();
          surf.dispose();
          backend.dispose();
        });
        // Force GPU path (_FlatDrawPlan) via non-SoftwareVectorCanvas wrapper.
        scene.draw(
          rec,
          context: const FastSvgDrawContext(currentColor: Color32(0xFF123456)),
        );
        expect(rec.drawnStrokeColors, isNotEmpty);
        expect(rec.drawnStrokeColors.every((c) => c == 0xFF123456), isTrue);
      },
    );

    test(
      '<clipPath><use href="#group"/></clipPath> and feFlood/feDropShadow CSS vars work',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 20" width="60" height="20">
  <defs>
    <style>
      :root { --fcol: #FF0000; --fop: 0.5; }
    </style>
    <g id="clipGrp">
      <rect x="0" y="0" width="10" height="20"/>
    </g>
    <clipPath id="c"><use href="#clipGrp"/></clipPath>
    <filter id="fl" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
      <feFlood flood-color="var(--fcol)" flood-opacity="var(--fop)"/>
    </filter>
    <filter id="ds" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
      <feDropShadow dx="0" dy="0" stdDeviation="0" flood-color="var(--fcol)" flood-opacity="1"/>
    </filter>
  </defs>
  <rect x="0" y="0" width="20" height="20" fill="#00FF00" clip-path="url(#c)"/>
  <rect x="20" y="0" width="20" height="20" filter="url(#fl)"/>
  <rect x="40" y="0" width="20" height="20" filter="url(#ds)" fill="#0000FF"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = scene.renderToSurface(backend, 60, 20);
        addTearDown(() {
          surf.dispose();
          backend.dispose();
        });
        expect(_pixelAt(surf, 5, 10), 0xFF00FF00);
        expect(_pixelAt(surf, 15, 10), 0);
        expect((_pixelAt(surf, 30, 10) >>> 24), inInclusiveRange(126, 129));
        expect(
          (_pixelAt(surf, 30, 10) >> 16) & 0xFF,
          inInclusiveRange(126, 129),
        );
        expect(_pixelAt(surf, 50, 10), 0xFF0000FF);
      },
    );

    test(
      '_FilterExecutor memoizes diamond DAGs instead of dropping branches above 64 evals',
      () {
        // 8 chained feMerge nodes reusing previous result twice -> 2^8 = 256 evals without memo.
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" width="20" height="20">
  <defs>
    <filter id="dag" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
      <feFlood flood-color="#FF0000" result="r0"/>
      <feMerge result="r1"><feMergeNode in="r0"/><feMergeNode in="r0"/></feMerge>
      <feMerge result="r2"><feMergeNode in="r1"/><feMergeNode in="r1"/></feMerge>
      <feMerge result="r3"><feMergeNode in="r2"/><feMergeNode in="r2"/></feMerge>
      <feMerge result="r4"><feMergeNode in="r3"/><feMergeNode in="r3"/></feMerge>
      <feMerge result="r5"><feMergeNode in="r4"/><feMergeNode in="r4"/></feMerge>
      <feMerge result="r6"><feMergeNode in="r5"/><feMergeNode in="r5"/></feMerge>
      <feMerge result="r7"><feMergeNode in="r6"/><feMergeNode in="r6"/></feMerge>
      <feMerge><feMergeNode in="r7"/><feMergeNode in="r7"/></feMerge>
    </filter>
  </defs>
  <rect x="0" y="0" width="20" height="20" filter="url(#dag)"/>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = PixelBufferSurface(20, 20);
        final offCanvas = _OffscreenCapableCanvas(
          backend,
          backend.openCanvas(surf),
        );
        addTearDown(() {
          offCanvas.dispose();
          surf.dispose();
          backend.dispose();
        });
        scene.draw(offCanvas);
        expect(_pixelAt(surf, 10, 10), 0xFFFF0000);
      },
    );
  });
}

final class _OffscreenCapableCanvas implements VectorCanvas {
  _OffscreenCapableCanvas(this._backend, this._inner);

  final SoftwareVectorBackend _backend;
  final VectorCanvas _inner;
  final List<int> drawnStrokeColors = <int>[];

  @override
  VectorBackendCapabilities get capabilities => _inner.capabilities;
  @override
  VectorPathFactory get paths => _inner.paths;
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
    double radiusX,
    VectorPaint paint, {
    double? radiusY,
  }) => _inner.drawRoundedRect(rect, radiusX, paint, radiusY: radiusY);
  @override
  void drawCircle(Offset2D center, double radius, VectorPaint paint) =>
      _inner.drawCircle(center, radius, paint);
  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) {
    if (paint.style == VectorStyle.stroke) {
      drawnStrokeColors.add(paint.color.argb);
    }
    _inner.drawBezierPath(path, paint);
  }

  @override
  void drawBezierPathRun(
    List<VectorPath> paths,
    List<VectorPaint> paints,
    int start,
    int count,
  ) {
    for (var i = start; i < start + count; i++) {
      if (paints[i].style == VectorStyle.stroke) {
        drawnStrokeColors.add(paints[i].color.argb);
      }
    }
    _inner.drawBezierPathRun(paths, paints, start, count);
  }

  @override
  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) => _inner.drawPolyPath(path, paint, fillRule: fillRule);

  @override
  void drawGradient(
    VectorPath path,
    VectorGradient gradient,
    VectorPaint paint,
  ) => _inner.drawGradient(path, gradient, paint);
  @override
  void drawImageRect(
    VectorImage image,
    Rect2D src,
    Rect2D dst,
    VectorPaint paint,
  ) => _inner.drawImageRect(image, src, dst, paint);
  @override
  void drawImage(VectorImage image, Offset2D offset, VectorPaint paint) =>
      _inner.drawImage(image, offset, paint);
  @override
  VectorImage? renderOffscreenImage(
    int width,
    int height,
    VectorDraw draw, {
    Object? cacheKey,
  }) {
    final surf = PixelBufferSurface(width, height);
    final c = _backend.openCanvas(surf);
    try {
      draw(c);
    } finally {
      c.dispose();
    }
    try {
      return PixelVectorImage.fromPremultipliedBgra(
        width,
        height,
        surf.copyBgraBytes().buffer.asUint32List(),
      );
    } finally {
      surf.dispose();
    }
  }

  @override
  void compositeMatte(
    Rect2D bounds, {
    required VectorDraw content,
    required VectorDraw matte,
    MatteMode2D mode = MatteMode2D.alpha,
    VectorPaint? paint,
    bool isolateMatte = false,
  }) => _inner.compositeMatte(
    bounds,
    content: content,
    matte: matte,
    mode: mode,
    paint: paint,
    isolateMatte: isolateMatte,
  );

  @override
  void applyInnerShadow(
    Rect2D bounds,
    Offset2D offset,
    Color32 color,
    VectorDraw content, {
    VectorPaint? paint,
  }) => _inner.applyInnerShadow(bounds, offset, color, content, paint: paint);

  @override
  void applyBlur(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY,
    VectorDraw content,
  ) => _inner.applyBlur(bounds, sigmaX, sigmaY, content);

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
