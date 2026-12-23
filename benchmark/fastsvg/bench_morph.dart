// From the repository root:
// dart compile exe benchmark/fastsvg/bench_morph.dart -o /tmp/morph
// /tmp/morph 240 > /tmp/morph.json
import 'dart:convert';
import 'dart:io';

import 'package:fastsvg_core/fastsvg_core.dart';
// Share the Flutter demo corpus without adding Flutter to the benchmark.
// ignore: depend_on_referenced_packages
import 'package:fastsvg_example/data/symbols.dart';
import 'package:fastvector/fastvector.dart';

Map<String, Object> measure(int runs, void Function(int) action) {
  for (var i = 0; i < 12; i++) {
    action(i);
  }
  final watch = Stopwatch();
  final times = <double>[];
  for (var i = 0; i < runs; i++) {
    watch
      ..reset()
      ..start();
    action(i);
    watch.stop();
    times.add(watch.elapsedTicks * 1e6 / watch.frequency);
  }
  times.sort();
  double percentile(double p) => times[((runs - 1) * p).round()];
  return {
    'runs': runs,
    'p50_us': percentile(.50),
    'p95_us': percentile(.95),
    'p99_us': percentile(.99),
    'max_us': times.last,
  };
}

void main(List<String> args) {
  final runs = args.isEmpty ? 240 : int.parse(args.single);
  if (runs < 1) throw ArgumentError('Expected positive frame count');
  final scenes = [
    for (final icon in semanticIcons) FastSvgDocument.parse(icon.svg),
  ];
  final n = scenes.length;
  final results = <String, Object>{'icons': n, 'dart': Platform.version};
  void check(FastSvgMorphPlan plan) {
    if (plan.layerCount == 0) throw StateError('Empty morph');
  }

  results['parse_and_plan'] = measure(runs, (i) {
    check(
      FastSvgMorphPlan.fromStrings(
        semanticIcons[i % n].svg,
        semanticIcons[(i + 1) % n].svg,
      ),
    );
  });
  FastSvgMorphPlan build(int i) =>
      FastSvgMorphPlan(from: scenes[i % n], to: scenes[(i + 1) % n]);
  final plans = List.generate(n, build);
  results['plan_reused_scenes'] = measure(runs, (i) => check(build(i)));
  results['interrupt_and_retarget'] = measure(runs, (i) {
    final snapshot = plans[i % n].snapshot(.37);
    check(FastSvgMorphPlan.fromSnapshot(snapshot, scenes[(i + 2) % n]));
  });
  // Each interruption inherits the previous transition's fading layers.
  var active = plans.first;
  var peakLayers = 0;
  var next = 2;
  final chain = measure(runs, (_) {
    active = FastSvgMorphPlan.fromSnapshot(
      active.snapshot(.2),
      scenes[next++ % n],
    );
    check(active);
    if (active.layerCount > peakLayers) peakLayers = active.layerCount;
  });
  results['continuous_retarget'] = {...chain, 'peak_layers': peakLayers};
  for (final count in [1, n, 4 * n]) {
    final scratch = List.generate(count, (i) => plans[i % n].createScratch());
    const size = 48;
    final columns = count == 1 ? 1 : 8;
    final surface = PixelBufferSurface(
      columns * size,
      ((count + columns - 1) ~/ columns) * size,
    );
    final backend = SoftwareVectorBackend();
    final canvas = backend.openCanvas(surface);
    final recorder = VectorCommandRecorder.portable();
    final pixels = surface.buffer.typedList;
    final boxes = List.generate(
      count,
      (i) => Rect2D.fromLTWH(
        (i % columns) * size.toDouble(),
        (i ~/ columns) * size.toDouble(),
        size.toDouble(),
        size.toDouble(),
      ),
    );
    void draw(VectorCanvas target, int frame) {
      for (var i = 0; i < count; i++) {
        final phase = (frame + 7 * i) % 120;
        final t = (phase < 60 ? phase + .5 : 119.5 - phase) / 60;
        plans[i % n].draw(target, t, viewport: boxes[i], scratch: scratch[i]);
      }
    }

    try {
      results['record_$count'] = measure(runs, (frame) {
        recorder.clear();
        draw(recorder, frame);
      });
      void raster(int frame) {
        pixels.fillRange(0, pixels.length, 0);
        draw(canvas, frame);
      }

      final stats = measure(runs, raster);
      // Include several phases in the checksum, outside the timed region.
      var hash = 0;
      for (final frame in [0, 29, 59, 83]) {
        raster(frame);
        if (!pixels.any((p) => p != 0)) throw StateError('Blank grid');
        for (final pixel in pixels) {
          hash = (hash * 31 + pixel) & 0xffffffff;
        }
      }
      results['software_$count'] = {...stats, 'checksum': hash};
    } finally {
      recorder.dispose();
      canvas.dispose();
      backend.dispose();
      surface.dispose();
    }
  }
  print(const JsonEncoder.withIndent('  ').convert(results));
}
