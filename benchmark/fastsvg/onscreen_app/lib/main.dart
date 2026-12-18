import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'adapters/svg_engine.dart';
import 'bench_config.dart';
import 'scenarios/scenarios.dart';

double _pct(List<double> sorted, double p) {
  if (sorted.isEmpty) return 0.0;
  final idx = ((sorted.length - 1) * p).round().clamp(0, sorted.length - 1);
  return sorted[idx];
}

double _r3(double v) => (v * 1000.0).roundToDouble() / 1000.0;

Map<String, Object> _stats(List<double> values) {
  if (values.isEmpty) {
    return {
      'p50': 0.0,
      'p90': 0.0,
      'p95': 0.0,
      'p99': 0.0,
      'max': 0.0,
      'mean': 0.0,
    };
  }
  final s = List<double>.from(values)..sort();
  final mean = s.reduce((a, b) => a + b) / s.length;
  return {
    'p50': _r3(_pct(s, 0.50)),
    'p90': _r3(_pct(s, 0.90)),
    'p95': _r3(_pct(s, 0.95)),
    'p99': _r3(_pct(s, 0.99)),
    'max': _r3(s.last),
    'mean': _r3(mean),
  };
}

void _writeMarker(String dir, String name, [String body = 'ok']) {
  File('$dir/$name').writeAsStringSync(body);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final config = BenchConfig.load();
  if (!File('${config.benchDir}/corpus/corpus_manifest.json').existsSync() &&
      !File('${config.benchDir}/corpus_manifest.json').existsSync()) {
    // Bootstrap launch (used on Android to initialize app-owned external files dir).
    runApp(
      WidgetsApp(
        color: const Color(0xFF0E1117),
        debugShowCheckedModeBanner: false,
        builder: _bootstrapBuilder,
      ),
    );
    return;
  }
  final engine = BenchEngine.parse(config.engine);
  final corpus = LoadedCorpus.loadFrom(config.benchDir);
  runApp(
    WidgetsApp(
      color: const Color(0xFF0E1117),
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.ltr,
        child: _BenchRunnerScreen(
          config: config,
          engine: engine,
          corpus: corpus,
        ),
      ),
    ),
  );
}

Widget _bootstrapBuilder(BuildContext context, Widget? child) {
  return const ColoredBox(color: Color(0xFF0E1117));
}

class _BenchRunnerScreen extends StatefulWidget {
  const _BenchRunnerScreen({
    required this.config,
    required this.engine,
    required this.corpus,
  });

  final BenchConfig config;
  final BenchEngine engine;
  final LoadedCorpus corpus;

  @override
  State<_BenchRunnerScreen> createState() => _BenchRunnerScreenState();
}

class _BenchRunnerScreenState extends State<_BenchRunnerScreen> {
  PreparedEngineAssets? _prepared;
  bool _ready = false;
  bool _finished = false;
  bool _measuring = false;
  String _status = 'Preparing...';

  // Steady-state FrameTiming samples
  final List<double> _buildMs = <double>[];
  final List<double> _rasterMs = <double>[];
  final List<double> _totalMs = <double>[];
  final List<int> _vsyncUs = <int>[];
  int _measureStartUs = 0;

  // S6 Cold Launch tracking
  final Stopwatch _coldSw = Stopwatch();
  List<SvgAssetEntry> _coldEntries = const <SvgAssetEntry>[];
  bool _coldMounted = false;
  bool _coldAllLoaded = false;
  double _coldLoadDoneMs = 0.0;
  bool _coldDone = false;

