// End-to-end on-screen display stress benchmark harness for FastLottie (Flutter --release, Impeller/Vulkan).
// Reads scenario config from /storage/emulated/0/Android/data/com.example.fastlottie_example/files/stress_config.json:
//   {"scenario": "S1"|"S2"|"S3"|"S4"|"S5", "mode": "raster"|"vector", "warmup_sec": 3, "measure_sec": 10}
// Writes:
//   WARMUP_DONE (marker when steady-state measurement starts, synced with host SurfaceFlinger/CPU/meminfo)
//   stress_result.json + STRESS_DONE (when finished)
// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:fastlottie/fastlottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

const String _appFilesDir =
    '/storage/emulated/0/Android/data/com.example.fastlottie_example/files';
const double _budgetMs = 1000.0 / 90.0; // Pixel 7a 90 Hz = 11.111 ms

final class _FixtureEntry {
  const _FixtureEntry({
    required this.name,
    required this.category,
    required this.jsonPath,
  });

  final String name;
  final String category;
  final String jsonPath;
}

List<_FixtureEntry> _parseManifest(String path) {
  final lines = File(path).readAsLinesSync();
  final entries = <_FixtureEntry>[];
  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final cols = line.split('\t');
    if (cols.length < 3) continue;
    entries.add(
      _FixtureEntry(name: cols[0], category: cols[1], jsonPath: cols[2]),
    );
  }
  return entries;
}

double _pctSorted(List<double> sorted, double p) {
  if (sorted.isEmpty) return 0.0;
  final idx = ((sorted.length - 1) * p).round().clamp(0, sorted.length - 1);
  return sorted[idx];
}

double _r3(double v) => double.parse(v.toStringAsFixed(3));

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _StressApp());
}

class _StressApp extends StatelessWidget {
  const _StressApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: _StressScreen(),
    );
  }
}

class _StressScreen extends StatefulWidget {
  const _StressScreen();

  @override
  State<_StressScreen> createState() => _StressScreenState();
}

