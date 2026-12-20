import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

FastSvgScene scene(String body, {int w = 16, int h = 8, String root = ''}) =>
    FastSvgDocument.parse('<svg width="$w" height="$h" $root>$body</svg>');

// Exercise both the cached draw plan and the override executor. The unused
// token selects the latter without changing any paint.
Uint32List pixels(
  String body, {
  int w = 16,
  int h = 8,
  String root = '',
  bool native = false,
}) {
  final doc = scene(body, w: w, h: h, root: root);
  final backend = SoftwareVectorBackend(preferNative: native);
  Uint32List render(FastSvgDrawContext context) {
    final surface = doc.renderToSurface(backend, w, h, context: context);
    try {
      return Uint32List.fromList(surface.buffer.typedList);
    } finally {
      surface.dispose();
    }
  }

  try {
    final first = render(const FastSvgDrawContext());
    final second = render(
      const FastSvgDrawContext(tokens: {'--unused': Color32(0)}),
    );
    for (var i = 0; i < first.length; i++) {
      if (first[i] != second[i]) {
        fail(
          'Plans disagree at (${i % w},${i ~/ w}): ${first[i]} vs ${second[i]}',
        );
      }
    }
    return first;
  } finally {
    backend.dispose();
  }
}

const full = '<rect width="100%" height="100%"/>';
const stops = '<stop/><stop offset="1" stop-color="white"/>';
const ramp = '<rect width="100%" height="100%" fill="url(#g)"/>';
const line = 'fill="none" stroke="black" stroke-width="4"';

