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

/// Writes an uncompressed BGRA -> RGBA raw dump (width, height, RGBA bytes)
/// when `--dump-raw <dir>` is passed so Python can diff against rsvg-convert.
void _writeRawRgba(String path, PixelBufferSurface surf) {
  final w = surf.width, h = surf.height;
  final src = surf.buffer.typedList;
  final out = Uint8List(8 + w * h * 4);
  final bd = ByteData.sublistView(out);
  bd.setUint32(0, w, Endian.little);
  bd.setUint32(4, h, Endian.little);
  var o = 8;
  for (var i = 0; i < w * h; i++) {
    final p = src[i];
    final a = (p >>> 24) & 255;
    if (a == 0) {
      out[o++] = 0;
      out[o++] = 0;
      out[o++] = 0;
      out[o++] = 0;
    } else if (a == 255) {
      out[o++] = (p >>> 16) & 255;
      out[o++] = (p >>> 8) & 255;
      out[o++] = p & 255;
      out[o++] = 255;
    } else {
      // Unpremultiply for straight RGBA PNG comparison.
      out[o++] = ((((p >>> 16) & 255) * 255 + (a >> 1)) ~/ a).clamp(0, 255);
      out[o++] = ((((p >>> 8) & 255) * 255 + (a >> 1)) ~/ a).clamp(0, 255);
      out[o++] = (((p & 255) * 255 + (a >> 1)) ~/ a).clamp(0, 255);
      out[o++] = a;
    }
  }
  File(path).writeAsBytesSync(out);
}

final class _BenchCase {
  _BenchCase({
    required this.id,
    required this.category,
    required this.path,
    required this.width,
    required this.height,
    required this.parseRuns,
    required this.renderRuns,
  });

  final String id;
  final String category;
  final String path;
  final int width;
  final int height;
  final int parseRuns;
  final int renderRuns;
}

