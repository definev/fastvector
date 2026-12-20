// Pure software renderer benchmark harness for fastlottie.
// Compiled via `dart build cli` (Dart SDK AOT + native C/NEON -O3 kernels)
// and also tested with `medz/dartc`.
// Outputs unified JSON metrics to stdout.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastlottie_core/fastlottie_core.dart';
import 'package:fastvector/kernels.dart';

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

void main(List<String> args) {
  var manifestPath = '';
  var sizes = <int>[128, 256, 512];
  var warmup = 3;
  var rounds = 15;
  var loadRounds = 15;
  var compileBytes = false;
  var individualFrames = false;
  var verifySize = 256;
  var mode = 'ffi';
  var retainCoverage = false;
  var temporalTiles = true;
  var consecutive = false;
  var dumpDir = '';

  for (final arg in args) {
    if (arg.startsWith('--manifest=')) {
      manifestPath = arg.substring('--manifest='.length);
    } else if (arg.startsWith('--sizes=')) {
      sizes = _parseCsvInts(arg.substring('--sizes='.length));
    } else if (arg.startsWith('--warmup=')) {
      warmup = int.parse(arg.substring('--warmup='.length));
    } else if (arg.startsWith('--rounds=')) {
      rounds = int.parse(arg.substring('--rounds='.length));
    } else if (arg.startsWith('--load-rounds=')) {
      loadRounds = int.parse(arg.substring('--load-rounds='.length));
    } else if (arg == '--individual-frames') {
      individualFrames = true;
    } else if (arg == '--compile-bytes') {
      compileBytes = true;
    } else if (arg.startsWith('--verify-size=')) {
      verifySize = int.parse(arg.substring('--verify-size='.length));
    } else if (arg.startsWith('--mode=')) {
      mode = arg.substring('--mode='.length);
    } else if (arg.startsWith('--retain-coverage=')) {
      retainCoverage =
          int.parse(arg.substring('--retain-coverage='.length)) != 0;
    } else if (arg.startsWith('--temporal-tiles=')) {
      temporalTiles = int.parse(arg.substring('--temporal-tiles='.length)) != 0;
    } else if (arg.startsWith('--consecutive=')) {
      consecutive = int.parse(arg.substring('--consecutive='.length)) != 0;
    } else if (arg.startsWith('--dump-dir=')) {
      dumpDir = arg.substring('--dump-dir='.length);
    }
  }

  if (manifestPath.isEmpty) {
    stderr.writeln('Missing --manifest=<path>');
    exit(2);
  }

  final fixtures = _parseManifest(manifestPath);
  if (fixtures.isEmpty) {
    stderr.writeln('Empty manifest: $manifestPath');
    exit(3);
  }

  final preferNative = mode == 'ffi';
  final fixtureReports = <String, Object?>{};

  for (final fx in fixtures) {
    // Read once outside the timer. --compile-bytes measures the production
    // UTF-8 entry point, which combines parsing and compilation.
    final file = File(fx.jsonPath);
    final bytes = compileBytes ? file.readAsBytesSync() : null;
    final jsonStr = compileBytes ? null : file.readAsStringSync();
    final loadUs = <double>[];
    final compileOnlyUs = <double>[];
    RasterScene? scene;
    for (var r = 0; r < loadRounds; r++) {
      final swTotal = Stopwatch()..start();
      final RasterScene s;
      if (bytes != null) {
        s = RasterScene.compileBytes(bytes, const FastLottieOptions());
        swTotal.stop();
      } else {
        final doc = jsonDecode(jsonStr!) as Map<String, dynamic>;
        final swCompile = Stopwatch()..start();
        s = RasterScene.compile(doc, const FastLottieOptions());
        swCompile.stop();
        swTotal.stop();
        compileOnlyUs.add(swCompile.elapsedMicroseconds.toDouble());
      }
      loadUs.add(swTotal.elapsedMicroseconds.toDouble());
      if (r + 1 == loadRounds) {
        scene = s;
      } else {
        s.dispose();
      }
    }
    loadUs.sort();
    compileOnlyUs.sort();
    final loadMedian = loadUs[loadUs.length ~/ 2];
    final loadMean = loadUs.reduce((a, b) => a + b) / loadUs.length;

    final activeScene = scene!;
    final totalFrames = math.max(
      1,
      (activeScene.end - activeScene.start).round(),
    );
    final maxOffset = math.max(0, totalFrames - 1);

    // Optional verification dump (outside timed loop)
    if (dumpDir.isNotEmpty) {
      final vpix = NativePixelBuffer(verifySize * verifySize);
      final vws = RasterWorkspace(
        initialHeight: verifySize,
        preferNative: preferNative,
        retainCoverage: false,
        nativeStroke: preferNative,
        temporalTiles: temporalTiles,
        temporalReuseDst: temporalTiles,
      );
      final vf = activeScene.start + fx.verifyFrame.clamp(0, maxOffset);
      renderSceneSoftware(activeScene, vf, vpix, verifySize, verifySize, vws);
      final outBytes = Uint8List.view(
        vpix.typedList.buffer,
        vpix.typedList.offsetInBytes,
        verifySize * verifySize * 4,
      );
      File('$dumpDir/${fx.name}.argb').writeAsBytesSync(outBytes);
      vws.dispose();
      vpix.dispose();
    }

    final sizeReports = <String, Object?>{};
    for (final size in sizes) {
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

      final List<double> frameValues;
      if (consecutive) {
        final consecCount = math.min(totalFrames, fx.frames.length);
        final consecStart = totalFrames > consecCount ? (totalFrames ~/ 4) : 0;
        frameValues = List<double>.generate(
          consecCount,
          (i) => activeScene.start + (consecStart + i).clamp(0, maxOffset),
        );
      } else {
        frameValues = List<double>.generate(
          fx.frames.length,
          (i) => activeScene.start + fx.frames[i].clamp(0, maxOffset),
        );
      }

      // Warmup
      for (var w = 0; w < warmup; w++) {
        for (final f in frameValues) {
          renderSceneSoftware(activeScene, f, pixels, size, size, ws);
        }
      }

      // Verification pass (outside timed loop)
      var checksum = 0x811c9dc5;
      var totalNonZero = 0;
      for (final f in frameValues) {
        renderSceneSoftware(activeScene, f, pixels, size, size, ws);
        checksum ^= _fnv1a32(pixels.typedList, pixelCount);
        totalNonZero += _countNonZero(pixels.typedList, pixelCount);
      }

      // Timed rounds
      final perRoundUs = <double>[];
      final swFreq = Stopwatch().frequency;
      final frameTicks = individualFrames
          ? Int64List(rounds * frameValues.length)
          : null;
      var sample = 0;
      final clock = Stopwatch()..start();
      for (var r = 0; r < rounds; r++) {
        final sw = Stopwatch()..start();
        for (final f in frameValues) {
          if (frameTicks == null) {
            renderSceneSoftware(activeScene, f, pixels, size, size, ws);
          } else {
            final start = clock.elapsedTicks;
            renderSceneSoftware(activeScene, f, pixels, size, size, ws);
            frameTicks[sample++] = clock.elapsedTicks - start;
          }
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

      frameTicks?.sort();
      sizeReports['${size}x$size'] = {
        if (frameTicks != null) ...{
          'frame_p50_us':
              frameTicks[(frameTicks.length - 1) ~/ 2] * 1e6 / swFreq,
          'frame_p95_us':
              frameTicks[((frameTicks.length - 1) * .95).round()] *
              1e6 /
              swFreq,
          'frame_p99_us':
              frameTicks[((frameTicks.length - 1) * .99).round()] *
              1e6 /
              swFreq,
        },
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
      if (compileOnlyUs.isNotEmpty)
        'compile_only_median_us': compileOnlyUs[compileOnlyUs.length ~/ 2],
      'sizes': sizeReports,
    };
  }

  final report = <String, Object?>{
    'engine': 'fastlottie',
    'dart_version': Platform.version,
    'config': {
      'mode': mode,
      'prefer_native': preferNative,
      'is_simd_supported': isSimdSupported,
      'retain_coverage': retainCoverage,
      'threads': 1,
      'warmup': warmup,
      'rounds': rounds,
      if (individualFrames) 'individual_frames': true,
      'load_rounds': loadRounds,
      if (compileBytes) 'compile_bytes': true,
    },
    'fixtures': fixtureReports,
    'peak_rss_bytes': ProcessInfo.maxRss,
  };

  print(const JsonEncoder.withIndent('  ').convert(report));
}
