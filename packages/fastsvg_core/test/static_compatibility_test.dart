import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

import 'adversarial_svg_test.dart' show pixels, scene;

void main() {
  test('viewport percentages stay independent of pathLength', () {
    final s = scene(
      '<g stroke-dasharray="10% 1" stroke-dashoffset="5%"><path d="M0 2H16" pathLength="4"/></g>',
    );
    final path =
        (s.children.single as SvgGroupNode).children.single as SvgShapeNode;
    expect(path.strokeDashArray!.first, closeTo(1.26491, .0001));
    expect(path.strokeDashArray!.last, 4);
    expect(path.strokeDashOffset, closeTo(.632455, .0001));
  });
  test('attribute operators, child positions and siblings compose', () {
    final p = pixels(r'''<style>
g > rect:first-child[data-tag^="abc"][data-tag$="xyz"]{fill:red}
g > rect + rect:nth-child(2n):not(.skip){fill:blue}
g > rect:first-child ~ rect:last-child[data-tag*="cd"][class~="ok"]{fill:lime}
</style><g><rect data-tag="abcxyz" width="4" height="8"/>
<rect x="4" width="4" height="8"/><circle/>
<rect class="skip ok" data-tag="bcde" x="8" width="4" height="8"/></g>''');
    expect([p[1], p[5], p[9]], [0xffff0000, 0xff0000ff, 0xff00ff00]);
  });
  test('switch chooses one eligible branch and preserves fallback', () {
    const svg =
        '<svg><switch><g requiredExtensions="unknown"/><g systemLanguage="en, vi" id="vi"/><g id="other"/></switch></svg>';
    String? branch(String? lang) =>
        (FastSvgDocument.parse(
                  svg,
                  options: SvgCompileOptions(systemLanguage: lang),
                ).children.single
                as SvgGroupNode)
            .children
            .single
            .id;
    expect(branch('vi-VN'), 'vi');
    expect(branch(null), 'other');
    expect(branch('fr'), 'other');
    expect(
      scene(
        '<switch><g display="none"/><rect width="2" height="3"/></switch>',
      ).hitTest(const Offset2D(1, 1)),
      isNull,
    );
  });
  test('pointer-events is inherited without suppressing paint', () {
    const body =
        '<g pointer-events="none"><rect width="16" height="8"/><circle id="dot" style="pointer-events:auto" cx="4" cy="4" r="2"/></g>';
    final s = scene(body);
    expect(s.hitTest(const Offset2D(1, 1)), isNull);
    expect(s.hitTest(const Offset2D(4, 4))?.nodeId, 'dot');
    expect(pixels(body)[0], 0xff000000);
  });
  test('image hits use local transformed bounds', () {
    final s = scene(
      '<image id="pic" href="data:image/svg+xml,%3Csvg%20width%3D%224%22%20height%3D%224%22%2F%3E" transform="translate(5 0)"/>',
    );
    expect(s.hitTest(const Offset2D(6, 2))?.nodeId, 'pic');
    expect(s.hitTest(const Offset2D(2, 2)), isNull);
  });
  test('CSS geometry, root em and viewport units', () {
    final p = pixels(
      '<style>rect{--size:50vw;x:25vmin;y:25vh;width:var(--size);height:1rem}</style><g font-size="8"><rect width="1"/></g>',
      root: 'font-size="4"',
    );
    expect([p[34], p[41], p[42], p[98]], [0xff000000, 0xff000000, 0, 0]);
    expect(pixels('<circle style="cx:50vmax;cy:4;r:2"/>')[72], 0xff000000);
  });
  test('fill-box, view-box and group origins affect paint and hits', () {
    for (final body in [
      '<rect x="2" width="4" height="8" style="transform-box:fill-box;transform-origin:center;transform:rotate(.5turn)"/>',
      '<g transform-box="fill-box" transform-origin="50% 50%" transform="rotate(180)"><rect x="2" width="4" height="8"/></g>',
      '<rect x="10" width="4" height="8" transform-origin="center" transform="rotate(180)"/>',
    ]) {
      expect(pixels(body)[3], 0xff000000);
      expect(scene(body).hitTest(const Offset2D(3, 3)), isNotNull);
    }
  });
  test('pathLength scales dash intervals and offset consistently', () {
    const body =
        '<path pathLength="4" stroke="red" stroke-width="2" stroke-dasharray="1 1" stroke-dashoffset=".5" d="M0 4H16"/>';
    final p = pixels(body);
    expect([p[65], p[67], p[71]], [0xffff0000, 0, 0xffff0000]);
    expect(scene(body).hitTest(const Offset2D(3, 4)), isNull);
  });
  test('marker context is scoped to the host, including runtime overrides', () {
    for (final unit in ['100grad', '.25turn']) {
      final body =
          '<marker id="m" orient="$unit" markerUnits="userSpaceOnUse"><rect width="2" height="1" fill="context-stroke"/><rect y="1" width="2" height="1" fill="context-fill"/></marker><path id="host" d="M0 2H6" stroke="red" fill="blue" marker-end="url(#m)"/>';
      final p = pixels(body);
      expect([p[53], p[52]], [0xffff0000, 0xff0000ff]);
      final backend = SoftwareVectorBackend(preferNative: false);
      final surface = scene(body).renderToSurface(
        backend,
        16,
        8,
        context: const FastSvgDrawContext(
          idOverrides: {
            'host': FastSvgNodeOverride(stroke: Color32(0xff00ff00)),
          },
        ),
      );
      try {
        expect(surface.buffer.typedList[53], 0xff00ff00);
      } finally {
        surface.dispose();
        backend.dispose();
      }
    }
  });
  test('unsupported selectors, filters and bad lengths produce diagnostics', () {
    const svg =
        '<svg><style>rect:hover{fill:red}</style><filter id="f"><feOffset in="FillPaint"/></filter><rect filter="url(#f)" width="10" height="10" pathLength="-1" stroke-linejoin="arcs"/></svg>';
    expect(
      FastSvgDocument.parse(svg).diagnostics.map((d) => d.attribute),
      containsAll(['style', 'in', 'pathLength', 'stroke-linejoin']),
    );
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
      ),
      throwsA(isA<SvgStrictException>()),
    );
  });

  test('CSS <style> rules apply to <mask> elements', () {
    final px = _render(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16">'
      '<style>#m{fill:white}</style>'
      '<defs><mask id="m"><rect width="16" height="16"/></mask></defs>'
      '<rect width="16" height="16" fill="#FF0000" mask="url(#m)"/>'
      '</svg>',
      16,
      16,
    );
    expect(_pixel(px, 16, 8, 8), 0xFFFF0000);
  });

  test(
    'feOffset percentage dx/dy under primitiveUnits=objectBoundingBox is not double-scaled',
    () {
      final px = _render(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
        '<defs><filter id="f" x="0" y="0" width="2" height="2" primitiveUnits="objectBoundingBox">'
        '<feOffset dx="50%" dy="0"/>'
        '</filter></defs>'
        '<rect x="10" y="10" width="40" height="40" fill="#FF0000" filter="url(#f)"/>'
        '</svg>',
        100,
        100,
      );
      // Original rect is x=10..50; +50% of 40 = +20 -> shifted to x=30..70.
      expect(_pixel(px, 100, 15, 30), 0);
      expect(_pixel(px, 100, 60, 30), 0xFFFF0000);
    },
  );

  test('hitTest ignores transparent FastSvgNodeOverride fill', () {
    final scene = FastSvgDocument.parse(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">'
      '<rect id="r" width="20" height="20" fill="#FF0000"/>'
      '</svg>',
    );
    expect(scene.hitTest(const Offset2D(10, 10))?.nodeId, 'r');
    expect(
      scene.hitTest(
        const Offset2D(10, 10),
        context: const FastSvgDrawContext(
          idOverrides: {'r': FastSvgNodeOverride(fill: Color32(0))},
        ),
      ),
      isNull,
    );
  });

  test('root <svg transform> clips content to viewport bounds', () {
    final scene = FastSvgDocument.parse(
      '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10" '
      'viewBox="0 0 10 10" transform="translate(5,0)">'
      '<rect x="1" y="1" width="8" height="8" fill="#FF0000"/>'
      '</svg>',
    );
    final backend = SoftwareVectorBackend();
    final surface = PixelBufferSurface(20, 10);
    final canvas = backend.openCanvas(surface);
    try {
      scene.draw(canvas, viewport: const Rect2D.fromLTWH(0, 0, 10, 10));
      final px = Uint32List.fromList(surface.buffer.typedList);
      // Pixel at x=7 is inside viewport; pixel at x=12 is outside viewport and must be clipped.
      expect(_pixel(px, 20, 7, 5), 0xFFFF0000);
      expect(_pixel(px, 20, 12, 5), 0);
    } finally {
      canvas.dispose();
      surface.dispose();
      backend.dispose();
    }
  });

  test(
    'nested data:image/svg+xml enforces DTD blocking and shared node budget',
    () {
      expect(
        () => FastSvgDocument.parse(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
          '<image width="10" height="10" href="data:image/svg+xml,%3C!DOCTYPE%20foo%3E%3Csvg%2F%3E"/>'
          '</svg>',
        ),
        throwsA(
          isA<SvgParseException>().having(
            (e) => e.diagnostic.code,
            'code',
            SvgDiagnosticCode.dtdBlocked,
          ),
        ),
      );
      expect(
        () => FastSvgDocument.parse(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">'
          '<image width="10" height="10" href="data:image/svg+xml,%3Csvg%3E%3Crect%2F%3E%3Crect%2F%3E%3Crect%2F%3E%3C%2Fsvg%3E"/>'
          '</svg>',
          options: const SvgCompileOptions(
            limits: SvgLimits(maxExpandedNodes: 2),
          ),
        ),
        throwsA(
          isA<SvgParseException>().having(
            (e) => e.diagnostic.code,
            'code',
            SvgDiagnosticCode.resourceLimitExceeded,
          ),
        ),
      );
    },
  );
}

Uint32List _render(String svg, int w, int h) {
  final doc = FastSvgDocument.parse(svg);
  final backend = SoftwareVectorBackend();
  final surface = doc.renderToSurface(backend, w, h);
  try {
    return Uint32List.fromList(surface.buffer.typedList);
  } finally {
    surface.dispose();
    backend.dispose();
  }
}

int _pixel(Uint32List pixels, int width, int x, int y) => pixels[y * width + x];
