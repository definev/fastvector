// Standalone Android release entry point. Run with flutter run --release -t tool/morph.dart.
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

// Use the same pure-Dart corpus as bench_morph.dart.
// ignore: avoid_relative_lib_imports
import '../../../../packages/fastsvg/example/lib/data/symbols.dart';

const hints = bool.fromEnvironment('MORPH_HINTS');
const seconds = int.fromEnvironment('MORPH_SECONDS');
const prewarm = bool.fromEnvironment('MORPH_PREWARM');
const useFrames = prewarm || bool.fromEnvironment('MORPH_FRAMES');
const count = 96;
const warmup = 60;
const samples = 360;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final scenes = [
    for (final icon in semanticIcons) FastSvgDocument.parse(icon.svg),
  ];
  final plans = List.generate(
    scenes.length,
    (i) =>
        FastSvgMorphPlan(from: scenes[i], to: scenes[(i + 1) % scenes.length]),
  );
  final grid = _Grid(plans, ValueNotifier<int>(0));
  final frame = grid.frame;
  if (const bool.fromEnvironment('MORPH_VERIFY')) {
    runApp(const SizedBox.expand());
    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
      (_) => _verify(grid),
    );
    return;
  }
  var preparationUs = 0;
  if (prewarm) {
    // Simulate a host preparing an upcoming animation during idle frames.
    // Report this delay explicitly, separately from actual playback.
    runApp(const SizedBox.expand());
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
    final view = WidgetsBinding.instance.platformDispatcher.views.single;
    final watch = Stopwatch()..start();
    grid.prepare(view.physicalSize.width / view.devicePixelRatio / 8);
    grid.prewarmed = await FastSvgMorphFrames.prewarm(grid.cache);
    preparationUs = watch.elapsedMicroseconds;
  }
  final enabled = ValueNotifier<bool>(hints);
  final timings = <ui.FrameTiming>[];
  final binding = SchedulerBinding.instance;
  late final Ticker ticker;
  ticker = Ticker((_) => frame.value++);
  final firstFrame = binding.platformDispatcher.frameData.frameNumber;
  void collect(List<ui.FrameTiming> batch) {
    if (prewarm && frame.value == 0) return;
    timings.addAll(batch.where((f) => !prewarm || f.frameNumber > firstFrame));
    if (timings.length <= warmup) return;
    var end = warmup + samples;
    if (seconds > 0) {
      final deadline =
          timings[warmup].timestampInMicroseconds(ui.FramePhase.vsyncStart) +
          seconds * 1000000;
      if (timings.last.timestampInMicroseconds(ui.FramePhase.vsyncStart) <
          deadline) {
        return;
      }
      end = timings.indexWhere(
        (f) => f.timestampInMicroseconds(ui.FramePhase.vsyncStart) >= deadline,
        warmup,
      );
    } else if (timings.length < end) {
      return;
    }
    binding.removeTimingsCallback(collect);
    ticker.dispose();
    enabled.value = false;
    final frames = timings.sublist(warmup, end);
    Map<String, int> stats(Iterable<int> values) {
      final sorted = values.toList()..sort();
      return {
        for (final p in [50, 95, 99])
          'p$p': sorted[((sorted.length - 1) * p / 100).round()],
        'over16667': sorted.where((x) => x > 16667).length,
      };
    }

    final vsync = frames
        .map((f) => f.timestampInMicroseconds(ui.FramePhase.vsyncStart))
        .toList();
    if (seconds > 0) {
      final minutes = <int, List<int>>{};
      for (var i = 0; i < frames.length; i++) {
        final minute = (vsync[i] - vsync.first) ~/ 60000000;
        (minutes[minute] ??= []).add(frames[i].totalSpan.inMicroseconds);
      }
      for (final entry in minutes.entries) {
        final window = {
          'minute': entry.key + 1,
          'frames': entry.value.length,
          'span_us': stats(entry.value),
        };
        print('MORPH_WINDOW ${jsonEncode(window)}');
      }
    }
    final report = {
      'icons': count,
      'hintRequested': hints,
      'secondsRequested': seconds,
      'mode': prewarm
          ? 'prewarm'
          : useFrames
          ? 'pictures'
          : 'vector',
      'prewarmed': grid.prewarmed,
      'preparation_us': preparationUs,
      'bytes': grid.cache.fold<int>(0, (sum, c) => sum + c.approximateBytes),
      'recorded': grid.cache.fold<int>(0, (sum, c) => sum + c.recordedCount),
      'first60_us': stats(
        timings.take(warmup).map((f) => f.totalSpan.inMicroseconds),
      ),
      'frames': frames.length,
      'ui_us': stats(frames.map((f) => f.buildDuration.inMicroseconds)),
      'raster_us': stats(frames.map((f) => f.rasterDuration.inMicroseconds)),
      'span_us': stats(frames.map((f) => f.totalSpan.inMicroseconds)),
      'interval_us': stats([
        for (var i = 1; i < vsync.length; i++) vsync[i] - vsync[i - 1],
      ]),
      'fps': (vsync.length - 1) * 1e6 / (vsync.last - vsync.first),
    };
    print('MORPH_RESULT ${jsonEncode(report)}');
  }

  binding.addTimingsCallback(collect);
  final child = CustomPaint(painter: grid);
  runApp(
    hints
        ? ValueListenableBuilder<bool>(
            valueListenable: enabled,
            child: child,
            builder: (_, on, child) =>
                FastSvgMorphPerformanceHint(enabled: on, child: child!),
          )
        : child,
  );
  ticker.start();
}

