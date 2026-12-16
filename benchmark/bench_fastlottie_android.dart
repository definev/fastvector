// Android Flutter AOT (--release) software renderer benchmark harness for fastlottie.
// Mirrors benchmark/bench_fastlottie.dart with identical timing, corpus, and JSON schema,
// plus CPU core pinning via libc sched_setaffinity for fair big-core comparison on Android.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastvector/kernels.dart';
import 'package:flutter/material.dart';

const String _appFilesDir =
    '/storage/emulated/0/Android/data/com.example.fastlottie_example/files';
const int _pinCpu = 6; // Pixel 7a Cortex-X1 big core (2.85 GHz)
const List<int> _sizes = <int>[128, 256, 512];
const int _warmup = 3;
const int _rounds = 15;
const int _loadRounds = 15;
const int _verifySize = 256;

typedef _MallocNative = ffi.Pointer<ffi.Void> Function(ffi.IntPtr size);
typedef _MallocDart = ffi.Pointer<ffi.Void> Function(int size);
typedef _FreeNative = ffi.Void Function(ffi.Pointer<ffi.Void> ptr);
typedef _FreeDart = void Function(ffi.Pointer<ffi.Void> ptr);
typedef _SchedSetAffinityNative = ffi.Int32 Function(
  ffi.Int32 pid,
  ffi.IntPtr cpusetsize,
  ffi.Pointer<ffi.Uint64> mask,
);
typedef _SchedSetAffinityDart = int Function(
  int pid,
  int cpusetsize,
  ffi.Pointer<ffi.Uint64> mask,
);
typedef _SchedGetCpuNative = ffi.Int32 Function();
typedef _SchedGetCpuDart = int Function();

Map<String, int> _pinCurrentThreadToCpu(int cpu) {
  try {
    final libc = ffi.DynamicLibrary.process();
    final mallocFn = libc.lookupFunction<_MallocNative, _MallocDart>('malloc');
    final freeFn = libc.lookupFunction<_FreeNative, _FreeDart>('free');
    final setAff = libc
        .lookupFunction<_SchedSetAffinityNative, _SchedSetAffinityDart>(
          'sched_setaffinity',
        );
    final getCpu = libc.lookupFunction<_SchedGetCpuNative, _SchedGetCpuDart>(
      'sched_getcpu',
    );
    final maskPtr = mallocFn(128).cast<ffi.Uint64>();
    for (var i = 0; i < 16; i++) {
      maskPtr[i] = 0;
    }
    maskPtr[cpu ~/ 64] = 1 << (cpu % 64);
    final rc = setAff(0, 128, maskPtr);
    freeFn(maskPtr.cast<ffi.Void>());
    final current = getCpu();
    return {'rc': rc, 'cpu': current};
  } catch (e) {
    print('FASTLOTTIE_BENCH_AFFINITY_ERR: $e');
    return {'rc': -1, 'cpu': -1};
  }
}

final class _FixtureEntry {
  const _FixtureEntry({
    required this.name,
    required this.category,
    required this.jsonPath,
    required this.totalFrames,
    required this.frames,
    required this.verifyFrame,
  });

  final String name;
  final String category;
  final String jsonPath;
  final int totalFrames;
  final List<int> frames;
  final int verifyFrame;
}

int _fnv1a32(Uint32List words, int count) {
  var h = 0x811c9dc5;
  for (var i = 0; i < count; i++) {
    final w = words[i];
    h ^= w & 0xff;
    h = (h * 0x01000193) & 0xffffffff;
    h ^= (w >>> 8) & 0xff;
    h = (h * 0x01000193) & 0xffffffff;
    h ^= (w >>> 16) & 0xff;
    h = (h * 0x01000193) & 0xffffffff;
    h ^= (w >>> 24) & 0xff;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h;
}

int _countNonZero(Uint32List words, int count) {
  var nz = 0;
  for (var i = 0; i < count; i++) {
    if (words[i] != 0) nz++;
  }
  return nz;
}

List<int> _parseCsvInts(String s) {
  final out = <int>[];
  for (final tok in s.split(',')) {
    final t = tok.trim();
    if (t.isNotEmpty) out.add(int.parse(t));
  }
  return out;
}

List<_FixtureEntry> _parseManifest(String path) {
  final lines = File(path).readAsLinesSync();
  final entries = <_FixtureEntry>[];
  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final cols = line.split('\t');
    if (cols.length < 6) continue;
    entries.add(
      _FixtureEntry(
        name: cols[0],
        category: cols[1],
        jsonPath: cols[2],
        totalFrames: int.parse(cols[3]),
        frames: _parseCsvInts(cols[4]),
        verifyFrame: int.parse(cols[5]),
      ),
    );
  }
  return entries;
}

double _percentileSorted(List<double> v, double p) {
  if (v.isEmpty) return 0.0;
  final idx = ((v.length - 1) * p).round().clamp(0, v.length - 1);
  return v[idx];
}

