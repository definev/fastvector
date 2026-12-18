import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart' as vgc;

String _findPubPkg(Directory pubHosted, String prefix) {
  if (!pubHosted.existsSync()) return '';
  final matches =
      pubHosted
          .listSync()
          .whereType<Directory>()
          .where(
            (d) => d.uri.pathSegments
                .where((s) => s.isNotEmpty)
                .last
                .startsWith(prefix),
          )
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
  return matches.isEmpty ? '' : matches.first.path;
}

Uint8List? _tryEncodeVec(String svg, String debugName) {
  // Prefer default compiler optimizations (best case for precompiled flutter_svg_vec);
  // fall back to unoptimized pass only if an optimizer pass throws on a complex asset.
  try {
    return vgc.encodeSvg(xml: svg, debugName: debugName);
  } catch (_) {
    try {
      return vgc.encodeSvg(
        xml: svg,
        debugName: debugName,
        enableClippingOptimizer: false,
        enableMaskingOptimizer: false,
        enableOverdrawOptimizer: false,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Generates 32 deterministic multi-layer UI icons that mix `currentColor`
/// strokes/fills with fixed accent elements (so exact `currentColor` vs
/// monochrome `ColorFilter.srcIn` is authentically exercised).
List<({String id, String svg})> _buildThemeIcons() {
  final out = <({String id, String svg})>[];
  const accents = <String>[
    '#F59E0B',
    '#10B981',
    '#EF4444',
    '#3B82F6',
    '#8B5CF6',
    '#EC4899',
    '#14B8A6',
    '#F97316',
  ];
  for (var i = 0; i < 32; i++) {
    final accent = accents[i % accents.length];
    final variant = i % 8;
    final r1 = 10 + (i % 5);
    final r2 = 4 + (i % 4);
    final offset = (i % 4) * 1.5;
    final body = switch (variant) {
      0 =>
        '''
        <rect x="4" y="4" width="40" height="40" rx="${6 + (i % 6)}" fill="none" stroke="currentColor" stroke-width="2.6"/>
        <path d="M12 ${18 + offset} L20 ${28 - offset} L36 14" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
        <circle cx="37" cy="11" r="4.5" fill="$accent"/>
      ''',
      1 =>
        '''
        <circle cx="24" cy="24" r="$r1" fill="none" stroke="currentColor" stroke-width="2.5"/>
        <path d="M24 8 V16 M24 32 V40 M8 24 H16 M32 24 H40" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"/>
        <circle cx="24" cy="24" r="$r2" fill="$accent"/>
      ''',
      2 =>
        '''
        <path d="M8 34 L16 20 L24 27 L33 13 L40 22 V38 H8 Z" fill="currentColor" fill-opacity="0.18" stroke="currentColor" stroke-width="2.4" stroke-linejoin="round"/>
        <circle cx="33" cy="13" r="3.6" fill="$accent"/>
        <circle cx="16" cy="20" r="3" fill="currentColor"/>
      ''',
      3 =>
        '''
        <path d="M10 12 H38 C40 12 42 14 42 16 V30 C42 32 40 34 38 34 H22 L13 41 V34 H10 C8 34 6 32 6 30 V16 C6 14 8 12 10 12 Z" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linejoin="round"/>
        <line x1="14" y1="20" x2="34" y2="20" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/>
        <line x1="14" y1="26" x2="26" y2="26" stroke="$accent" stroke-width="2.4" stroke-linecap="round"/>
      ''',
      4 =>
        '''
        <polygon points="24,6 29,17 41,18.5 32,27 34.5,39 24,33 13.5,39 16,27 7,18.5 19,17" fill="currentColor" fill-opacity="0.22" stroke="currentColor" stroke-width="2.3" stroke-linejoin="round"/>
        <circle cx="24" cy="24" r="4" fill="$accent"/>
      ''',
      5 =>
        '''
        <rect x="7" y="10" width="34" height="28" rx="5" fill="none" stroke="currentColor" stroke-width="2.5"/>
        <path d="M7 18 H41 M16 10 V38" stroke="currentColor" stroke-width="2"/>
        <rect x="20" y="22" width="16" height="10" rx="2.5" fill="$accent"/>
      ''',
      6 =>
        '''
        <path d="M24 7 C15 7 9 13.5 9 22 C9 32 24 42 24 42 C24 42 39 32 39 22 C39 13.5 33 7 24 7 Z" fill="currentColor" fill-opacity="0.16" stroke="currentColor" stroke-width="2.5"/>
        <circle cx="24" cy="21" r="5.5" fill="$accent"/>
      ''',
      _ =>
        '''
        <path d="M9 15 L24 7 L39 15 V33 L24 41 L9 33 Z" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linejoin="round"/>
        <path d="M9 15 L24 23 L39 15 M24 23 V41" stroke="currentColor" stroke-width="2.2"/>
        <circle cx="24" cy="23" r="3.8" fill="$accent"/>
      ''',
    };
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" width="48" height="48">$body</svg>';
    out.add((id: 'theme_icon_${i.toString().padLeft(2, '0')}', svg: svg));
  }
  return out;
}

void main(List<String> args) {
  final root = Directory(
    args.isNotEmpty ? args[0] : Directory.current.path,
  ).absolute;
  final outDir = Directory(
    args.length > 1
        ? args[1]
        : '${root.path}/build/bench/fastsvg_onscreen_corpus',
  );
  final svgOut = Directory('${outDir.path}/svg')..createSync(recursive: true);
  final vecOut = Directory('${outDir.path}/vec')..createSync(recursive: true);

  final pubCache =
      Platform.environment['PUB_CACHE'] ??
      '${Platform.environment['HOME']}/.pub-cache';
  final pubHosted = Directory('$pubCache/hosted/pub.dev');

  final flutterSvgPkg = _findPubPkg(pubHosted, 'flutter_svg-');
  final mapLauncherPkg = _findPubPkg(pubHosted, 'map_launcher-');
  final countryFlagsPkg = _findPubPkg(pubHosted, 'country_flags-');

  final rejected = <Map<String, String>>[];
  final items = <String, List<Map<String, Object>>>{
    'stress': <Map<String, Object>>[],
    'heavy': <Map<String, Object>>[],
    'icons': <Map<String, Object>>[],
    'theme_icons': <Map<String, Object>>[],
  };
  final seenIds = <String>{};

  bool addEntry(String group, String id, String svg, String source) {
    if (!seenIds.add(id)) return false;
    try {
      FastSvgDocument.parse(svg);
    } catch (e) {
      rejected.add({'id': id, 'source': source, 'reason': 'fastsvg: $e'});
      return false;
    }
    final vec = _tryEncodeVec(svg, id);
    if (vec == null) {
      rejected.add({
        'id': id,
        'source': source,
        'reason': 'vgc.encodeSvg failed',
      });
      return false;
    }
    final svgBytes = utf8.encode(svg);
    File('${svgOut.path}/$id.svg').writeAsBytesSync(svgBytes);
    File('${vecOut.path}/$id.vec').writeAsBytesSync(vec);
    items[group]!.add({
      'id': id,
      'source': source,
      'svg_file': 'svg/$id.svg',
      'vec_file': 'vec/$id.vec',
      'svg_bytes': svgBytes.length,
      'vec_bytes': vec.length,
    });
    return true;
  }

  // 1. 5 Stress SVGs
  final stressDir = Directory('${root.path}/benchmark/fastsvg/stress');
  if (stressDir.existsSync()) {
    final files =
        stressDir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final name = f.uri.pathSegments.last.replaceAll('.svg', '');
      addEntry('stress', name, f.readAsStringSync(), f.path);
    }
  }

  // 2. 5 Heavy Real-World SVGs
  final heavyCandidates = <({String id, String path})>[
    (
      id: 'real_ghostscript_tiger',
      path: '$flutterSvgPkg/example/assets/wikimedia/Ghostscript_Tiger.svg',
    ),
    (
      id: 'real_firefox_logo',
      path: '$flutterSvgPkg/example/assets/wikimedia/Firefox_Logo_2017.svg',
    ),
    (
      id: 'real_blend_devil',
      path: '$flutterSvgPkg/example/assets/simple/blend_mode_devil.svg',
    ),
    (id: 'real_app_copilot', path: '$mapLauncherPkg/assets/icons/copilot.svg'),
    (id: 'real_flag_serbia', path: '$countryFlagsPkg/res/svg/rs.svg'),
  ];
  for (final c in heavyCandidates) {
    final f = File(c.path);
    if (f.existsSync()) {
      addEntry('heavy', c.id, f.readAsStringSync(), c.path);
    }
  }

  // 3. 100 Real-World Icons (map_launcher + country_flags + flutter_svg examples)
  void collectIcons(String dirPath, String prefix, int maxCount) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) return;
    final files =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    var added = 0;
    for (final f in files) {
      if (added >= maxCount || items['icons']!.length >= 100) break;
      final stem = f.uri.pathSegments.last
          .replaceAll('.svg', '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      if (addEntry('icons', '${prefix}_$stem', f.readAsStringSync(), f.path)) {
        added++;
      }
    }
  }

  if (mapLauncherPkg.isNotEmpty) {
    collectIcons('$mapLauncherPkg/assets/icons', 'map', 45);
  }
  if (countryFlagsPkg.isNotEmpty) {
    collectIcons('$countryFlagsPkg/res/svg', 'flag', 55);
  }
  if (flutterSvgPkg.isNotEmpty && items['icons']!.length < 100) {
    collectIcons('$flutterSvgPkg/example/assets/simple', 'fsvg', 40);
  }

  // 4. 32 Theme / currentColor UI Icons
  for (final t in _buildThemeIcons()) {
    addEntry('theme_icons', t.id, t.svg, 'generated:currentColor');
  }

  final manifest = <String, Object>{
    'generated_at': DateTime.now().toIso8601String(),
    'counts': {for (final e in items.entries) e.key: e.value.length},
    'rejected_count': rejected.length,
    'rejected': rejected,
    'groups': items,
  };
  File(
    '${outDir.path}/corpus_manifest.json',
  ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(manifest));
  stdout.writeln(jsonEncode(manifest['counts']));
  if (rejected.isNotEmpty) {
    stderr.writeln(
      'Rejected ${rejected.length} SVGs: ${rejected.map((r) => r['id']).join(', ')}',
    );
  }
}