void main(List<String> args) {
  String? dumpRawDir;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--dump-raw' && i + 1 < args.length) {
      dumpRawDir = args[++i];
    }
  }
  if (dumpRawDir != null) {
    Directory(dumpRawDir).createSync(recursive: true);
  }

  final root = Directory.current.path;
  final home = Platform.environment['HOME'] ?? '';
  final pubCache = Platform.environment['PUB_CACHE'] ?? '$home/.pub-cache';
  final pubHosted = '$pubCache/hosted/pub.dev';

  String? findPubPkg(String prefix) {
    final dir = Directory(pubHosted);
    if (!dir.existsSync()) return null;
    final matches =
        dir
            .listSync()
            .whereType<Directory>()
            .where(
              (d) =>
                  d.path.split(Platform.pathSeparator).last.startsWith(prefix),
            )
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    return matches.isEmpty ? null : matches.first.path;
  }

  final fsvgPkg = findPubPkg('flutter_svg-');
  final mapPkg = findPubPkg('map_launcher-');
  final flagPkg = findPubPkg('country_flags-');
  final jovPkg = findPubPkg('jovial_svg-');

  final candidates = <_BenchCase>[
    // Synthetic complex stress SVGs (always present in repo)
    _BenchCase(
      id: 'stress_dense_map_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_dense_map_512.svg',
      width: 512,
      height: 512,
      parseRuns: 15,
      renderRuns: 8,
    ),
    _BenchCase(
      id: 'stress_glass_ui_filters_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_glass_ui_filters_512.svg',
      width: 512,
      height: 512,
      parseRuns: 40,
      renderRuns: 6,
    ),
    _BenchCase(
      id: 'stress_particle_chart_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_particle_chart_512.svg',
      width: 512,
      height: 512,
      parseRuns: 15,
      renderRuns: 10,
    ),
    _BenchCase(
      id: 'stress_nested_clips_masks_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_nested_clips_masks_512.svg',
      width: 512,
      height: 512,
      parseRuns: 40,
      renderRuns: 8,
    ),
    _BenchCase(
      id: 'stress_hero_illustration_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_hero_illustration_512.svg',
      width: 512,
      height: 512,
      parseRuns: 30,
      renderRuns: 8,
    ),
    _BenchCase(
      id: 'stress_patterns_and_images_512',
      category: 'stress',
      path: '$root/benchmark/fastsvg/stress/stress_patterns_and_images_512.svg',
      width: 512,
      height: 512,
      parseRuns: 30,
      renderRuns: 10,
    ),
    // Real-world heavyweight production SVGs
    if (fsvgPkg != null)
      _BenchCase(
        id: 'real_ghostscript_tiger',
        category: 'real_world',
        path: '$fsvgPkg/example/assets/wikimedia/Ghostscript_Tiger.svg',
        width: 512,
        height: 512,
        parseRuns: 20,
        renderRuns: 10,
      ),
    if (fsvgPkg != null)
      _BenchCase(
        id: 'real_firefox_logo',
        category: 'real_world',
        path: '$fsvgPkg/example/assets/wikimedia/Firefox_Logo_2017.svg',
        width: 512,
        height: 512,
        parseRuns: 30,
        renderRuns: 10,
      ),
    if (fsvgPkg != null)
      _BenchCase(
        id: 'real_blend_devil',
        category: 'real_world',
        path: '$fsvgPkg/example/assets/simple/blend_mode_devil.svg',
        width: 512,
        height: 512,
        parseRuns: 30,
        renderRuns: 10,
      ),
    if (mapPkg != null)
      _BenchCase(
        id: 'real_app_copilot',
        category: 'real_world',
        path: '$mapPkg/assets/icons/copilot.svg',
        width: 512,
        height: 512,
        parseRuns: 12,
        renderRuns: 8,
      ),
    if (flagPkg != null)
      _BenchCase(
        id: 'real_flag_serbia',
        category: 'real_world',
        path: '$flagPkg/res/svg/rs.svg',
        width: 512,
        height: 384,
        parseRuns: 10,
        renderRuns: 8,
      ),
    if (jovPkg != null)
      _BenchCase(
        id: 'real_jovial_ornamental',
        category: 'real_world',
        path: '$jovPkg/demo/assets/svg/ornamental.svg',
        width: 512,
        height: 512,
        parseRuns: 10,
        renderRuns: 8,
      ),
    if (jovPkg != null)
      _BenchCase(
        id: 'real_jovial_mask2',
        category: 'real_world',
        path: '$jovPkg/demo/assets/svg/mask2.svg',
        width: 512,
        height: 512,
        parseRuns: 8,
        renderRuns: 6,
      ),
    if (jovPkg != null)
      _BenchCase(
        id: 'real_jovial_swiss_xvii',
        category: 'real_world',
        path: '$jovPkg/demo/assets/svg/swiss-xvii.svg',
        width: 512,
        height: 512,
        parseRuns: 6,
        renderRuns: 5,
      ),
  ];

  final active = candidates.where((c) => File(c.path).existsSync()).toList();
  final simdBackend = SoftwareVectorBackend(preferNative: true);
  final dartBackend = SoftwareVectorBackend(preferNative: false);
  final results = <String, Object>{};
  var sink = 0;

  try {
    for (final c in active) {
      final bytes = File(c.path).readAsBytesSync();
      final text = utf8.decode(bytes);
      late FastSvgScene scene;
      final parseStats = _measure(2, c.parseRuns, () {
        scene = FastSvgDocument.parse(text);
        sink += scene.geometries.length;
      });

      var verbs = 0;
      var coords = 0;
      for (final g in scene.geometries) {
        verbs += g.verbCount;
        coords += g.coordCount;
      }

      final surf = PixelBufferSurface(c.width, c.height);
      final viewport = Rect2D.fromLTWH(
        0,
        0,
        c.width.toDouble(),
        c.height.toDouble(),
      );
      final simdRender = _measure(2, c.renderRuns, () {
        surf.buffer.typedList.fillRange(0, c.width * c.height, 0);
        final canvas = simdBackend.openCanvas(surf);
        scene.draw(canvas, viewport: viewport);
        canvas.dispose();
        sink += surf.buffer.typedList[0];
      });
      if (dumpRawDir != null) {
        _writeRawRgba('$dumpRawDir/${c.id}.raw', surf);
      }
      final dartRender = _measure(1, c.renderRuns, () {
        surf.buffer.typedList.fillRange(0, c.width * c.height, 0);
        final canvas = dartBackend.openCanvas(surf);
        scene.draw(canvas, viewport: viewport);
        canvas.dispose();
        sink += surf.buffer.typedList[0];
      });
      surf.dispose();

      results[c.id] = {
        'category': c.category,
        'source_bytes': bytes.length,
        'viewport': '${c.width}x${c.height}',
        'geometries': scene.geometries.length,
        'verbs': verbs,
        'coords': coords,
        'packed_geometry_bytes': verbs + coords * 8,
        'diagnostics': scene.diagnostics.length,
        'parse_compile': parseStats,
        'cpu_simd_render': simdRender,
        'cpu_pure_dart_render': dartRender,
      };
    }

    // Real-world 100-icon UI grid workload (75 flags + 25 map_launcher icons)
    final iconSources = <String>[];
    if (flagPkg != null) {
      final flagDir = Directory('$flagPkg/res/svg');
      if (flagDir.existsSync()) {
        final files =
            flagDir
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.svg'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));
        for (final f in files) {
          if (iconSources.length >= 75) break;
          final txt = f.readAsStringSync();
          if (!txt.contains('<!DOCTYPE') && !txt.contains('<!ENTITY')) {
            iconSources.add(txt);
          }
        }
      }
    }
    if (mapPkg != null) {
      final mapDir = Directory('$mapPkg/assets/icons');
      if (mapDir.existsSync()) {
        final files =
            mapDir
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.svg'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));
        for (final f in files) {
          if (iconSources.length >= 100) break;
          final txt = f.readAsStringSync();
          if (!txt.contains('<!DOCTYPE') && !txt.contains('<!ENTITY')) {
            iconSources.add(txt);
          }
        }
      }
    }

    Map<String, Object>? iconGridResult;
    if (iconSources.isNotEmpty) {
      late List<FastSvgScene> compiledIcons;
      final parse100 = _measure(2, 8, () {
        compiledIcons = [for (final s in iconSources) FastSvgDocument.parse(s)];
        sink += compiledIcons.length;
      });

      final surf48 = PixelBufferSurface(48, 48);
      const vp48 = Rect2D.fromLTWH(0, 0, 48, 48);
      final render100Simd = _measure(2, 10, () {
        for (final sc in compiledIcons) {
          surf48.buffer.typedList.fillRange(0, 48 * 48, 0);
          final c = simdBackend.openCanvas(surf48);
          sc.draw(c, viewport: vp48);
          c.dispose();
        }
        sink += surf48.buffer.typedList[0];
      });
      final render100Dart = _measure(1, 8, () {
        for (final sc in compiledIcons) {
          surf48.buffer.typedList.fillRange(0, 48 * 48, 0);
          final c = dartBackend.openCanvas(surf48);
          sc.draw(c, viewport: vp48);
          c.dispose();
        }
        sink += surf48.buffer.typedList[0];
      });
      surf48.dispose();

      iconGridResult = {
        'icon_count': iconSources.length,
        'total_source_bytes': iconSources.fold<int>(0, (a, b) => a + b.length),
        'parse_compile_batch': parse100,
        'cpu_simd_render_48px_batch': render100Simd,
        'cpu_pure_dart_render_48px_batch': render100Dart,
      };
    }

    final report = {
      'dart_version': Platform.version,
      'simd_supported': isSimdSupported,
      'cases': results,
      'real_world_100_icon_grid': ?iconGridResult,
      'sink_checksum': sink,
    };
    stdout.writeln(const JsonEncoder.withIndent('  ').convert(report));
  } finally {
    simdBackend.dispose();
    dartBackend.dispose();
  }
}
