#!/usr/bin/env python3
"""Head-to-head FastSVG benchmark vs vector_graphics_compiler (flutter_svg) & jovial_svg.

Runs inside a temporary workspace so repository pubspec files stay clean.
Uses offline Pub cache (`--offline`) when available.
"""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "benchmark" / "fastsvg" / "manifest.json"


DART_AOT_BENCH = r"""
import 'dart:convert';
import 'dart:io';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vgc;

double _p(List<int> sorted, double q) =>
    sorted[((sorted.length - 1) * q).round()].toDouble();

Map<String, Object> _bench(int warmup, int runs, void Function() fn) {
  for (var i = 0; i < warmup; i++) {
    fn();
  }
  final samples = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {
    sw..reset()..start();
    fn();
    sw.stop();
    samples.add(sw.elapsedMicroseconds);
  }
  samples.sort();
  return {'p50_us': _p(samples, 0.5), 'p95_us': _p(samples, 0.95), 'min_us': samples.first};
}

void main(List<String> args) {
  final root = args[0];
  final manifest =
      jsonDecode(File('$root/benchmark/fastsvg/manifest.json').readAsStringSync())
          as Map<String, dynamic>;
  final p0All = <({String id, String svg})>[];
  for (final e in (manifest['fixtures'] as List).cast<Map<String, dynamic>>()) {
    if (e['tier'] == 'P0' && e['expected'] == 'pass') {
      p0All.add((
        id: e['id'] as String,
        svg: File('$root/${e['path']}').readAsStringSync(),
      ));
    }
  }
  final vgcRejected = <String>[];
  final p0 = <String>[];
  for (final item in p0All) {
    try {
      vgc.parse(
        item.svg,
        enableClippingOptimizer: false,
        enableMaskingOptimizer: false,
        enableOverdrawOptimizer: false,
      );
      p0.add(item.svg);
    } catch (_) {
      vgcRejected.add(item.id);
    }
  }
  final logo = File('$root/doc/logo.svg').readAsStringSync();

  // Also grab real-world icons from pub-cache country_flags + map_launcher if present.
  final realIcons = <String>[];
  final realVgcRejected = <String>[];
  final pubCache = Platform.environment['PUB_CACHE'] ??
      '${Platform.environment['HOME']}/.pub-cache';
  void collectDir(String path, int cap) {
    final d = Directory(path);
    if (!d.existsSync()) return;
    final files = d
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files.take(cap)) {
      final text = f.readAsStringSync();
      try {
        FastSvgDocument.parse(text);
        vgc.parse(
          text,
          enableClippingOptimizer: false,
          enableMaskingOptimizer: false,
          enableOverdrawOptimizer: false,
        );
        realIcons.add(text);
      } catch (_) {
        realVgcRejected.add(f.uri.pathSegments.last);
      }
    }
  }
  collectDir('$pubCache/hosted/pub.dev/map_launcher-4.6.0/assets/icons', 32);
  collectDir('$pubCache/hosted/pub.dev/country_flags-4.1.2/res/svg', 30);

  var sink = 0;
  final fastsvgP0 = _bench(10, 60, () {
    for (final s in p0) {
      sink += FastSvgDocument.parse(s).geometries.length;
    }
  });
  final vgcParseP0 = _bench(10, 60, () {
    for (final s in p0) {
      sink += vgc
          .parse(
            s,
            enableClippingOptimizer: false,
            enableMaskingOptimizer: false,
            enableOverdrawOptimizer: false,
          )
          .paths
          .length;
    }
  });
  final vgcEncodeP0 = _bench(10, 60, () {
    for (final s in p0) {
      sink += vgc
          .encodeSvg(
            xml: s,
            debugName: 'bench',
            enableClippingOptimizer: false,
            enableMaskingOptimizer: false,
            enableOverdrawOptimizer: false,
          )
          .length;
    }
  });

  final fastsvgLogo = _bench(10, 80, () {
    sink += FastSvgDocument.parse(logo).geometries.length;
  });
  final vgcParseLogo = _bench(10, 80, () {
    sink += vgc
        .parse(
          logo,
          enableClippingOptimizer: false,
          enableMaskingOptimizer: false,
          enableOverdrawOptimizer: false,
        )
        .paths
        .length;
  });
  final vgcEncodeLogo = _bench(10, 80, () {
    sink += vgc
        .encodeSvg(
          xml: logo,
          debugName: 'logo',
          enableClippingOptimizer: false,
          enableMaskingOptimizer: false,
          enableOverdrawOptimizer: false,
        )
        .length;
  });

  Map<String, Object>? realBench;
  if (realIcons.isNotEmpty) {
    final fsReal = _bench(5, 30, () {
      for (final s in realIcons) {
        sink += FastSvgDocument.parse(s).geometries.length;
      }
    });
    final vgcRealParse = _bench(5, 30, () {
      for (final s in realIcons) {
        sink += vgc
            .parse(
              s,
              enableClippingOptimizer: false,
              enableMaskingOptimizer: false,
              enableOverdrawOptimizer: false,
            )
            .paths
            .length;
      }
    });
    final vgcRealEncode = _bench(5, 30, () {
      for (final s in realIcons) {
        sink += vgc
            .encodeSvg(
              xml: s,
              debugName: 'real',
              enableClippingOptimizer: false,
              enableMaskingOptimizer: false,
              enableOverdrawOptimizer: false,
            )
            .length;
      }
    });
    realBench = {
      'icon_count': realIcons.length,
      'fastsvg_parse_compile': fsReal,
      'vgc_parse_only': vgcRealParse,
      'vgc_encode_vec': vgcRealEncode,
      'speedup_vs_vgc_parse': (vgcRealParse['p50_us'] as double) / (fsReal['p50_us'] as double),
      'speedup_vs_vgc_encode': (vgcRealEncode['p50_us'] as double) / (fsReal['p50_us'] as double),
    };
  }

  final out = {
    'p0_shared_fixtures': {
      'fixture_count': p0.length,
      'vgc_crashed_on': vgcRejected,
      'fastsvg_parse_compile': fastsvgP0,
      'vgc_parse_only': vgcParseP0,
      'vgc_encode_vec': vgcEncodeP0,
      'speedup_vs_vgc_parse': (vgcParseP0['p50_us'] as double) / (fastsvgP0['p50_us'] as double),
      'speedup_vs_vgc_encode': (vgcEncodeP0['p50_us'] as double) / (fastsvgP0['p50_us'] as double),
    },
    'repo_logo': {
      'fastsvg_parse_compile': fastsvgLogo,
      'vgc_parse_only': vgcParseLogo,
      'vgc_encode_vec': vgcEncodeLogo,
      'speedup_vs_vgc_parse': (vgcParseLogo['p50_us'] as double) / (fastsvgLogo['p50_us'] as double),
      'speedup_vs_vgc_encode': (vgcEncodeLogo['p50_us'] as double) / (fastsvgLogo['p50_us'] as double),
    },
    if (realBench != null) 'real_world_icons': realBench,
    'sink': sink,
  };
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(out));
}
"""