  Timer? _warmupTimer;
  Timer? _measureTimer;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
    _start();
  }

  @override
  void dispose() {
    _warmupTimer?.cancel();
    _measureTimer?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    _prepared?.dispose();
    super.dispose();
  }

  List<SvgAssetEntry> _entriesForScenario(String scenario) {
    final c = widget.corpus;
    return switch (scenario) {
      'S1' || 'S2' => c.icons,
      'S3' => <SvgAssetEntry>[
        c.stress.firstWhere(
          (e) => e.id.contains('particle_chart'),
          orElse: () => c.stress.first,
        ),
        ...c.themeIcons,
      ],
      'S4' => c.stress,
      'S5' => c.heavy,
      'S6' => <SvgAssetEntry>[...c.icons.take(64), ...c.stress],
      'S7' => <SvgAssetEntry>[
        c.stress.firstWhere(
          (e) => e.id.contains('patterns_and_images'),
          orElse: () => c.stress.last,
        ),
      ],
      _ => throw ArgumentError('Unknown scenario: $scenario'),
    };
  }

  Future<void> _start() async {
    final cfg = widget.config;
    if (cfg.scenario == 'S6') {
      // Cold launch: clear all caches, mount all 69 SVGs, wait for full render.
      svg.cache.clear();
      FastSvgRasterCache.instance.clear();
      _coldEntries = _entriesForScenario('S6');
      // Let Flutter finish initial splash/blank frame before starting TTFF clock.
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      _writeMarker(cfg.benchDir, 'WARMUP_DONE', 's6_start');
      _coldSw.start();
      setState(() {
        _coldMounted = true;
        _ready = true;
        _status = 'S6 Cold Launch (${widget.engine.id})';
      });
      return;
    }

    final entries = _entriesForScenario(cfg.scenario);
    final prepSw = Stopwatch()..start();
    final prepared = PreparedEngineAssets(
      engine: widget.engine,
      entries: entries,
    );
    await prepared.prepare();
    prepSw.stop();
    if (!mounted) return;

    setState(() {
      _prepared = prepared;
      _ready = true;
      _status = '${cfg.scenario} • ${widget.engine.label} (warmup)';
    });

    _warmupTimer = Timer(Duration(seconds: cfg.warmupSec), () {
      if (!mounted) return;
      _buildMs.clear();
      _rasterMs.clear();
      _totalMs.clear();
      _vsyncUs.clear();
      _measureStartUs = DateTime.now().microsecondsSinceEpoch;
      _measuring = true;
      _writeMarker(cfg.benchDir, 'WARMUP_DONE', '$_measureStartUs');
      setState(() {
        _status = '${cfg.scenario} • ${widget.engine.label} (measuring)';
      });

      _measureTimer = Timer(Duration(seconds: cfg.measureSec), () {
        if (!mounted) return;
        _measuring = false;
        _finishSteadyState(prepSw.elapsedMicroseconds / 1000.0);
      });
    });
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    if (widget.config.scenario == 'S6') {
      if (_coldAllLoaded && !_coldDone && timings.isNotEmpty) {
        _coldDone = true;
        _coldSw.stop();
        final ttffMs = _coldSw.elapsedMicroseconds / 1000.0;
        final last = timings.last;
        _finishColdLaunch(
          ttffMs: ttffMs,
          loadDoneMs: _coldLoadDoneMs,
          lastBuildMs: last.buildDuration.inMicroseconds / 1000.0,
          lastRasterMs: last.rasterDuration.inMicroseconds / 1000.0,
        );
      }
      return;
    }

    if (!_measuring) return;
    for (final t in timings) {
      _buildMs.add(t.buildDuration.inMicroseconds / 1000.0);
      _rasterMs.add(t.rasterDuration.inMicroseconds / 1000.0);
      _totalMs.add(t.totalSpan.inMicroseconds / 1000.0);
      _vsyncUs.add(t.timestampInMicroseconds(FramePhase.vsyncStart));
    }
  }

  void _finishColdLaunch({
    required double ttffMs,
    required double loadDoneMs,
    required double lastBuildMs,
    required double lastRasterMs,
  }) {
    final cfg = widget.config;
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final out = <String, Object>{
      'engine': widget.engine.id,
      'scenario': cfg.scenario,
      'item_count': _coldEntries.length,
      'ttff_ms': _r3(ttffMs),
      'load_complete_ms': _r3(loadDoneMs),
      'final_frame_build_ms': _r3(lastBuildMs),
      'final_frame_raster_ms': _r3(lastRasterMs),
      'device_pixel_ratio': view.devicePixelRatio,
      'physical_size': [view.physicalSize.width, view.physicalSize.height],
      'process_rss_mb': _r3(ProcessInfo.currentRss / (1024 * 1024)),
      'max_rss_mb': _r3(ProcessInfo.maxRss / (1024 * 1024)),
    };
    _emitAndExit(out);
  }

  void _finishSteadyState(double prepareMs) {
    final cfg = widget.config;
    final elapsedSec =
        (DateTime.now().microsecondsSinceEpoch - _measureStartUs) / 1e6;
    final frameCount = _totalMs.length;
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final displayHz = view.display.refreshRate;
    final effectiveHz = displayHz > 10.0 ? displayHz : cfg.targetRefreshHz;
    final budgetMs = 1000.0 / effectiveHz;
    var jank1x = 0;
    var jank2x = 0;
    for (final ms in _totalMs) {
      if (ms > budgetMs) jank1x++;
      if (ms > budgetMs * 2.0) jank2x++;
    }
    final fps = elapsedSec > 0 ? frameCount / elapsedSec : 0.0;

    final out = <String, Object>{
      'engine': widget.engine.id,
      'scenario': cfg.scenario,
      'prepare_ms': _r3(prepareMs),
      'measure_sec': _r3(elapsedSec),
      'target_refresh_hz': _r3(effectiveHz),
      'frame_budget_ms': _r3(budgetMs),
      'frame_count': frameCount,
      'effective_fps': _r3(fps),
      'jank_1x_count': jank1x,
      'jank_2x_count': jank2x,
      'jank_1x_pct': frameCount == 0 ? 0.0 : _r3(jank1x * 100.0 / frameCount),
      'jank_2x_pct': frameCount == 0 ? 0.0 : _r3(jank2x * 100.0 / frameCount),
      'ui_build_ms': _stats(_buildMs),
      'raster_gpu_ms': _stats(_rasterMs),
      'total_frame_ms': _stats(_totalMs),
      'device_pixel_ratio': view.devicePixelRatio,
      'physical_size': [view.physicalSize.width, view.physicalSize.height],
      'process_rss_mb': _r3(ProcessInfo.currentRss / (1024 * 1024)),
      'max_rss_mb': _r3(ProcessInfo.maxRss / (1024 * 1024)),
    };
    _emitAndExit(out);
  }

  void _emitAndExit(Map<String, Object> out) {
    final cfg = widget.config;
    final encoded = const JsonEncoder.withIndent('  ').convert(out);
    File('${cfg.benchDir}/bench_result.json').writeAsStringSync(encoded);
    _writeMarker(cfg.benchDir, 'BENCH_DONE', 'ok');
    setState(() {
      _finished = true;
      _status = 'DONE';
    });
    // On macOS, wait briefly so host can optionally capture a screenshot / RSS,
    // then exit cleanly. On Android, host runs meminfo & am force-stop.
    if (Platform.isMacOS) {
      Future<void>.delayed(const Duration(milliseconds: 600), () => exit(0));
    }
  }

  Widget _buildScenarioBody() {
    final cfg = widget.config;
    if (cfg.scenario == 'S6') {
      if (!_coldMounted) return const SizedBox.shrink();
      return S6ColdLaunchScenario(
        engine: widget.engine,
        entries: _coldEntries,
        onAllLoaded: () {
          _coldLoadDoneMs = _coldSw.elapsedMicroseconds / 1000.0;
          _coldAllLoaded = true;
          // Ensure a frame is scheduled so addTimingsCallback fires with the
          // completed rasterized grid.
          SchedulerBinding.instance.scheduleFrame();
          // Fallback safety timer in case the final FrameTiming already fired
          // on the exact same frame as onAllLoaded.
          Future<void>.delayed(const Duration(milliseconds: 80), () {
            if (_coldDone || !mounted) return;
            _coldDone = true;
            _coldSw.stop();
            _finishColdLaunch(
              ttffMs: _coldLoadDoneMs,
              loadDoneMs: _coldLoadDoneMs,
              lastBuildMs: 0.0,
              lastRasterMs: 0.0,
            );
          });
        },
      );
    }

    final prepared = _prepared;
    if (!_ready || prepared == null) {
      return Center(child: Text(_status));
    }

    return switch (cfg.scenario) {
      'S1' => S1IconWallScenario(assets: prepared),
      'S2' => S2ScrollFeedScenario(assets: prepared),
      'S3' => S3ThemeSwitchScenario(
        assets: prepared,
        chartEntry: prepared.entries.first,
        themeIcons: prepared.entries.sublist(1),
      ),
      'S4' || 'S5' || 'S7' => PanZoomShowcaseScenario(assets: prepared),
      _ => Center(child: Text('Unknown scenario: ${cfg.scenario}')),
    };
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0E1117),
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildScenarioBody(),
            if (!_finished)
              Positioned(
                top: 4,
                right: 6,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xAA000000),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        _status,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
