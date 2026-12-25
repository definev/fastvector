import 'dart:convert';
import 'dart:io';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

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

void main() {
  group('Security sandbox & error fixtures (PR 08/09)', () {
    test('23_malformed_xml rejects malformed XML with line/col', () {
      final file = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/23_malformed_xml.svg',
      );
      expect(
        () => FastSvgDocument.parse(file.readAsStringSync()),
        throwsA(
          isA<SvgParseException>().having(
            (e) => e.diagnostic.code,
            'code',
            SvgDiagnosticCode.malformedXml,
          ),
        ),
      );
    });

    test('24_dtd_entity_blocked rejects DTD / XXE entity declarations', () {
      final file = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/24_dtd_entity_blocked.svg',
      );
      expect(
        () => FastSvgDocument.parse(file.readAsStringSync()),
        throwsA(
          isA<SvgParseException>().having(
            (e) => e.diagnostic.code,
            'code',
            SvgDiagnosticCode.dtdBlocked,
          ),
        ),
      );
    });

    test('25_use_cycle detects <use> reference cycles safely', () {
      final file = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/25_use_cycle.svg',
      );
      final scene = FastSvgDocument.parse(file.readAsStringSync());
      expect(
        scene.diagnostics.any((d) => d.code == SvgDiagnosticCode.cycleDetected),
        isTrue,
      );
      expect(
        () => FastSvgDocument.parse(
          file.readAsStringSync(),
          options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
        ),
        throwsA(isA<SvgStrictException>()),
      );
    });

    test('26_gradient_href_cycle detects cyclic gradient href safely', () {
      final file = File(
        '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/26_gradient_href_cycle.svg',
      );
      final scene = FastSvgDocument.parse(file.readAsStringSync());
      expect(
        scene.diagnostics.any((d) => d.code == SvgDiagnosticCode.cycleDetected),
        isTrue,
      );
    });

    test(
      '27_script_and_external_blocked flags script, onclick, and external href',
      () {
        final file = File(
          '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/27_script_and_external_blocked.svg',
        );
        final scene = FastSvgDocument.parse(file.readAsStringSync());
        final codes = scene.diagnostics.map((d) => d.code).toSet();
        expect(codes, contains(SvgDiagnosticCode.scriptBlocked));
        expect(codes, contains(SvgDiagnosticCode.eventHandlerBlocked));
        expect(codes, contains(SvgDiagnosticCode.externalRefBlocked));
      },
    );

    test(
      '28_invalid_numbers_and_dash emits diagnostics and fails in strict mode',
      () {
        final file = File(
          '${_repoRoot.path}/benchmark/fastsvg/fixtures/errors/28_invalid_numbers_and_dash.svg',
        );
        final scene = FastSvgDocument.parse(file.readAsStringSync());
        expect(
          scene.diagnostics.any(
            (d) => d.code == SvgDiagnosticCode.invalidValue,
          ),
          isTrue,
        );
        expect(
          () => FastSvgDocument.parse(
            file.readAsStringSync(),
            options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
          ),
          throwsA(isA<SvgStrictException>()),
        );
      },
    );

    test(
      'doc/logo.svg compiles cleanly in strict mode with zero P1 diagnostics',
      () {
        final file = File('${_repoRoot.path}/doc/logo.svg');
        final scene = FastSvgDocument.parse(
          file.readAsStringSync(),
          options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
        );
        expect(scene.diagnostics, isEmpty);
        expect(scene.masks.length, 1);
        expect(scene.filters.length, 1);
        expect(scene.clips.length, 1);
      },
    );

    test(
      'unsupported filter primitive emits clear diagnostic (never silent)',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <defs>
    <filter id="f"><feTurbulence type="fractalNoise" baseFrequency="0.05"/></filter>
  </defs>
  <rect width="64" height="64" filter="url(#f)"/>
</svg>
''';
        final scene = FastSvgDocument.parse(svg);
        expect(
          scene.diagnostics.any(
            (d) => d.code == SvgDiagnosticCode.unsupportedElement,
          ),
          isTrue,
        );
      },
    );
  });

  group('Immutable scene reuse & Phase 1 DrawContext', () {
    test(
      'single compiled scene renders different currentColor and sizes cleanly',
      () {
        final file = File(
          '${_repoRoot.path}/benchmark/fastsvg/fixtures/paint/15_current_color_icon.svg',
        );
        final scene = FastSvgDocument.parse(file.readAsStringSync());
        expect(scene.diagnostics, isEmpty);

        final backend = SoftwareVectorBackend(preferNative: false);
        addTearDown(backend.dispose);

        final blue = scene.renderToSurface(
          backend,
          64,
          64,
          context: const FastSvgDrawContext(currentColor: Color32(0xFF0364F7)),
        );
        final green = scene.renderToSurface(
          backend,
          64,
          64,
          context: const FastSvgDrawContext(currentColor: Color32(0xFF43A047)),
        );
        final tinted = scene.renderToSurface(
          backend,
          32,
          32,
          context: const FastSvgDrawContext(tint: Color32(0xFFE53935)),
        );
        try {
          expect(
            blue.copyBgraBytes(),
            isNot(orderedEquals(green.copyBgraBytes())),
          );
          expect(tinted.width, 32);
          expect(tinted.height, 32);
        } finally {
          blue.dispose();
          green.dispose();
          tinted.dispose();
        }
      },
    );
  });

  group(
    'PR 08 + Phase 2A/4 Golden Conformance vs rsvg-convert (P0 + P1 + P2 + doc/logo.svg)',
    () {
      test(
        'all 29 P0+P1+P2 fixtures including doc/logo.svg, <image>, and <pattern> pass golden pixel-diff',
        () {
          final root = _repoRoot;
          final manifestFile = File(
            '${root.path}/benchmark/fastsvg/manifest.json',
          );
          final manifest =
              jsonDecode(manifestFile.readAsStringSync())
                  as Map<String, dynamic>;
          final fixtures = (manifest['fixtures'] as List)
              .cast<Map<String, dynamic>>();

          final tmp = Directory.systemTemp.createTempSync('fastsvg_p1_golden_');
          final backend = SoftwareVectorBackend(preferNative: true);
          try {
            var renderedCount = 0;
            for (final entry in fixtures) {
              if (entry['expected'] != 'pass') continue;
              final id = entry['id'] as String;
              final svgFile = File('${root.path}/${entry['path']}');
              final w = entry['width'] as int;
              final h = entry['height'] as int;

              final scene = FastSvgDocument.parseBytes(
                svgFile.readAsBytesSync(),
                options: const SvgCompileOptions(
                  mode: SvgDiagnosticMode.strict,
                ),
              );
              final surface = scene.renderToSurface(backend, w, h);
              try {
                File(
                  '${tmp.path}/$id.bgra',
                ).writeAsBytesSync(surface.copyBgraBytes());
              } finally {
                surface.dispose();
              }
              renderedCount++;
            }
            expect(renderedCount, 29);

            final result = Process.runSync('python3', [
              '${root.path}/benchmark/fastsvg/diff_runner.py',
              '--actual-dir',
              tmp.path,
              '--tier',
              'all',
              '--max-mean-diff',
              '2.5',
            ]);
            // Print conformance table in test output for visibility.
            // ignore: avoid_print
            print(result.stdout);
            if (result.exitCode != 0) {
              fail(
                'Golden conformance diff failed (exit ${result.exitCode}):\n'
                '${result.stdout}\n${result.stderr}',
              );
            }
          } finally {
            backend.dispose();
            tmp.deleteSync(recursive: true);
          }
        },
      );
    },
  );

  group('Real-world SVG spec edge-case regressions', () {
    test(
      'symbol and nested svg honor overflow="visible" for negative coords',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 20" width="40" height="20">
  <defs>
    <symbol id="glyph" overflow="visible">
      <rect x="0" y="-10" width="12" height="10" fill="#FF0000"/>
    </symbol>
  </defs>
  <use href="#glyph" x="4" y="14"/>
  <svg x="22" y="14" width="12" height="4" overflow="visible">
    <rect x="0" y="-10" width="12" height="10" fill="#00FF00"/>
  </svg>
</svg>''';
        final scene = FastSvgDocument.parse(
          svg,
          options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
        );
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = scene.renderToSurface(backend, 40, 20);
        try {
          // Red glyph at x=4..16, y=4..14 (negative local y=-10..0).
          expect(surf.buffer.typedList[8 * 40 + 10], 0xFFFF0000);
          // Green nested svg rect at x=22..34, y=4..14 (negative local y=-10..0).
          expect(surf.buffer.typedList[8 * 40 + 28], 0xFF00FF00);
        } finally {
          surf.dispose();
          backend.dispose();
        }
      },
    );

    test(
      'filter isolates SourceGraphic from backdrop for descendant mix-blend-mode',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 40" width="40" height="40">
  <defs>
    <filter id="ds" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB">
      <feDropShadow dx="0" dy="4" stdDeviation="2" flood-color="#000000" flood-opacity="0.5"/>
    </filter>
  </defs>
  <rect width="40" height="40" fill="#000000"/>
  <g filter="url(#ds)">
    <rect x="6" y="6" width="28" height="28" fill="#FFFFFF"/>
    <rect x="12" y="12" width="16" height="16" fill="#00FF00" style="mix-blend-mode:multiply"/>
  </g>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        final backend = SoftwareVectorBackend(preferNative: false);
        final surf = scene.renderToSurface(backend, 40, 40);
        try {
          // Because SourceGraphic is isolated, green multiplied over white stays
          // pure green (0xFF00FF00) instead of multiplying with the black backdrop!
          final px = surf.buffer.typedList[20 * 40 + 20];
          expect((px >>> 8) & 0xFF, greaterThanOrEqualTo(250));
          expect((px >>> 16) & 0xFF, lessThanOrEqualTo(5));
        } finally {
          surf.dispose();
          backend.dispose();
        }
      },
    );

    test(
      'non-SVG authoring metadata namespaces pass strict mode with 0 diagnostics',
      () {
        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg"
     xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
     xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
     viewBox="0 0 20 20" width="20" height="20">
  <sodipodi:namedview id="base" pagecolor="#ffffff"/>
  <inkscape:perspective id="p1"/>
  <rect width="20" height="20" fill="#123456"/>
</svg>''';
        final scene = FastSvgDocument.parse(
          svg,
          options: const SvgCompileOptions(mode: SvgDiagnosticMode.strict),
        );
        expect(scene.diagnostics, isEmpty);
        expect(scene.geometries, hasLength(1));
      },
    );

    test(
      'hsl/hsla colors, monotonic stop offsets, and zero viewBox edge cases',
      () {
        expect(parseSvgColor('hsl(120, 100%, 50%)'), const Color32(0xFF00FF00));
        expect(
          parseSvgColor('hsl(0.5turn 100% 50% / 50%)'),
          const Color32(0x8000FFFF),
        );
        expect(
          parseSvgColor('hsla(240deg, 100%, 50%, 1)'),
          const Color32(0xFF0000FF),
        );

        const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" width="20" height="20">
  <defs>
    <linearGradient id="g">
      <stop offset="0.6" stop-color="hsl(0, 100%, 50%)"/>
      <stop offset="0.2" stop-color="hsl(240, 100%, 50%)"/>
      <stop offset="1" stop-color="hsl(120, 100%, 50%)"/>
    </linearGradient>
  </defs>
  <rect width="20" height="20" fill="url(#g)"/>
  <svg x="0" y="0" width="10" height="10" viewBox="0 0 0 0">
    <rect width="10" height="10" fill="#FF0000"/>
  </svg>
</svg>''';
        final scene = FastSvgDocument.parse(svg);
        expect(scene.gradients, hasLength(1));
        final stops = scene.gradients.first.stops;
        expect(stops[0].offset, 0.6);
        expect(stops[1].offset, 0.6); // Clamped to >= previous stop
        expect(stops[2].offset, 1.0);
        // Zero-size nested svg viewBox produced no geometry node.
        expect(scene.geometries, hasLength(1));
      },
    );
  });
}