void main() {
  test(
    'XML validation checks skipped content and preserves UTF-16 offsets',
    () {
      const prefix = '<svg>\r\n<!--\u{1f310}';
      FastSvgDocument.parse(
        '$prefix\t\u0020\ud7ff\ue000\ufffd\u{10ffff}--></svg>',
      );
      for (final invalid in [
        ...List.generate(
          32,
          String.fromCharCode,
        ).where((c) => !'\t\r\n'.contains(c)),
        '\ud800',
        '\udfff',
        '\udc00\ud800',
        '\udbff\ue000',
        '\ufffe',
        '\uffff',
      ]) {
        expect(
          () => FastSvgDocument.parse('$prefix$invalid--></svg>'),
          throwsA(
            isA<SvgParseException>()
                .having(
                  (e) => e.diagnostic.code,
                  'code',
                  SvgDiagnosticCode.malformedXml,
                )
                .having((e) => e.diagnostic.line, 'line', 2)
                .having((e) => e.diagnostic.column, 'column', 7),
          ),
        );
      }
    },
  );

  for (final attrs in [
    'x="1" x="2"',
    'a="1"b="2"',
    'xmlns:q="a" xmlns:q="b"',
    'x="&#xD800;"',
    'x="&#1;"',
    'x="&#xFFFF;"',
    'x="&#+65;"',
  ]) {
    test('reject malformed XML $attrs', () {
      expect(
        () => scene('<g $attrs/>'),
        throwsA(
          isA<SvgParseException>().having(
            (e) => e.diagnostic.code,
            'code',
            SvgDiagnosticCode.malformedXml,
          ),
        ),
      );
    });
  }
  test('foreign attributes cannot replace SVG paint', () {
    expect(
      pixels(
        '<rect width="8" height="8" fill="red" q:fill="blue"/>',
        root: 'xmlns:q="urn:metadata"',
      )[0],
      0xffff0000,
    );
  });
  test('CSS local variables stay local', () {
    final p = pixels(
      '<g style="--ink:red"><rect width="8" height="8" fill="var(--ink)"/></g>'
      '<rect x="8" width="8" height="8" fill="var(--ink,blue)"/>',
    );
    expect([p[0], p[8]], [0xffff0000, 0xff0000ff]);
  });
  test('inherited currentColor follows the painted element', () {
    expect(
      pixels(
        '<g fill="currentColor"><rect color="red" width="4" height="4"/></g>',
      )[0],
      0xffff0000,
    );
  });
  test('root transform outside viewBox scale', () {
    const body = '<rect width="1" height="2"/>';
    const root = 'viewBox="0 0 8 4" transform="translate(3)"';
    final p = pixels(body, root: root);
    expect([p[0], p[3], p[4], p[6]], [0, 0xff000000, 0xff000000, 0]);
    expect(scene(body, root: root).hitTest(const Offset2D(3.5, 1)), isNotNull);
  });
  test('zero root viewBox disables rendering', () {
    expect(
      pixels(full.replaceAll('100%', '8'), root: 'viewBox="0 0 0 8"'),
      everyElement(0),
    );
  });
  test('root opacity applies once to overlapping children', () {
    expect(pixels('$full$full', root: 'opacity=".5"')[0] >>> 24, 128);
  });
  test('root display none suppresses descendants', () {
    expect(pixels(full, root: 'display="none"'), everyElement(0));
  });
  for (final xf in [
    'scare(2)',
    'translate(2) rotate(90 3)',
    'scale(2junk)',
    'translate(2) bogus(4)',
    'scale(1e308) scale(2)',
  ]) {
    test('invalid transform list is atomic: $xf', () {
      expect(
        scene('<g transform="$xf">$full</g>').children.single.transform,
        isNull,
      );
    });
  }
  test('matrix composition and rotation about a pivot', () {
    final xf = scene(
      '<g transform="translate(4,1) rotate(90,2,2) scale(2,1)">$full</g>',
    ).children.single.transform!;
    final pt = xf.transformPoint(const Offset2D(1, 1));
    expect(pt.dx, closeTo(7, 1e-10));
    expect(pt.dy, closeTo(3, 1e-10));
  });
  for (final d in [
    'L3 4H8V7Z',
    'M0,,0L1 1',
    'M0 0L1 2,',
    'M0 0l1e308 0 1e308 0',
  ]) {
    test('invalid path reports d: $d', () {
      expect(
        scene('<path d="$d"/>').diagnostics.any((e) => e.attribute == 'd'),
        isTrue,
      );
    });
  }
  test('Bézier extrema include the start but ignore unused moves', () {
    final b = scene('<path d="M99 99M2 1C2 9 10 9 10 1M-5 -5"/>')
        .geometries
        .single
        .getBounds();
    expect([b.left, b.top, b.right, b.bottom], [2, 1, 10, 7]);
  });
  test('smooth quadratic reflects only a preceding quadratic', () {
    final path = scene('<path d="M0 4Q2 0 4 4T8 4L9 4T13 4"/>')
        .geometries
        .single;
    expect(path.coordsView, [0, 4, 2, 0, 4, 4, 6, 8, 8, 4, 9, 4, 9, 4, 13, 4]);
    expect(path.getBounds().bottom, 6);
  });
  test('tiny arc radii expand to a finite semicircle', () {
    final path = scene('<path d="M2 5A1e-200 1e-200 0 0110 5"/>')
        .geometries
        .single;
    expect(path.coordsView.every((v) => v.isFinite), isTrue);
    expect(path.getBounds().top, closeTo(1, 1e-8));
  });
  test('open subpaths close for fill and preserve winding under reflection', () {
    for (final rule in ['evenodd', 'nonzero']) {
      for (final inner in ['M3 2H9V6H3', 'M3 2V6H9V2']) {
        final body =
            '<path transform="translate(16) scale(-1 1)" fill-rule="$rule" d="M1 1H12V7H1$inner"/>';
        final inside = rule == 'nonzero' && inner.contains('2H');
        expect(pixels(body)[4 * 16 + 10] != 0, inside);
        expect(scene(body).hitTest(const Offset2D(10, 4)) != null, inside);
      }
    }
  });
  test('moveto alone has no cap, zero-length segment has one', () {
    final p = pixels('<path $line stroke-linecap="round" d="M3 4M10 4h0"/>');
    expect([p[67], p[74]], [0, 0xff000000]);
  });
  test('dash gap covering the entire segment emits no stroke', () {
    expect(
      pixels(
        '<path $line stroke-dasharray="2 8" stroke-dashoffset="3" d="M1 4H6"/>',
      ),
      everyElement(0),
    );
  });
  test('zero dash sum resets inherited pattern', () {
    expect(
      pixels(
        '<g stroke-dasharray="2 8"><path $line stroke-dasharray="0 0" d="M1 4H15"/></g>',
      )[69],
      0xff000000,
    );
  });
  test('closed dash joins across the seam', () {
    const d = 'M3 3H11V7H3Z';
    for (final pattern in ['30 5', '9 9']) {
      expect(
        pixels('<path $line stroke-dasharray="$pattern" d="$d"/>')[17],
        0xff000000,
      );
    }
  });
  test('hit testing respects butt caps and dash gaps', () {
    final doc = scene('<path $line stroke-dasharray="3 3" d="M3 4H15"/>');
    for (final x in [2.0, 7.0]) {
      expect(doc.hitTest(Offset2D(x, 4)), isNull);
    }
  });
  test('miter limit switches a right angle to bevel below sqrt(2)', () {
    int corner(double limit) =>
        pixels('<path $line stroke-miterlimit="$limit" d="M3 7V3H10"/>')[17] >>>
        24;
    expect(corner(1.4), 0);
    expect(corner(1.42), 255);
  });
  for (final native in [false, true]) {
    test('round cap sagitta is measured in device pixels (native=$native)', () {
      final p = pixels(
        '<path transform="scale(100)" stroke="black" stroke-width=".4" stroke-linecap="round" d="M.3 .3H.5"/>',
        w: 80,
        h: 60,
        native: native,
      );
      // (17.5,17.5) lies well within the radius-20 cap centered at (30,30).
      expect(p[17 * 80 + 17] >>> 24, 255);
    });
    test(
      'half-pixel triangle coverage is independent of winding (native=$native)',
      () {
        int alpha(String d) =>
            pixels('<path d="$d"/>', w: 1, h: 1, native: native)[0] >>> 24;
        expect(alpha('M0 0H1V1'), 128);
        // Quantized twice-area 128*129, or 32.25 coverage units.
        expect(alpha('M0 0H.5V.50390625'), alpha('M0 0L.5 .50390625V0'));
      },
    );
    test('hard gradient stop at real pixel centers (native=$native)', () {
      final p = pixels(
        '<linearGradient id="g"><stop offset=".50045"/><stop offset=".50045" stop-color="white"/></linearGradient>$ramp',
        w: 8192,
        h: 1,
        native: native,
      );
      expect(p.indexOf(0xffffffff), 4100);
    });
  }
  test('degenerate gradient uses the last stop', () {
    expect(
      pixels('<linearGradient id="g" x2="0">$stops</linearGradient>$ramp')[0],
      0xffffffff,
    );
  });
  test('negative focal radius does not reach shader constructor', () {
    const body = '<radialGradient id="g" fr="-1">$stops</radialGradient>$ramp';
    expect(pixels(body), pixels(body.replaceFirst('-1', '0')));
    expect(scene(body).diagnostics.any((d) => d.attribute == 'fr'), isTrue);
  });
  test('gradient transform maps back through the non-square object box', () {
    final p = pixels(
      '<linearGradient id="g" gradientTransform="rotate(90 .5 .5)">$stops</linearGradient>$ramp',
    );
    expect(p[16 * 2 + 12] & 255, closeTo(255 * 2.5 / 8, 1));
  });
  test('percentage user-space gradient resolves per viewport', () {
    final p = pixels(
      '<linearGradient id="g" gradientUnits="userSpaceOnUse">$stops</linearGradient><svg width="4">$ramp</svg><svg x="4" width="12">$ramp</svg>',
    );
    expect(p[9] & 255, closeTo(255 * 5.5 / 12, 1));
  });
  test('clipPath transform composes with shape transform', () {
    final p = pixels(
      '<clipPath id="c" transform="translate(5)"><rect transform="scale(2)" width="2" height="4"/></clipPath><g clip-path="url(#c)">$full</g>',
    );
    expect([p[1], p[5], p[8], p[10]], [0, 0xff000000, 0xff000000, 0]);
  });
  test('clip-rule inherits from clipPath', () {
    expect(
      pixels(
        '<clipPath id="c" clip-rule="evenodd"><path d="M0 0H16V8H0ZM2 2H10V6H2Z"/></clipPath><g clip-path="url(#c)">$full</g>',
      )[68],
      0,
    );
  });
  test('clip siblings union even when wound oppositely', () {
    final p = pixels(
      '<clipPath id="c"><path d="M0 0H10V8H0Z"/><path d="M5 0V8H16V0Z"/></clipPath><g clip-path="url(#c)">$full</g>',
    );
    expect(p, everyElement(0xff000000));
  });
  for (final kind in ['clipPath', 'mask']) {
    test('$kind percentages resolve per viewport', () {
      final attr = kind == 'mask' ? 'mask' : 'clip-path';
      final applied = '<g $attr="url(#c)">$full</g>';
      final p = pixels(
        '<$kind id="c"><rect fill="white" width="50%" height="8"/></$kind><svg width="4">$applied</svg><svg x="4" width="12">$applied</svg>',
      );
      expect([p[1], p[3], p[9], p[10]], [0xff000000, 0, 0xff000000, 0]);
    });
  }
  test('luminance and alpha masks apply opacity once', () {
    for (final type in ['luminance', 'alpha']) {
      final p = pixels(
        '<mask id="m" mask-type="$type"><rect width="16" height="8" fill="red" opacity=".5"/></mask><g mask="url(#m)">$full</g>',
      );
      expect(p[0] >>> 24, closeTo(type == 'alpha' ? 128 : 128 * .2126, 1));
    }
  });
  test('cached use instances count toward expansion budget', () {
    const svg =
        '<svg><defs><g id="a">$full$full$full</g></defs><use href="#a"/><use href="#a"/></svg>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(
          limits: SvgLimits(maxExpandedNodes: 8),
        ),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  for (final native in [false, true]) {
    test(
      'two identical fractional contours obey winding before area integration (native=$native)',
      () {
        const contour = 'M0 0H.5V1H0Z';
        for (final rule in ['evenodd', 'nonzero']) {
          final p = pixels(
            '<path fill-rule="$rule" d="$contour$contour"/>',
            w: 1,
            h: 1,
            native: native,
          );
          expect(p[0] >>> 24, rule == 'evenodd' ? 0 : 128);
        }
      },
    );
    test(
      'oppositely wound disjoint half-pixels cannot cancel (native=$native)',
      () {
        final p = pixels(
          '<path d="M0 0H.5V1H0ZM.5 0V1H1V0Z"/>',
          w: 1,
          h: 1,
          native: native,
        );
        expect(p[0] >>> 24, 255);
      },
    );
    test('bow tie lobes cover half a pixel (native=$native)', () {
      expect(
        pixels('<path d="M0 0L1 1H0L1 0Z"/>', w: 1, h: 1, native: native)[0] >>>
            24,
        128,
      );
    });
  }
  test('adjacent gaps between path arguments are rejected', () {
    expect(scene('<path d="M0 0,,1 2"/>').diagnostics, isNotEmpty);
  });
  test('UTF-8 budget is identical for strings and bytes', () {
    const svg = '<svg id="猫"/>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: SvgCompileOptions(
          limits: SvgLimits(maxSourceBytes: svg.length),
        ),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('reference chains respect depth independently of XML nesting', () {
    const svg =
        '<svg><defs><use id="a" href="#b"/><use id="b" href="#c"/><rect id="c" width="1" height="1"/></defs><use href="#a"/></svg>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(limits: SvgLimits(maxDepth: 2)),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('basic geometry consumes segment budget', () {
    expect(
      () => FastSvgDocument.parse(
        '<svg>$full</svg>',
        options: const SvgCompileOptions(limits: SvgLimits(maxSegments: 2)),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('dash expansion is bounded independently of path verb count', () {
    final doc = FastSvgDocument.parse(
      '<svg width="16" height="8"><path $line d="M0 4H16" stroke-dasharray=".25 .25"/></svg>',
      options: const SvgCompileOptions(limits: SvgLimits(maxSegments: 16)),
    );
    final backend = SoftwareVectorBackend(preferNative: false);
    addTearDown(backend.dispose);
    expect(
      () => doc.renderToSurface(backend, 16, 8).dispose(),
      throwsA(
        isA<SvgParseException>().having(
          (e) => e.diagnostic.code,
          'code',
          SvgDiagnosticCode.resourceLimitExceeded,
        ),
      ),
    );
  });
  test('gradient stops declare currentColor dependencies', () {
    expect(
      scene(
        '<linearGradient id="g"><stop stop-color="currentColor"/></linearGradient>$ramp',
      ).usesCurrentColor,
      isTrue,
    );
  });
  test('root clip is applied to all children', () {
    final p = pixels(
      '<clipPath id="c"><rect width="4" height="8"/></clipPath>$full',
      root: 'clip-path="url(#c)"',
    );
    expect([p[2], p[5]], [0xff000000, 0]);
  });
  test('mask region crops in user space, even with an opaque matte', () {
    final p = pixels(
      '<mask id="m" maskUnits="userSpaceOnUse" x="4" y="0" width="4" height="8" mask-type="alpha">$full</mask><g mask="url(#m)">$full</g>',
    );
    expect([p[2], p[5], p[10]], [0, 0xff000000, 0]);
  });
  test('filter result lookup sees the latest preceding definition', () {
    final p = pixels(
      '<filter id="f"><feFlood result="a" flood-color="red"/><feFlood flood-color="blue"/><feOffset in="a" result="a"/></filter><g filter="url(#f)">$full</g>',
    );
    expect(p[0], 0xffff0000);
  });
  test('steep gradient interval preserves intermediate colors', () {
    final p = pixels(
      '<linearGradient id="g"><stop offset=".5"/><stop offset=".5002" stop-color="white"/></linearGradient>$ramp',
      w: 5000,
      h: 1,
    );
    expect(p[2500] & 255, closeTo(128, 1));
  });
  for (final entry in {
    'fill:red!important;fill:blue': 0xffff0000,
    '--Ink:blue;--ink:red;fill:var(--Ink)': 0xff0000ff,
    'fill:rgb(50%,0%,0%)': 0xff800000,
    'fill:rgb(1e308%,0%,0%)': 0xffff0000,
  }.entries) {
    test('inline style ${entry.key}', () {
      expect(
        pixels('<rect style="${entry.key}" width="8" height="8"/>')[0],
        entry.value,
      );
    });
  }
  test('physical quarter-millimeter units', () {
    expect(
      scene('<rect width="101.6Q" height="1"/>').geometries.single
          .getBounds()
          .width,
      closeTo(96, 1e-10),
    );
  });
  test('invalid CSS hue conversion cannot throw', () {
    expect(
      scene('<path d="M0 0H1V1" fill="hsl(1e308turn 100% 50%)"/>').diagnostics,
      isNotEmpty,
    );
  });
  test('user-space gradient length overflow is ignored', () {
    expect(
      pixels(
            '<linearGradient id="g" gradientUnits="userSpaceOnUse" x2="1e308in">$stops</linearGradient>$ramp',
          )[7] &
          255,
      closeTo(255 * 7.5 / 16, 1),
    );
  });
  test('source diagnostics use 1-based element locations', () {
    final d = FastSvgDocument.parse('<svg>\r\n  <path d="L0 0"/>\n</svg>')
        .diagnostics
        .single;
    expect([d.line, d.column], [2, 3]);
  });
  test('invalid raw control character is rejected', () {
    expect(
      () => scene('<g title="a\u0001b"/>'),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('foreign element cannot inject SVG content', () {
    expect(
      pixels('<q:rect width="8" height="8"/>', root: 'xmlns:q="urn:metadata"'),
      everyElement(0),
    );
  });
  test('namespace alias resolves local xlink references', () {
    expect(
      pixels(
        '<defs><rect id="r" width="2" height="2"/></defs><use l:href="#r"/>',
        root: 'xmlns:l="http://www.w3.org/1999/xlink"',
      )[0],
      0xff000000,
    );
  });
  test('root mask applies to whole image', () {
    expect(
      pixels(
        '<mask id="m"><rect fill="white" width="4" height="8"/></mask>$full',
        root: 'mask="url(#m)"',
      )[6],
      0,
    );
  });
  test('nested gradients retain CSS ancestry of the definition', () {
    expect(
      pixels(
        '<style>linearGradient > stop {stop-color:red}</style><linearGradient id="g"><stop/></linearGradient>$ramp',
      )[0],
      0xffff0000,
    );
  });
  test('hidden clip child contributes nothing', () {
    expect(
      pixels(
        '<clipPath id="c"><rect visibility="hidden" width="8" height="8"/></clipPath><g clip-path="url(#c)">$full</g>',
      ),
      everyElement(0),
    );
  });
  test('non-scaling stroke keeps gradient in user coordinates', () {
    const body =
        '<linearGradient id="g" gradientUnits="userSpaceOnUse" x2="8">$stops</linearGradient><path transform="scale(2)" vector-effect="non-scaling-stroke" d="M0 2H8" stroke-width="2" stroke="url(#g)"/>';
    expect(pixels(body)[4 * 16 + 7] & 255, closeTo(255 * 7.5 / 16, 1));
  });
  test('fractional dash endpoints under zoom track the actual curve', () {
    const body =
        '<path fill="none" stroke="black" stroke-width=".02" stroke-dasharray="5 2" transform="scale(100)" d="M0 .5Q.5 0 1 .5"/>';
    expect(pixels(body, w: 100, h: 64)[31 * 100 + 25] >>> 24, greaterThan(200));
  });
  test('filter primitive count is bounded before evaluation', () {
    const svg =
        '<svg><filter id="f"><feOffset/><feOffset/><feOffset/></filter><g filter="url(#f)">$full</g></svg>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(limits: SvgLimits(maxDepth: 2)),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('the same stylesheet result survives repeated ancestor choices', () {
    const body =
        '<style>svg > g.foo g g rect {fill:red} .absent g g g g rect {fill:blue}</style><g class="foo"><g><g><g><g>$full</g></g></g></g></g>';
    expect(pixels(body)[0], 0xffff0000);
  });
  test('prefixed SVG element uses its URI regardless of prefix spelling', () {
    expect(
      pixels(
        '<inkscape:rect width="8" height="8"/>',
        root: 'xmlns:inkscape="http://www.w3.org/2000/svg"',
      )[0],
      0xff000000,
    );
  });
  test('repeated use of percentages tolerates trailing whitespace', () {
    final p = pixels(
      '<defs><rect id="r" width="50% " height="8"/></defs><svg width="4"><use href="#r"/></svg><svg x="4" width="12"><use href="#r"/></svg>',
    );
    expect(p[9], 0xff000000);
  });
  test(
    'solid dash pattern never disappears across a closed seam under reflection',
    () {
      const path =
          '<path $line transform="translate(16) scale(-1 1)" d="M3 3H11V7H3Z"';
      expect(pixels('$path stroke-dasharray="50 3"/>'), pixels('$path/>'));
    },
  );
  test(
    'winding normalization keeps holes and does not affect stroke reuse',
    () {
      const d = 'M0 0H16V8H0ZM3 2H13V6H3Z';
      final p = pixels(
        '<path d="$d" fill-rule="evenodd" stroke="red" stroke-width="2"/>',
      );
      expect([p[66], p[70]], [0xffff0000, 0]);
    },
  );
  test('radial gradient transform translates the off-center focus', () {
    const body =
        '<radialGradient id="g" gradientUnits="userSpaceOnUse" cx="4.5" cy="3.5" fx="2.5" r="6" gradientTransform="translate(3 0)">$stops</radialGradient>$ramp';
    final p = pixels(body);
    expect(p[3 * 16 + 5] & 255, 0);
    expect(p[3 * 16 + 9] & 255, closeTo(127.5, 1));
  });
  test('a missing ancestor in a repeated descendant selector is bounded', () {
    final body =
        '<style>.missing ${"g " * 20}rect {fill:red}</style>${"<g>" * 40}$full${"</g>" * 40}';
    expect(pixels(body)[0], 0xff000000);
  });
  test('child selectors must match the immediate parent', () {
    const body =
        '<style>.a > .b > rect {fill:red}</style><g class="a"><g class="b"><g>$full</g></g></g>';
    expect(pixels(body)[0], 0xff000000);
  });
  test('a truncated final gap does not paint a terminal dot', () {
    const body =
        '<path stroke="black" stroke-width="2" stroke-linecap="round" stroke-dasharray="0 6" d="M2 4H11"/>';
    expect(pixels(body)[4 * 16 + 11], 0);
    expect(scene(body).hitTest(const Offset2D(11, 4)), isNull);
  });
  test('square dash dots are parallel to the path tangent', () {
    const body =
        '<path stroke="black" stroke-width="8" stroke-linecap="square" stroke-dasharray="0 20" d="M6 6L10 10"/>';
    // The dot is a diamond |x-6| + |y-6| <= 4 sqrt(2).
    final p = pixels(body, h: 12);
    expect(p[9 * 16 + 9], 0);
    expect(p[6 * 16 + 10] >>> 24, greaterThan(220));
    expect(scene(body, h: 12).hitTest(const Offset2D(10.5, 6)), isNotNull);
  });
  for (final native in [false, true]) {
    test(
      'coincident strokes cover the same fractional area once (native=$native)',
      () {
        const body = '<path stroke="black" stroke-width="1" d="M0 1H4M4 1H0"/>';
        expect(pixels(body, native: native)[1] >>> 24, 128);
      },
    );
    for (final cap in ['round', 'square']) {
      test(
        'zero segment and regular stroke cannot cancel ($cap, native=$native)',
        () {
          final body = '<path $line stroke-linecap="$cap" d="M2 4H14M8 4h0"/>';
          expect(pixels(body, native: native)[4 * 16 + 8], 0xff000000);
          expect(scene(body).hitTest(const Offset2D(8, 4)), isNotNull);
        },
      );
    }
    test('large translations preserve local geometry (native=$native)', () {
      const body =
          '<path transform="translate(-1000000000)" d="M1000000001 1h4v4h-4Z"/>';
      expect(pixels(body, native: native)[2 * 16 + 2], 0xff000000);
    });
  }
  test('zoomed curve interior hits agree with the analytic quadratic', () {
    const body = '<path transform="scale(100)" d="M0 0Q.5 .5 1 0Z"/>';
    // y = 100t(1-t) at t=.5. A 3-chord approximation peaks at 22.22.
    expect(pixels(body, w: 100, h: 55)[23 * 100 + 50], 0xff000000);
    expect(
      scene(body, w: 100, h: 55).hitTest(const Offset2D(50, 23)),
      isNotNull,
    );
  });
  test('zoomed curved clip uses device-space tolerance for hits', () {
    const body =
        '<clipPath id="c"><path d="M0 0Q.5 .5 1 0Z"/></clipPath><g clip-path="url(#c)" transform="scale(100)">$full</g>';
    expect(pixels(body, w: 100, h: 55)[23 * 100 + 50], 0xff000000);
    expect(
      scene(body, w: 100, h: 55).hitTest(const Offset2D(50, 23)),
      isNotNull,
    );
  });
  test('large translations retain accurate hit testing', () {
    const body =
        '<path transform="translate(-1000000000)" d="M1000000001 1h4v4h-4Z"/>';
    expect(scene(body).hitTest(const Offset2D(2, 2)), isNotNull);
  });
  test('tiny curves retain exact extrema independent of units', () {
    final b = scene(
      '<path d="M0 0Q1e-14 2e-14 2e-14 0C3e-14 -4e-14 4e-14 -4e-14 5e-14 0"/>',
    ).geometries.single.getBounds();
    expect(b.bottom, closeTo(1e-14, 1e-27));
    expect(b.top, closeTo(-3e-14, 1e-27));
  });
  test('gradient href depth is bounded even for sibling definitions', () {
    const svg =
        '<svg><linearGradient id="g" href="#b"/><linearGradient id="b" href="#c"/><linearGradient id="c"><stop/></linearGradient>$ramp</svg>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(limits: SvgLimits(maxDepth: 2)),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('clip expansion consumes the node budget', () {
    const svg =
        '<svg><clipPath id="c">$full$full$full</clipPath><g clip-path="url(#c)">$full</g></svg>';
    expect(
      () => FastSvgDocument.parse(
        svg,
        options: const SvgCompileOptions(
          limits: SvgLimits(maxExpandedNodes: 4),
        ),
      ),
      throwsA(isA<SvgParseException>()),
    );
  });
  test('gradient stops use color inherited from the definition', () {
    const body =
        '<defs color="red"><linearGradient id="g"><stop stop-color="currentColor"/></linearGradient></defs>$ramp';
    expect(pixels(body, root: 'color="blue"')[0], 0xffff0000);
  });
  test('gradient-local tokens shadow root tokens', () {
    const body =
        '<linearGradient id="g" style="--ink:red"><stop stop-color="var(--ink)"/></linearGradient>$ramp';
    expect(pixels(body, root: 'style="--ink:blue"')[0], 0xffff0000);
  });
  test('inline clip-path on a clipPath intersects its child geometry', () {
    const body =
        '<clipPath id="a"><rect width="4" height="8"/></clipPath><clipPath id="b" style="clip-path:url(#a)">$full</clipPath><g clip-path="url(#b)">$full</g>';
    expect(pixels(body)[6], 0);
    expect(scene(body).hitTest(const Offset2D(6, 2)), isNull);
  });
  test(
    'a missing paint server accepts one fallback, never an unbounded URL chain',
    () {
      final svg =
          '<svg><path fill="${"url(#missing) " * 5}red" d="M0 0H4V4Z"/></svg>';
      expect(
        FastSvgDocument.parse(svg).diagnostics
            .where((d) => d.code == SvgDiagnosticCode.unresolvedRef),
        hasLength(1),
      );
    },
  );
  test('malformed UTF-8 uses the same structured errors as malformed XML', () {
    expect(
      () => FastSvgDocument.parseBytes(Uint8List.fromList([0xc0, 0x80])),
      throwsA(
        isA<SvgParseException>().having(
          (e) => e.diagnostic.code,
          'code',
          SvgDiagnosticCode.malformedXml,
        ),
      ),
    );
  });
  test('a rejected curved dash restores the caller’s layer and transform', () {
    final doc = FastSvgDocument.parse(
      '<svg width="16" height="8"><g opacity=".5" transform="translate(3)">'
      '<path $line stroke-dasharray=".25 .25" d="M0 4Q8 6 16 4"/>'
      '</g></svg>',
      options: const SvgCompileOptions(limits: SvgLimits(maxSegments: 16)),
    );
    final backend = SoftwareVectorBackend();
    addTearDown(backend.dispose);
    final surface = PixelBufferSurface(24, 8);
    addTearDown(surface.dispose);
    final canvas = backend.openCanvas(surface);
    addTearDown(canvas.dispose);
    canvas.translate(1, 0);
    expect(() => doc.draw(canvas), throwsA(isA<SvgParseException>()));
    canvas.drawRect(const Rect2D.fromLTWH(20, 0, 1, 1), VectorPaint());
    expect(surface.buffer.typedList[21], 0xff000000);
  });
  test(
    'dash cycles below machine resolution fail with a resource diagnostic',
    () {
      expect(
        () =>
            pixels('<path $line stroke-dasharray="1e-30 1e-30" d="M0 4H16"/>'),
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