class _StressScreenState extends State<_StressScreen>
    with SingleTickerProviderStateMixin {
  String _scenario = 'S1';
  String _modeName = 'raster';
  int _warmupSec = 3;
  int _measureSec = 10;

  late final FastLottieRasterCache _rasterCache = FastLottieRasterCache(
    maximumBytes: 64 * 1024 * 1024,
    maximumCompressedMemoryBytes: 24 * 1024 * 1024,
  );
  late final FastLottiePictureCache _pictureCache = FastLottiePictureCache();

  List<FastLottieComposition> _compositions = const [];
  String _status = 'Loading...';
  bool _measuring = false;
  bool _finished = false;
  double _ttffMs = 0.0;
  double _ttffUiPostFrameMs = 0.0;
  double _loadMs = 0.0;

  // Steady-state cache delta baselines captured at the start of measurement.
  int _baseRasterHits = 0;
  int _baseRasterMisses = 0;
  int _baseResidentStripHits = 0;
  int _baseBufferSwaps = 0;
  int _baseWorkerDispatches = 0;
  int _baseVectorRasterizedFrames = 0;
  int _baseCompressedCacheHits = 0;
  int _baseSkippedImageUploads = 0;
  int _baseSurfacePresents = 0;
  int _basePictureHits = 0;
  int _basePictureMisses = 0;

  final List<double> _buildMs = <double>[];
  final List<double> _rasterMs = <double>[];
  final List<double> _totalMs = <double>[];
  int _overBudgetUi = 0;
  int _overBudgetRaster = 0;
  int _overBudgetTotal = 0;

  final ScrollController _scrollController = ScrollController();
  Ticker? _scrollTicker;
  Duration _lastScrollElapsed = Duration.zero;
  double _scrollDir = 1.0;

  FastLottieRenderMode get _renderMode => _modeName == 'vector'
      ? FastLottieRenderMode.vector(pictureCache: _pictureCache)
      : FastLottieRenderMode.raster(cache: _rasterCache);

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _boot();
  }

  @override
  void dispose() {
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _scrollTicker?.dispose();
    _scrollController.dispose();
    _rasterCache.dispose();
    _pictureCache.dispose();
    super.dispose();
  }

  void _onTimings(List<FrameTiming> timings) {
    if (!_measuring || _finished) return;
    for (final t in timings) {
      final b = t.buildDuration.inMicroseconds / 1000.0;
      final r = t.rasterDuration.inMicroseconds / 1000.0;
      final tot = t.totalSpan.inMicroseconds / 1000.0;
      _buildMs.add(b);
      _rasterMs.add(r);
      _totalMs.add(tot);
      if (b > _budgetMs) _overBudgetUi++;
      if (r > _budgetMs) _overBudgetRaster++;
      if (tot > _budgetMs) _overBudgetTotal++;
    }
  }

  void _startAutoScroll() {
    _scrollTicker = createTicker((elapsed) {
      if (!_scrollController.hasClients) return;
      final dt = (elapsed - _lastScrollElapsed).inMicroseconds / 1e6;
      _lastScrollElapsed = elapsed;
      if (dt <= 0 || dt > 0.2) return;
      final pos = _scrollController.position;
      if (pos.maxScrollExtent <= 0) return;
      var next = _scrollController.offset + _scrollDir * 600.0 * dt;
      if (next >= pos.maxScrollExtent) {
        next = pos.maxScrollExtent;
        _scrollDir = -1.0;
      } else if (next <= 0.0) {
        next = 0.0;
        _scrollDir = 1.0;
      }
      _scrollController.jumpTo(next);
    })..start();
  }

  Future<void> _boot() async {
    try {
      final cfgFile = File('$_appFilesDir/stress_config.json');
      if (!cfgFile.existsSync()) {
        setState(() => _status = 'Waiting for stress_config.json');
        return;
      }
      final cfg =
          jsonDecode(cfgFile.readAsStringSync()) as Map<String, dynamic>;
      _scenario = (cfg['scenario'] as String?) ?? 'S1';
      _modeName = (cfg['mode'] as String?) ?? 'raster';
      _warmupSec = (cfg['warmup_sec'] as num?)?.toInt() ?? 3;
      _measureSec = (cfg['measure_sec'] as num?)?.toInt() ?? 10;

      for (final f in ['WARMUP_DONE', 'STRESS_DONE', 'STRESS_ERROR']) {
        final file = File('$_appFilesDir/$f');
        if (file.existsSync()) file.deleteSync();
      }

      final fixtures = _parseManifest('$_appFilesDir/corpus/manifest.tsv');
      final isVector = _modeName == 'vector';

      final swCold = Stopwatch()..start();

      final List<FastLottieComposition> loaded;
      if (_scenario == 'S2' || _scenario == 'S3') {
        final target = fixtures.firstWhere(
          (f) => f.name == 'tg_vicat_1',
          orElse: () => fixtures.first,
        );
        final bytes = await File(target.jsonPath).readAsBytes();
        final comp = await FastLottieComposition.fromBytesAsync(
          bytes,
          prepareForVector: isVector,
        );
        loaded = [comp];
      } else {
        // S1, S4, S5: load all 16 unique fixtures in parallel via compile pool
        loaded = await Future.wait(
          fixtures.map((fx) async {
            final bytes = await File(fx.jsonPath).readAsBytes();
            return FastLottieComposition.fromBytesAsync(
              bytes,
              prepareForVector: isVector,
            );
          }),
        );
      }

      _loadMs = swCold.elapsedMicroseconds / 1000.0;

      if (!mounted) return;
      setState(() {
        _compositions = loaded;
        _status = '$_scenario ($_modeName)';
      });

      // Wait for the first rendered frame containing the mounted animations.
      final firstFrameCompleter = Completer<void>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!firstFrameCompleter.isCompleted) {
          firstFrameCompleter.complete();
        }
      });
      await firstFrameCompleter.future;
      _ttffUiPostFrameMs = swCold.elapsedMicroseconds / 1000.0;

      // Capture the first frame's exact GPU raster duration from FrameTiming
      // without adding Flutter's ~1s FrameTiming batch-delivery delay to TTFF.
      double firstRasterMs = 0.0;
      final rasterDone = Completer<void>();
      void onceTiming(List<FrameTiming> ts) {
        if (!rasterDone.isCompleted && ts.isNotEmpty) {
          firstRasterMs = ts.first.rasterDuration.inMicroseconds / 1000.0;
          rasterDone.complete();
        }
      }

      SchedulerBinding.instance.addTimingsCallback(onceTiming);
      await rasterDone.future.timeout(
        const Duration(seconds: 2),
        onTimeout: () {},
      );
      SchedulerBinding.instance.removeTimingsCallback(onceTiming);
      swCold.stop();
      _ttffMs = _ttffUiPostFrameMs + firstRasterMs;

      if (_scenario == 'S5') {
        // Cold launch storm: wait 500ms settle so meminfo can snapshot, then emit result
        File('$_appFilesDir/WARMUP_DONE').writeAsStringSync('OK\n');
        await Future<void>.delayed(const Duration(milliseconds: 800));
        _finish();
        return;
      }

      if (_scenario == 'S4') {
        _startAutoScroll();
      }

      // Warmup phase
      await Future<void>.delayed(Duration(seconds: _warmupSec));
      if (!mounted) return;

      // Start steady-state measurement window
      _buildMs.clear();
      _rasterMs.clear();
      _totalMs.clear();
      _overBudgetUi = 0;
      _overBudgetRaster = 0;
      _overBudgetTotal = 0;
      _baseRasterHits = _rasterCache.hits;
      _baseRasterMisses = _rasterCache.misses;
      _baseResidentStripHits = _rasterCache.residentStripHits;
      _baseBufferSwaps = _rasterCache.bufferSwaps;
      _baseWorkerDispatches = _rasterCache.workerDispatches;
      _baseVectorRasterizedFrames = _rasterCache.vectorRasterizedFrames;
      _baseCompressedCacheHits = _rasterCache.compressedCacheHits;
      _baseSkippedImageUploads = _rasterCache.skippedImageUploads;
      _baseSurfacePresents = _rasterCache.surfacePresents;
      _basePictureHits = _pictureCache.hits;
      _basePictureMisses = _pictureCache.misses;
      _measuring = true;
      File('$_appFilesDir/WARMUP_DONE').writeAsStringSync('OK\n');

      await Future<void>.delayed(Duration(seconds: _measureSec));
      _measuring = false;
      _finish();
    } catch (e, st) {
      File('$_appFilesDir/STRESS_ERROR').writeAsStringSync('$e\n$st');
      setState(() => _status = 'ERROR: $e');
    }
  }

  void _finish() {
    _finished = true;
    final bSorted = List<double>.from(_buildMs)..sort();
    final rSorted = List<double>.from(_rasterMs)..sort();
    final tSorted = List<double>.from(_totalMs)..sort();
    final n = tSorted.length;

    final report = <String, Object?>{
      'engine': 'fastlottie_$_modeName',
      'scenario': _scenario,
      'mode': _modeName,
      'dart_version': Platform.version.split('\n').first,
      'load_ms': _r3(_loadMs),
      'ttff_ms': _r3(_ttffMs),
      'ttff_ui_postframe_ms': _r3(_ttffUiPostFrameMs),
      'frames': n,
      'ui_p50_ms': _r3(_pctSorted(bSorted, 0.50)),
      'ui_p95_ms': _r3(_pctSorted(bSorted, 0.95)),
      'ui_max_ms': _r3(bSorted.isEmpty ? 0.0 : bSorted.last),
      'raster_p50_ms': _r3(_pctSorted(rSorted, 0.50)),
      'raster_p95_ms': _r3(_pctSorted(rSorted, 0.95)),
      'raster_max_ms': _r3(rSorted.isEmpty ? 0.0 : rSorted.last),
      'total_p50_ms': _r3(_pctSorted(tSorted, 0.50)),
      'total_p95_ms': _r3(_pctSorted(tSorted, 0.95)),
      'total_max_ms': _r3(tSorted.isEmpty ? 0.0 : tSorted.last),
      'over_budget_ui': _overBudgetUi,
      'over_budget_raster': _overBudgetRaster,
      'over_budget_total': _overBudgetTotal,
      'jank_pct_ui_or_raster': n > 0
          ? _r3(100.0 * math.max(_overBudgetUi, _overBudgetRaster) / n)
          : 0.0,
      'jank_pct_total': n > 0 ? _r3(100.0 * _overBudgetTotal / n) : 0.0,
      'peak_rss_bytes': ProcessInfo.maxRss,
      'cache_telemetry': _modeName == 'vector'
          ? <String, Object?>{
              'picture_hits_window': _pictureCache.hits - _basePictureHits,
              'picture_misses_window':
                  _pictureCache.misses - _basePictureMisses,
              'picture_hits_total': _pictureCache.hits,
              'picture_misses_total': _pictureCache.misses,
              'picture_cached_frames': _pictureCache.cachedFrames,
              'picture_entries': _pictureCache.entries,
            }
          : <String, Object?>{
              'raster_hits_window': _rasterCache.hits - _baseRasterHits,
              'raster_misses_window': _rasterCache.misses - _baseRasterMisses,
              'resident_strip_hits_window':
                  _rasterCache.residentStripHits - _baseResidentStripHits,
              'buffer_swaps_window':
                  _rasterCache.bufferSwaps - _baseBufferSwaps,
              'worker_dispatches_window':
                  _rasterCache.workerDispatches - _baseWorkerDispatches,
              'vector_rasterized_window':
                  _rasterCache.vectorRasterizedFrames -
                  _baseVectorRasterizedFrames,
              'compressed_hits_window':
                  _rasterCache.compressedCacheHits - _baseCompressedCacheHits,
              'skipped_uploads_window':
                  _rasterCache.skippedImageUploads - _baseSkippedImageUploads,
              'surface_presents_window':
                  _rasterCache.surfacePresents - _baseSurfacePresents,
              'surface_presents_total': _rasterCache.surfacePresents,
              'hardware_surface_entries': _rasterCache.hardwareSurfaceEntries,
              'surface_gpu_mib': _r3(
                _rasterCache.surfaceGpuBytes / (1024 * 1024),
              ),
              'raster_hits_total': _rasterCache.hits,
              'raster_misses_total': _rasterCache.misses,
              'resident_strip_hits_total': _rasterCache.residentStripHits,
              'worker_dispatches_total': _rasterCache.workerDispatches,
              'vector_rasterized_total': _rasterCache.vectorRasterizedFrames,
              'compressed_hits_total': _rasterCache.compressedCacheHits,
              'gpu_mib': _r3(_rasterCache.gpuBytes / (1024 * 1024)),
              'reserved_gpu_mib': _r3(
                _rasterCache.reservedBytes / (1024 * 1024),
              ),
              'parked_gpu_mib': _r3(
                _rasterCache.parkedGpuBytes / (1024 * 1024),
              ),
              'compressed_ram_mib': _r3(
                _rasterCache.compressedRamBytes / (1024 * 1024),
              ),
              'entries': _rasterCache.entries,
            },
    };

    File('$_appFilesDir/stress_result.json')
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(report));
    File('$_appFilesDir/STRESS_DONE').writeAsStringSync('OK\n');
    print('FASTLOTTIE_STRESS_DONE: $_scenario ($_modeName)');
  }

  Widget _buildBody() {
    if (_compositions.isEmpty) {
      return Center(
        child: Text(_status, style: const TextStyle(color: Colors.white)),
      );
    }

    final mode = _renderMode;
    switch (_scenario) {
      case 'S1':
      case 'S5':
        return Center(
          child: SizedBox(
            width: 376,
            height: 376,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: _compositions.length,
              itemBuilder: (context, index) => FastLottie(
                composition: _compositions[index],
                width: 88,
                height: 88,
                mode: mode,
                repeat: true,
                animate: true,
              ),
            ),
          ),
        );
      case 'S2':
        final comp = _compositions.first;
        return Center(
          child: SizedBox(
            width: 344,
            height: 516,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: 24,
              itemBuilder: (context, index) => FastLottie(
                composition: comp,
                width: 80,
                height: 80,
                mode: mode,
                repeat: true,
                animate: true,
              ),
            ),
          ),
        );
      case 'S3':
        return Center(
          child: FastLottie(
            composition: _compositions.first,
            width: 380,
            height: 380,
            mode: mode,
            repeat: true,
            animate: true,
          ),
        );
      case 'S4':
        return ListView.builder(
          controller: _scrollController,
          itemCount: 60,
          itemExtent: 96,
          itemBuilder: (context, row) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List<Widget>.generate(4, (col) {
                final idx = (row * 4 + col) % _compositions.length;
                return FastLottie(
                  composition: _compositions[idx],
                  key: ValueKey<int>(row * 4 + col),
                  width: 88,
                  height: 88,
                  mode: mode,
                  repeat: true,
                  animate: true,
                );
              }),
            );
          },
        );
      default:
        return Center(
          child: Text(
            'Unknown scenario $_scenario',
            style: const TextStyle(color: Colors.white),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101216),
      body: SafeArea(child: _buildBody()),
    );
  }
}