FLUTTER_BENCH_TEST = r"""
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovial_svg/jovial_svg.dart';

double _p(List<int> sorted, double q) =>
    sorted[((sorted.length - 1) * q).round()].toDouble();

Map<String, Object> _benchSync(int warmup, int runs, void Function() fn) {
  for (var i = 0; i < warmup; i++) {
    fn();
  }
  final samples = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {
    sw..reset()..start();
    fn();
    sw.stop();
    samples.add(sw.elapsedMicroseconds);
  }
  samples.sort();
  return {'p50_us': _p(samples, 0.5), 'p95_us': _p(samples, 0.95)};
}

Future<Map<String, Object>> _benchAsync(
  int warmup,
  int runs,
  Future<void> Function() fn,
) async {
  for (var i = 0; i < warmup; i++) {
    await fn();
  }
  final samples = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {
    sw..reset()..start();
    await fn();
    sw.stop();
    samples.add(sw.elapsedMicroseconds);
  }
  samples.sort();
  return {'p50_us': _p(samples, 0.5), 'p95_us': _p(samples, 0.95)};
}

void main() {
  test('Flutter head-to-head: FastSVG vs flutter_svg vs jovial_svg', () async {
    final root = Platform.environment['FASTSVG_REPO_ROOT']!;
    final manifest =
        jsonDecode(File('$root/benchmark/fastsvg/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    final p0 = <String>[];
    final skippedInFlutter = <String>[];
    for (final e in (manifest['fixtures'] as List).cast<Map<String, dynamic>>()) {
      if (e['tier'] == 'P0' && e['expected'] == 'pass') {
        final text = File('$root/${e['path']}').readAsStringSync();
        try {
          final info = await vg.loadPicture(SvgStringLoader(text), null);
          info.picture.dispose();
          ScalableImage.fromSvgString(text, warnF: (_) {});
          p0.add(text);
        } catch (_) {
          skippedInFlutter.add(e['id'] as String);
        }
      }
    }
    final iconSvg = File(
      '$root/benchmark/fastsvg/fixtures/paint/15_current_color_icon.svg',
    ).readAsStringSync();

    // 1. Parse + compile to drawable representation (20 P0 fixtures)
    final fsLoad = _benchSync(5, 30, () {
      for (final s in p0) {
        FastSvgDocument.parse(s);
      }
    });
    final fsvgLoad = await _benchAsync(3, 15, () async {
      svg.cache.clear();
      for (final s in p0) {
        final info = await vg.loadPicture(SvgStringLoader(s), null);
        info.picture.dispose();
      }
    });
    final jovialLoad = _benchSync(5, 30, () {
      for (final s in p0) {
        ScalableImage.fromSvgString(s, warnF: (_) {});
      }
    });

    // 2. Redraw 200 times to PictureRecorder (warm vector draw)
    final fsScene = FastSvgDocument.parse(iconSvg);
    final fsvgInfo = await vg.loadPicture(SvgStringLoader(iconSvg), null);
    final jovialSi = ScalableImage.fromSvgString(iconSvg, warnF: (_) {});

    // Warm FastSVG ui.Path Expando cache
    {
      final r = ui.PictureRecorder();
      final c = FlutterVectorCanvas(ui.Canvas(r));
      fsScene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 48, 48));
      c.dispose();
      r.endRecording().dispose();
    }

    final fsRedraw200 = _benchSync(3, 20, () {
      for (var i = 0; i < 200; i++) {
        final r = ui.PictureRecorder();
        final c = FlutterVectorCanvas(ui.Canvas(r));
        fsScene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 48, 48));
        c.dispose();
        r.endRecording().dispose();
      }
    });
    final jovialRedraw200 = _benchSync(3, 20, () {
      for (var i = 0; i < 200; i++) {
        final r = ui.PictureRecorder();
        jovialSi.paint(ui.Canvas(r));
        r.endRecording().dispose();
      }
    });
    final fsvgReplay200 = _benchSync(3, 20, () {
      for (var i = 0; i < 200; i++) {
        final r = ui.PictureRecorder();
        ui.Canvas(r).drawPicture(fsvgInfo.picture);
        r.endRecording().dispose();
      }
    });
    fsvgInfo.picture.dispose();

    // 3. Runtime currentColor change x 100 switches (Dark/Light / theme animation)
    final fsTheme100 = _benchSync(3, 20, () {
      for (var i = 0; i < 100; i++) {
        final r = ui.PictureRecorder();
        final c = FlutterVectorCanvas(ui.Canvas(r));
        fsScene.draw(
          c,
          viewport: const Rect2D.fromLTWH(0, 0, 48, 48),
          context: FastSvgDrawContext(
            currentColor: Color32(0xFF000000 | (i * 0x010203)),
          ),
        );
        c.dispose();
        r.endRecording().dispose();
      }
    });
    final fsvgTheme100 = await _benchAsync(2, 10, () async {
      for (var i = 0; i < 100; i++) {
        final loader = SvgStringLoader(
          iconSvg,
          theme: SvgTheme(currentColor: Color(0xFF000000 | (i * 0x010203))),
        );
        final info = await vg.loadPicture(loader, null);
        final r = ui.PictureRecorder();
        ui.Canvas(r).drawPicture(info.picture);
        r.endRecording().dispose();
        info.picture.dispose();
      }
    });
    final jovialTheme100 = _benchSync(3, 20, () {
      for (var i = 0; i < 100; i++) {
        final colored = jovialSi.modifyCurrentColor(
          Color(0xFF000000 | (i * 0x010203)),
        );
        final r = ui.PictureRecorder();
        colored.paint(ui.Canvas(r));
        r.endRecording().dispose();
      }
    });

    final result = {
      'load_shared_p0_fixtures': {
        'fixture_count': p0.length,
        'competitor_crashed_on': skippedInFlutter,
        'fastsvg_parse_compile': fsLoad,
        'flutter_svg_loadPicture': fsvgLoad,
        'jovial_svg_fromSvgString': jovialLoad,
        'fastsvg_vs_flutter_svg_x':
            (fsvgLoad['p50_us'] as double) / (fsLoad['p50_us'] as double),
        'fastsvg_vs_jovial_svg_x':
            (jovialLoad['p50_us'] as double) / (fsLoad['p50_us'] as double),
      },
      'draw_icon_200x': {
        'fastsvg_vector_cached_path': fsRedraw200,
        'jovial_svg_paint': jovialRedraw200,
        'flutter_svg_cached_picture_replay': fsvgReplay200,
      },
      'theme_currentColor_switch_100x': {
        'fastsvg_zero_reparse': fsTheme100,
        'flutter_svg_reparse_loader': fsvgTheme100,
        'jovial_svg_modifyCurrentColor': jovialTheme100,
        'fastsvg_vs_flutter_svg_x':
            (fsvgTheme100['p50_us'] as double) / (fsTheme100['p50_us'] as double),
        'fastsvg_vs_jovial_svg_x':
            (jovialTheme100['p50_us'] as double) / (fsTheme100['p50_us'] as double),
      },
    };
    final outPath = Platform.environment['FASTSVG_FLUTTER_BENCH_OUT']!;
    File(outPath).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(result),
    );
  });
}
"""


