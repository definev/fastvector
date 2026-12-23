import 'dart:ui' as ui;

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/scheduler.dart';

/// Lazily records vector frames for a repeated discrete morph at a fixed size.
/// Share an instance between icons using the same plan, size and style.
/// Use [FastSvgMorphPlan.draw] for arbitrary continuous progress or retargeting.
/// Dispose after the last consumer stops painting.
final class FastSvgMorphFrames {
  FastSvgMorphFrames(
    this.plan,
    this.size,
    List<double> progress, {
    this.context = const FastSvgDrawContext(),
  }) : progress = List.unmodifiable(progress),
       _scratch = plan.createScratch() {
    if (!size.isFinite || size.isEmpty) throw ArgumentError.value(size, 'size');
    if (progress.isEmpty || !progress.every((t) => t.isFinite)) {
      throw ArgumentError.value(progress, 'progress');
    }
  }

  final FastSvgMorphPlan plan;
  final ui.Size size;
  final List<double> progress;
  final FastSvgDrawContext context;
  final FastSvgMorphScratch _scratch;
  final _pictures = <int, ui.Picture>{};
  bool _disposed = false;

  int get recordedCount => _pictures.length;
  int get approximateBytes =>
      _pictures.values.fold(0, (sum, p) => sum + p.approximateBytesUsed);

  /// Records missing samples after paint, sharing one time and count budget
  /// across all supplied animations. Each picture is atomic, so the last
  /// recording can finish past [budget]. Disposed instances are skipped.
  ///
  /// Call once before playback or while the first frames are drawn. Awaiting
  /// completion is optional. Returns the number recorded by this invocation.
  static Future<int> prewarm(
    Iterable<FastSvgMorphFrames> animations, {
    Duration budget = const Duration(microseconds: 500),
    int maxPerFrame = 8,
  }) async {
    if (budget <= Duration.zero) throw ArgumentError.value(budget, 'budget');
    if (maxPerFrame <= 0) throw ArgumentError.value(maxPerFrame, 'maxPerFrame');
    final active = animations
        .where((f) => !f._disposed && f.recordedCount < f.progress.length)
        .toSet()
        .toList();
    final clock = Stopwatch();
    var total = 0;
    var sample = 0;
    var cursor = 0;
    while (active.isNotEmpty) {
      await SchedulerBinding.instance.endOfFrame;
      clock
        ..reset()
        ..start();
      var recorded = 0;
      var checked = 0;
      while (active.isNotEmpty &&
          recorded < maxPerFrame &&
          (checked == 0 || clock.elapsedMicroseconds < budget.inMicroseconds)) {
        checked++;
        final frames = active[cursor];
        if (!frames._disposed && !frames._pictures.containsKey(sample)) {
          frames._pictures[sample] = frames._record(sample);
          recorded++;
        }
        if (frames._disposed ||
            frames.recordedCount == frames.progress.length) {
          active.removeAt(cursor);
        } else {
          cursor++;
        }
        if (cursor == active.length) {
          cursor = 0;
          sample++;
        }
      }
      total += recorded;
    }
    return total;
  }

  ui.Picture _record(int index) {
    final t = progress[index];
    final recorder = ui.PictureRecorder();
    final canvas = FlutterVectorCanvas(ui.Canvas(recorder));
    try {
      plan.draw(
        canvas,
        t,
        viewport: Rect2D.fromLTWH(0, 0, size.width, size.height),
        context: context,
        scratch: _scratch,
      );
      return recorder.endRecording();
    } catch (_) {
      recorder.endRecording().dispose();
      rethrow;
    } finally {
      canvas.dispose();
    }
  }

  /// Draws exactly the supplied progress sample at [index] without rounding.
  void draw(ui.Canvas canvas, int index, ui.Offset origin) {
    if (_disposed) throw StateError('Morph frames disposed');
    final picture = _pictures[index] ??= _record(index);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.drawPicture(picture);
    canvas.restore();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final picture in _pictures.values) {
      picture.dispose();
    }
    _pictures.clear();
  }
}