Map<String, Object?> _runMode({
  required List<_FixtureEntry> fixtures,
  required String mode,
  required bool retainCoverage,
  required bool temporalTiles,
  required String dumpDir,
}) {
  final aff = _pinCurrentThreadToCpu(_pinCpu);
  final preferNative = mode == 'ffi';
  final fixtureReports = <String, Object?>{};
  final swFreq = Stopwatch().frequency;

  if (dumpDir.isNotEmpty) {
    Directory(dumpDir).createSync(recursive: true);
  }

  for (final fx in fixtures) {
    final jsonStr = File(fx.jsonPath).readAsStringSync();

    // Phase A: Load + JSON decode + RasterScene.compile (from RAM string)
    final loadUs = <double>[];
    final compileOnlyUs = <double>[];
    RasterScene? scene;
    for (var r = 0; r < _loadRounds; r++) {
      final swTotal = Stopwatch()..start();
      final doc = jsonDecode(jsonStr) as Map<String, dynamic>;
      final swCompile = Stopwatch()..start();
      final s = RasterScene.compile(doc, const FastLottieOptions());
      swCompile.stop();
      swTotal.stop();
      loadUs.add(swTotal.elapsedTicks * 1e6 / swFreq);
      compileOnlyUs.add(swCompile.elapsedTicks * 1e6 / swFreq);
      if (r + 1 == _loadRounds) {
        scene = s;
      } else {
        s.dispose();
      }
    }
    loadUs.sort();
    compileOnlyUs.sort();
    final loadMedian = loadUs[loadUs.length ~/ 2];
    final loadMean = loadUs.reduce((a, b) => a + b) / loadUs.length;
    final compileMedian = compileOnlyUs[compileOnlyUs.length ~/ 2];

    final activeScene = scene!;
    final totalFrames = math.max(
      1,
      (activeScene.end - activeScene.start).round(),
    );
    final maxOffset = math.max(0, totalFrames - 1);

    if (dumpDir.isNotEmpty) {
      final vpix = NativePixelBuffer(_verifySize * _verifySize);
      final vws = RasterWorkspace(
        initialHeight: _verifySize,
        preferNative: preferNative,
        retainCoverage: false,
        nativeStroke: preferNative,
        temporalTiles: temporalTiles,
        temporalReuseDst: temporalTiles,
      );
      final vf = activeScene.start + fx.verifyFrame.clamp(0, maxOffset);
      renderSceneSoftware(activeScene, vf, vpix, _verifySize, _verifySize, vws);
      final outBytes = Uint8List.view(
        vpix.typedList.buffer,
        vpix.typedList.offsetInBytes,
        _verifySize * _verifySize * 4,
      );
      File('$dumpDir/${fx.name}.argb').writeAsBytesSync(outBytes);
      vws.dispose();
      vpix.dispose();
    }

    final sizeReports = <String, Object?>{};
    for (final size in _sizes) {
      final pixelCount = size * size;
      final pixels = NativePixelBuffer(pixelCount);
      final ws = RasterWorkspace(
        initialHeight: size,
        preferNative: preferNative,
        retainCoverage: retainCoverage,
        retainLoopCoverage: retainCoverage,
        nativeStroke: preferNative,
        temporalTiles: temporalTiles,
        temporalReuseDst: temporalTiles,
      );

      final frameValues = List<double>.generate(
        fx.frames.length,
        (i) => activeScene.start + fx.frames[i].clamp(0, maxOffset),
      );

      for (var w = 0; w < _warmup; w++) {
        for (final f in frameValues) {
          renderSceneSoftware(activeScene, f, pixels, size, size, ws);
        }
      }

      var checksum = 0x811c9dc5;
      var totalNonZero = 0;
      for (final f in frameValues) {
        renderSceneSoftware(activeScene, f, pixels, size, size, ws);
        checksum ^= _fnv1a32(pixels.typedList, pixelCount);
        totalNonZero += _countNonZero(pixels.typedList, pixelCount);
      }

      final perRoundUs = <double>[];
      for (var r = 0; r < _rounds; r++) {
        final sw = Stopwatch()..start();
        for (final f in frameValues) {
          renderSceneSoftware(activeScene, f, pixels, size, size, ws);
        }
        sw.stop();
        perRoundUs.add(sw.elapsedTicks * 1e6 / (swFreq * frameValues.length));
      }

      perRoundUs.sort();
      final medianUs = perRoundUs[perRoundUs.length ~/ 2];
      final meanUs = perRoundUs.reduce((a, b) => a + b) / perRoundUs.length;
      final p95Us = _percentileSorted(perRoundUs, 0.95);
      final minUs = perRoundUs.first;
      final maxUs = perRoundUs.last;
      final fpsMedian = medianUs > 0.0 ? 1e6 / medianUs : 0.0;

      sizeReports['${size}x$size'] = {
        'median_us': double.parse(medianUs.toStringAsFixed(3)),
        'mean_us': double.parse(meanUs.toStringAsFixed(3)),
        'p95_us': double.parse(p95Us.toStringAsFixed(3)),
        'min_us': double.parse(minUs.toStringAsFixed(3)),
        'max_us': double.parse(maxUs.toStringAsFixed(3)),
        'fps_median': double.parse(fpsMedian.toStringAsFixed(3)),
        'checksum': checksum.toRadixString(16).padLeft(8, '0'),
        'avg_non_zero_pixels': double.parse(
          (totalNonZero / frameValues.length).toStringAsFixed(3),
        ),
      };

      ws.dispose();
      pixels.dispose();
    }

    activeScene.dispose();
    fixtureReports[fx.name] = {
      'category': fx.category,
      'total_frames_reported': totalFrames,
      'sample_frames': fx.frames.length,
      'load_median_us': double.parse(loadMedian.toStringAsFixed(3)),
      'load_mean_us': double.parse(loadMean.toStringAsFixed(3)),
      'compile_only_median_us': double.parse(compileMedian.toStringAsFixed(3)),
      'sizes': sizeReports,
    };
  }

  return <String, Object?>{
    'engine': 'fastlottie',
    'dart_version': Platform.version,
    'config': {
      'mode': mode,
      'prefer_native': preferNative,
      'is_simd_supported': isSimdSupported,
      'retain_coverage': retainCoverage,
      'temporal_tiles': temporalTiles,
      'threads': 1,
      'warmup': _warmup,
      'rounds': _rounds,
      'load_rounds': _loadRounds,
      'pin_cpu': _pinCpu,
      'affinity_rc': aff['rc'],
      'actual_cpu': aff['cpu'],
    },
    'fixtures': fixtureReports,
    'peak_rss_bytes': ProcessInfo.maxRss,
  };
}