def main() -> int:
    tmp = Path(tempfile.mkdtemp(prefix="fastsvg_vs_bench_"))
    try:
        # ---- Part 1: Dart AOT benchmark vs vector_graphics_compiler ----
        aot_dir = tmp / "aot_bench"
        aot_dir.mkdir()
        (aot_dir / "pubspec.yaml").write_text(
            f"""name: fastsvg_aot_vs
environment:
  sdk: ^3.14.0
dependencies:
  fastsvg_core: any
  vector_graphics_compiler: ^1.3.9
dependency_overrides:
  fastvector:
    path: {ROOT}/packages/fastvector
  fastsvg_core:
    path: {ROOT}/packages/fastsvg_core
""",
            encoding="utf-8",
        )
        (aot_dir / "bench.dart").write_text(DART_AOT_BENCH, encoding="utf-8")
        subprocess.run(
            ["dart", "pub", "get", "--offline"], cwd=aot_dir, check=True
        )
        exe = aot_dir / "bench_exe"
        subprocess.run(
            ["dart", "compile", "exe", "bench.dart", "-o", str(exe)],
            cwd=aot_dir,
            check=True,
        )
        aot_out = subprocess.check_output([str(exe), str(ROOT)], text=True)
        aot_json = json.loads(aot_out)

        # ---- Part 2: Flutter runtime benchmark vs flutter_svg & jovial_svg ----
        flt_dir = tmp / "flt_bench"
        (flt_dir / "test").mkdir(parents=True)
        (flt_dir / "pubspec.yaml").write_text(
            f"""name: fastsvg_flt_vs
environment:
  sdk: ^3.14.0
  flutter: ">=3.50.0"
dependencies:
  flutter:
    sdk: flutter
  fastsvg: any
  fastvector: any
  fastvector_flutter: any
  flutter_svg: ^2.3.2
  jovial_svg: ^1.1.29
dependency_overrides:
  fastvector:
    path: {ROOT}/packages/fastvector
  fastvector_flutter:
    path: {ROOT}/packages/fastvector_flutter
  fastsvg_core:
    path: {ROOT}/packages/fastsvg_core
  fastsvg:
    path: {ROOT}/packages/fastsvg
dev_dependencies:
  flutter_test:
    sdk: flutter
""",
            encoding="utf-8",
        )
        (flt_dir / "test" / "bench_test.dart").write_text(
            FLUTTER_BENCH_TEST, encoding="utf-8"
        )
        subprocess.run(
            ["flutter", "pub", "get", "--offline"], cwd=flt_dir, check=True
        )
        flt_out_file = tmp / "flutter_bench.json"
        env = dict(os.environ)
        env["FASTSVG_REPO_ROOT"] = str(ROOT)
        env["FASTSVG_FLUTTER_BENCH_OUT"] = str(flt_out_file)
        subprocess.run(
            ["flutter", "test", "--no-pub", "test/bench_test.dart"],
            cwd=flt_dir,
            env=env,
            check=True,
        )
        flt_json = json.loads(flt_out_file.read_text(encoding="utf-8"))

        combined = {
            "dart_aot_parse_compile": aot_json,
            "flutter_runtime": flt_json,
        }
        print(json.dumps(combined, indent=2))
        return 0
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
