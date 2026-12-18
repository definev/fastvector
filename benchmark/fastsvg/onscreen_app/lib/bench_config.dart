import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const String kDefaultAndroidBenchDir =
    '/storage/emulated/0/Android/data/dev.fastvector.fastsvg_onscreen_bench/files';

final class SvgAssetEntry {
  const SvgAssetEntry({
    required this.id,
    required this.group,
    required this.svgText,
    required this.vecBytes,
  });

  final String id;
  final String group;
  final String svgText;
  final Uint8List vecBytes;
}

final class BenchConfig {
  const BenchConfig({
    required this.benchDir,
    required this.engine,
    required this.scenario,
    required this.warmupSec,
    required this.measureSec,
    required this.targetRefreshHz,
  });

  final String benchDir;
  final String engine;
  final String scenario;
  final int warmupSec;
  final int measureSec;
  final double targetRefreshHz;

  static String resolveBenchDir() {
    const fromDefine = String.fromEnvironment('BENCH_DIR');
    if (fromDefine.isNotEmpty) return fromDefine;
    final fromEnv = Platform.environment['FASTSVG_BENCH_DIR'];
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
    if (Platform.isAndroid) return kDefaultAndroidBenchDir;
    return '/tmp/fastsvg_onscreen_bench';
  }

  static BenchConfig load() {
    final dir = resolveBenchDir();
    final cfgFile = File('$dir/bench_config.json');
    if (!cfgFile.existsSync()) {
      return BenchConfig(
        benchDir: dir,
        engine: 'fastsvg_vector',
        scenario: 'S1',
        warmupSec: 3,
        measureSec: 10,
        targetRefreshHz: 60.0,
      );
    }
    final raw = jsonDecode(cfgFile.readAsStringSync()) as Map<String, dynamic>;
    return BenchConfig(
      benchDir: dir,
      engine: (raw['engine'] as String?) ?? 'fastsvg_vector',
      scenario: (raw['scenario'] as String?) ?? 'S1',
      warmupSec: (raw['warmup_sec'] as num?)?.toInt() ?? 3,
      measureSec: (raw['measure_sec'] as num?)?.toInt() ?? 10,
      targetRefreshHz: (raw['target_refresh_hz'] as num?)?.toDouble() ?? 60.0,
    );
  }
}

final class LoadedCorpus {
  const LoadedCorpus({
    required this.stress,
    required this.heavy,
    required this.icons,
    required this.themeIcons,
  });

  final List<SvgAssetEntry> stress;
  final List<SvgAssetEntry> heavy;
  final List<SvgAssetEntry> icons;
  final List<SvgAssetEntry> themeIcons;

  static LoadedCorpus loadFrom(String benchDir) {
    final corpusRoot = Directory('$benchDir/corpus').existsSync()
        ? '$benchDir/corpus'
        : benchDir;
    final manifestFile = File('$corpusRoot/corpus_manifest.json');
    if (!manifestFile.existsSync()) {
      throw StateError('Missing corpus_manifest.json in $corpusRoot');
    }
    final manifest =
        jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    final groups = manifest['groups'] as Map<String, dynamic>;

    List<SvgAssetEntry> loadGroup(String name) {
      final list = (groups[name] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>();
      return list
          .map((item) {
            final id = item['id'] as String;
            final svgPath = '$corpusRoot/${item['svg_file']}';
            final vecPath = '$corpusRoot/${item['vec_file']}';
            return SvgAssetEntry(
              id: id,
              group: name,
              svgText: File(svgPath).readAsStringSync(),
              vecBytes: File(vecPath).readAsBytesSync(),
            );
          })
          .toList(growable: false);
    }

    return LoadedCorpus(
      stress: loadGroup('stress'),
      heavy: loadGroup('heavy'),
      icons: loadGroup('icons'),
      themeIcons: loadGroup('theme_icons'),
    );
  }
}