Future<Map<String, Object?>> _runModeInIsolate(
  String manifestPath,
  String mode,
  bool retainCoverage,
  bool temporalTiles,
  String dumpDir,
) {
  return Isolate.run(() {
    final fixtures = _parseManifest(manifestPath);
    return _runMode(
      fixtures: fixtures,
      mode: mode,
      retainCoverage: retainCoverage,
      temporalTiles: temporalTiles,
      dumpDir: dumpDir,
    );
  });
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _BenchApp());
}

class _BenchApp extends StatefulWidget {
  const _BenchApp();

  @override
  State<_BenchApp> createState() => _BenchAppState();
}

class _BenchAppState extends State<_BenchApp> {
  String _status = 'Starting FastLottie Android benchmark...';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final manifestPath = '$_appFilesDir/corpus/manifest.tsv';
      if (!File(manifestPath).existsSync()) {
        setState(() => _status = 'Waiting for corpus at $manifestPath');
        return;
      }
      final doneFile = File('$_appFilesDir/DONE');
      if (doneFile.existsSync()) doneFile.deleteSync();
      final errFile = File('$_appFilesDir/ERROR');
      if (errFile.existsSync()) errFile.deleteSync();

      final fixtures = _parseManifest(manifestPath);
      final runs = <String, Object?>{};

      final plan =
          <
            ({String key, String mode, bool retain, bool temporal, String dump})
          >[
            (
              key: 'fastlottie_ffi_1t',
              mode: 'ffi',
              retain: false,
              temporal: true,
              dump: '$_appFilesDir/dumps/fastlottie',
            ),
            (
              key: 'fastlottie_ffi_1t_notemporal',
              mode: 'ffi',
              retain: false,
              temporal: false,
              dump: '',
            ),
            (
              key: 'fastlottie_ffi_retained',
              mode: 'ffi',
              retain: true,
              temporal: true,
              dump: '',
            ),
            (
              key: 'fastlottie_dart_1t',
              mode: 'dart',
              retain: false,
              temporal: true,
              dump: '',
            ),
          ];

      for (final step in plan) {
        setState(
          () =>
              _status = 'Running ${step.key} (${fixtures.length} fixtures)...',
        );
        print('FASTLOTTIE_ANDROID_BENCH_START: ${step.key}');
        final res = await _runModeInIsolate(
          manifestPath,
          step.mode,
          step.retain,
          step.temporal,
          step.dump,
        );
        runs[step.key] = res;
        print('FASTLOTTIE_ANDROID_BENCH_FINISHED: ${step.key}');
        // Brief thermal cooldown between modes
        await Future<void>.delayed(const Duration(seconds: 3));
      }

      final outFile = File('$_appFilesDir/fastlottie_android_results.json');
      outFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(runs),
      );
      doneFile.writeAsStringSync('OK\n');
      setState(() => _status = 'DONE! Saved ${outFile.path}');
      print('FASTLOTTIE_ANDROID_BENCH_DONE');
    } catch (e, st) {
      final msg = '$e\n$st';
      File('$_appFilesDir/ERROR').writeAsStringSync(msg);
      setState(() => _status = 'ERROR: $e');
      print('FASTLOTTIE_ANDROID_BENCH_ERROR: $msg');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _status,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
