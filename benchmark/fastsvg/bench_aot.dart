import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';

double _percentile(List<int> sortedUs, double p) {
  if (sortedUs.isEmpty) return 0;
  final idx = ((sortedUs.length - 1) * p).round().clamp(0, sortedUs.length - 1);
  return sortedUs[idx].toDouble();
}

Map<String, Object> _measure(int warmup, int runs, void Function() fn) {
  for (var i = 0; i < warmup; i++) {
    fn();
  }
  final times = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {
    sw
      ..reset()
      ..start();
    fn();
    sw.stop();
    times.add(sw.elapsedMicroseconds);
  }
  times.sort();
  return {
    'runs': runs,
    'min_us': times.first,
    'p50_us': _percentile(times, 0.50),
    'p95_us': _percentile(times, 0.95),
    'max_us': times.last,
  };
}

void main(List<String> args) {
  final root = Directory.current;
  final manifestFile = File('${root.path}/benchmark/fastsvg/manifest.json');
  if (!manifestFile.existsSync()) {
    stderr.writeln('Run from repository root.');
    exit(1);
  }
  final manifest =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
  final fixtures = (manifest['fixtures'] as List).cast<Map<String, dynamic>>();

  final p0Entries =
      <({String id, Uint8List bytes, String text, int w, int h})>[];
  final p1Entries =
      <({String id, Uint8List bytes, String text, int w, int h})>[];
  final p2Entries =
      <({String id, Uint8List bytes, String text, int w, int h})>[];
  for (final e in fixtures) {
    if (e['expected'] != 'pass') continue;
    final file = File('${root.path}/${e['path']}');
    final bytes = file.readAsBytesSync();
    final item = (
      id: e['id'] as String,
      bytes: bytes,
      text: utf8.decode(bytes),
      w: e['width'] as int,
      h: e['height'] as int,
    );
    if (e['tier'] == 'P0') {
      p0Entries.add(item);
    } else if (e['tier'] == 'P1') {
      p1Entries.add(item);
    } else if (e['tier'] == 'P2') {
      p2Entries.add(item);
    }
  }

  // 1. Parse + Compile (P0 batch of 20 fixtures)
  var compiledCount = 0;
  final p0ParseStats = _measure(10, 50, () {
    for (final item in p0Entries) {
      final scene = FastSvgDocument.parse(item.text);
      compiledCount += scene.geometries.length;
    }
  });

  // Per-fixture parse + compile
  final perFixtureParse = <String, Map<String, Object>>{};
  final compiledP0 = <({String id, FastSvgScene scene, int w, int h})>[];
  final compiledP1 = <({String id, FastSvgScene scene, int w, int h})>[];
  final compiledP2 = <({String id, FastSvgScene scene, int w, int h})>[];
  var totalVerbs = 0;
  var totalCoords = 0;
  for (final item in [...p0Entries, ...p1Entries, ...p2Entries]) {
    late FastSvgScene last;
    final stats = _measure(10, 80, () {
      last = FastSvgDocument.parse(item.text);
    });
    perFixtureParse[item.id] = stats;
    for (final g in last.geometries) {
      totalVerbs += g.verbCount;
      totalCoords += g.coordCount;
    }
    if (p0Entries.any((e) => e.id == item.id)) {
      compiledP0.add((id: item.id, scene: last, w: item.w, h: item.h));
    } else if (p1Entries.any((e) => e.id == item.id)) {
      compiledP1.add((id: item.id, scene: last, w: item.w, h: item.h));
    } else {
      compiledP2.add((id: item.id, scene: last, w: item.w, h: item.h));
    }
  }

  // 2. CPU Rasterization (Native C SIMD vs Pure Dart)
  final cpuResults = <String, Object>{};
  for (final preferNative in [true, false]) {
    final mode = preferNative ? 'native_simd' : 'pure_dart';
    final backend = SoftwareVectorBackend(preferNative: preferNative);
    try {
      // 20 P0 icons at 48x48
      final surf48 = PixelBufferSurface(48, 48);
      final p0At48 = _measure(5, 30, () {
        for (final item in compiledP0) {
          surf48.buffer.typedList.fillRange(0, 48 * 48, 0);
          final c = backend.openCanvas(surf48);
          item.scene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 48, 48));
          c.dispose();
        }
      });
      surf48.dispose();

      // 20 P0 fixtures at 128x128
      final surf128 = PixelBufferSurface(128, 128);
      final p0At128 = _measure(3, 20, () {
        for (final item in compiledP0) {
          surf128.buffer.typedList.fillRange(0, 128 * 128, 0);
          final c = backend.openCanvas(surf128);
          item.scene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 128, 128));
          c.dispose();
        }
      });
      surf128.dispose();

      // doc/logo.svg at 380x360 (1x)
      final logo = compiledP1.firstWhere((e) => e.id == 'repo_logo');
      final surfLogo = PixelBufferSurface(380, 360);
      final logoStats = _measure(2, 10, () {
        surfLogo.buffer.typedList.fillRange(0, 380 * 360, 0);
        final c = backend.openCanvas(surfLogo);
        logo.scene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 380, 360));
        c.dispose();
      });
      surfLogo.dispose();

      // P2 <image> & <pattern> fixtures at 128x128
      final p2At128 = <String, Map<String, Object>>{};
      if (compiledP2.isNotEmpty) {
        final surfP2 = PixelBufferSurface(128, 128);
        for (final item in compiledP2) {
          p2At128[item.id] = _measure(3, 20, () {
            surfP2.buffer.typedList.fillRange(0, 128 * 128, 0);
            final c = backend.openCanvas(surfP2);
            item.scene.draw(c, viewport: const Rect2D.fromLTWH(0, 0, 128, 128));
            c.dispose();
          });
        }
        surfP2.dispose();
      }

      cpuResults[mode] = {
        'simd_active': isSimdSupported && preferNative,
        'p0_20_at_48px': p0At48,
        'p0_20_at_128px': p0At128,
        'repo_logo_380x360': logoStats,
        'p2_image_pattern_at_128px': p2At128,
      };
    } finally {
      backend.dispose();
    }
  }

  final report = {
    'dart_version': Platform.version,
    'simd_supported': isSimdSupported,
    'fixture_counts': {
      'p0': p0Entries.length,
      'p1': p1Entries.length,
      'p2': p2Entries.length,
    },
    'geometry_totals': {
      'verbs': totalVerbs,
      'coords': totalCoords,
      'packed_bytes': totalVerbs + totalCoords * 8,
    },
    'p0_20_parse_compile': p0ParseStats,
    'p0_per_icon_avg_p50_us':
        (p0ParseStats['p50_us'] as double) / p0Entries.length,
    'repo_logo_parse_compile': perFixtureParse['repo_logo'],
    'p2_parse_compile': {
      for (final item in p2Entries) item.id: perFixtureParse[item.id],
    },
    'cpu_render': cpuResults,
    'sink_checksum': compiledCount,
  };

  stdout.writeln(const JsonEncoder.withIndent('  ').convert(report));
}
