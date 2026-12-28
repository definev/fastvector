import 'dart:ui';

import 'package:fastsvg/fastsvg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final plan = FastSvgMorphPlan.fromStrings(
    '<svg viewBox="0 0 24 24"><circle cx="8" cy="8" r="4"/></svg>',
    '<svg viewBox="0 0 24 24"><rect x="2" y="4" width="18" height="12"/></svg>',
  );
  test('records only requested samples and restores the canvas', () {
    final samples = [0.25, 0.75];
    final frames = FastSvgMorphFrames(plan, const Size.square(24), samples);
    samples.clear();
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    final transform = canvas.getTransform();
    expect(frames.recordedCount, 0);
    frames.draw(canvas, 1, const Offset(42, 23));
    frames.draw(canvas, 1, Offset.zero);
    expect(frames.recordedCount, 1);
    expect(canvas.getTransform(), orderedEquals(transform));
    expect(() => frames.draw(canvas, 2, Offset.zero), throwsRangeError);
    frames.draw(canvas, 0, Offset.zero);
    expect(frames.recordedCount, 2);
    expect(frames.nearestIndex(0.2), 0);
    expect(frames.nearestIndex(0.8), 1);
    frames.drawAt(canvas, 0.7);
    expect(frames.recordedCount, 2);
    frames.dispose();
    frames.dispose();
    expect(frames.recordedCount, 0);
    expect(() => frames.draw(canvas, 1, Offset.zero), throwsStateError);
    recorder.endRecording().dispose();
  });

  testWidgets('prewarm shares a budget and skips disposed and drawn samples', (
    tester,
  ) async {
    final a = FastSvgMorphFrames(plan, const Size.square(24), [.1, .2, .3]);
    final b = FastSvgMorphFrames(plan, const Size.square(24), [.4, .6]);
    final pending = FastSvgMorphFrames.prewarm([a, b, a], maxPerFrame: 1);
    expect(a.recordedCount, 0);
    await tester.pump();
    expect(a.recordedCount, 1);
    expect(b.recordedCount, 0);
    await tester.pump();
    expect(b.recordedCount, 1);
    b.dispose();
    final recorder = PictureRecorder();
    a.draw(Canvas(recorder), 1, Offset.zero);
    recorder.endRecording().dispose();
    await tester.pumpAndSettle();
    expect(await pending, 3);
    expect(a.recordedCount, 3);
    expect(await FastSvgMorphFrames.prewarm([a, b]), 0);
    a.dispose();
  });

  test('rejects invalid cache inputs', () {
    expect(
      () => FastSvgMorphFrames(plan, Size.zero, [.5]),
      throwsArgumentError,
    );
    expect(
      () => FastSvgMorphFrames(plan, const Size.square(24), [double.nan]),
      throwsArgumentError,
    );
  });
}