class _Grid extends CustomPainter {
  _Grid(this.plans, this.frame)
    : scratch = useFrames && !const bool.fromEnvironment('MORPH_VERIFY')
          ? const []
          : List.generate(
              count,
              (i) => plans[i % plans.length].createScratch(),
            ),
      super(repaint: frame);
  int prewarmed = 0;
  final cache = <FastSvgMorphFrames>[];
  final List<FastSvgMorphPlan> plans;
  final List<FastSvgMorphScratch> scratch;
  final ValueNotifier<int> frame;

  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size, useFrames);
  }

  void prepare(double side) {
    if (side <= 0 || (cache.isNotEmpty && cache.first.size.width == side))
      return;
    for (final item in cache) {
      item.dispose();
    }
    cache.clear();
    final progress = List.generate(60, (i) => (i + .5) / 60);
    for (final plan in plans) {
      cache.add(FastSvgMorphFrames(plan, Size.square(side), progress));
    }
  }

  void drawGrid(Canvas canvas, Size size, bool cached) {
    if (size.isEmpty) return;
    final target = FlutterVectorCanvas(canvas);
    final side = size.width / 8;
    if (cached) prepare(side);
    canvas.drawColor(const Color(0xffffffff), BlendMode.src);
    for (var i = 0; i < count; i++) {
      final phase = (frame.value + 7 * i) % 120;
      if (cached) {
        cache[i % plans.length].draw(
          canvas,
          phase < 60 ? phase : 119 - phase,
          Offset((i % 8) * side, (i ~/ 8) * side),
        );
        continue;
      }
      final t = (phase < 60 ? phase + .5 : 119.5 - phase) / 60;
      plans[i % plans.length].draw(
        target,
        t,
        viewport: Rect2D.fromLTWH((i % 8) * side, (i ~/ 8) * side, side, side),
        scratch: scratch[i],
      );
    }
  }

  @override
  bool shouldRepaint(_Grid oldDelegate) => true;
}

// Offscreen parity check at 2.8125 physical pixels per logical pixel.
// Run separately so readbacks do not affect the measured frame timings.
Future<void> _verify(_Grid grid) async {
  Future<Uint8List> render(bool cached) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(135 / 48);
    grid.drawGrid(canvas, const Size(384, 576), cached);
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(1080, 1620);
      try {
        return (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  var checksum = 0;
  var sum = 0, peak = 0, changed = 0, bytes = 0;
  for (var i = 0; i < 120; i += 8) {
    grid.frame.value = i;
    final direct = await render(false);
    final cached = await render(true);
    bytes += direct.length;
    for (var j = 0; j < direct.length; j++) {
      checksum = (checksum * 31 + direct[j]) & 0xffffffff;
      final diff = (direct[j] - cached[j]).abs();
      sum += diff;
      if (diff > peak) peak = diff;
      if (diff > 0) changed++;
    }
  }
  for (final item in grid.cache) {
    item.dispose();
  }
  print(
    'MORPH_VERIFY checksum=$checksum bytes=$bytes changed=$changed peak=$peak mae=${sum / bytes}',
  );
}
