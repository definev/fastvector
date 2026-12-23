// Copy to packages/fastsvg_core/test and run with flutter test.
// Each solver case runs in a disposable isolate so a hang fails just that test.
import 'dart:isolate';
import 'dart:typed_data';

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:test/test.dart';

String svg(String inside) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">$inside</svg>';
String rect(String fill) =>
    svg('<rect x="4" y="4" width="56" height="56" fill="$fill"/>');
String stroke(String d) =>
    svg('<path id="x" d="$d" fill="none" stroke="red" stroke-width="3"/>');

Uint8List pixels(FastSvgMorphPlan plan, double t) {
  final surface = PixelBufferSurface(64, 64);
  final backend = SoftwareVectorBackend();
  final canvas = backend.openCanvas(surface);
  try {
    plan.draw(
      canvas,
      t,
      viewport: Rect2D.fromLTWH(0, 0, 64, 64),
      context: const FastSvgDrawContext(
        currentColor: Color32(0xffff0000),
        tokens: {'--brand': Color32(0xff00ff00)},
      ),
    );
    return surface.copyBgraBytes();
  } finally {
    canvas.dispose();
    backend.dispose();
    surface.dispose();
  }
}

int changed(Uint8List a, Uint8List b) {
  var count = 0;
  for (var k = 0; k < a.length; k += 4) {
    if (a[k] != b[k] ||
        a[k + 1] != b[k + 1] ||
        a[k + 2] != b[k + 2] ||
        a[k + 3] != b[k + 3]) {
      count++;
    }
  }
  return count;
}

void _solve((SendPort, bool) request) {
  final (port, invalidShape) = request;
  try {
    solveMinCostAssignment(
      invalidShape ? 2 : 1,
      1,
      (_, _) => invalidShape ? 0.0 : double.nan,
    );
    port.send('returned');
  } on ArgumentError {
    port.send('rejected');
  } on StateError {
    port.send('rejected');
  } on AssertionError {
    port.send('debug-only assertion');
  }
}

void main() {
  test('large assignments keep all layers', () {
    final a = stroke('M1 1H10 ' * 257);
    expect(FastSvgMorphPlan.fromStrings(a, a).layerCount, 257);
  });
  for (final (name, a, b, c) in [
    (
      'mixed currentColor and solid',
      rect('currentColor'),
      rect('#0000ff'),
      rect('#ffffff'),
    ),
    (
      'CSS token override',
      rect('var(--brand, #ff0000)'),
      rect('var(--brand, #ff0000)'),
      rect('#ffffff'),
    ),
    (
      'open stroke heading to a ring',
      stroke('M4 32H60'),
      stroke('M10 10H54V54H10Z'),
      stroke('M10 10H54V54H10Z'),
    ),
  ]) {
    test('retarget preserves the visible pixels of $name', () {
      final plan = FastSvgMorphPlan.fromStrings(a, b);
      final next = FastSvgMorphPlan.fromSnapshot(
        plan.snapshot(
          .5,
          context: const FastSvgDrawContext(
            currentColor: Color32(0xffff0000),
            tokens: {"--brand": Color32(0xff00ff00)},
          ),
        ),
        FastSvgDocument.parse(c),
      );
      expect(
        changed(pixels(plan, .5), pixels(next, 0)),
        0,
        reason: 'number of differing pixels',
      );
    });
  }
  test('a line following Z starts at the previous subpath origin', () {
    final a = stroke('M8 8H32V24Z L8 60');
    final b = stroke('M8 8H32V24Z M8 8L8 60');
    final implicit = FastSvgMorphPlan.fromStrings(a, a);
    final explicit = FastSvgMorphPlan.fromStrings(b, b);
    expect(changed(pixels(implicit, 0), pixels(explicit, 0)), 0);
    expect(
      changed(pixels(implicit, .5), pixels(explicit, .5)),
      0,
      reason: 'number of differing pixels',
    );
  });
  for (final invalidShape in [false, true]) {
    test(
      'solver rejects ${invalidShape ? "2 rows and 1 column" : "an all-NaN row"} at runtime',
      () async {
        final port = ReceivePort();
        final worker = await Isolate.spawn(_solve, (
          port.sendPort,
          invalidShape,
        ));
        try {
          expect(
            await port.first.timeout(
              const Duration(seconds: 2),
              onTimeout: () => 'timeout',
            ),
            'rejected',
          );
        } finally {
          worker.kill(priority: Isolate.immediate);
          port.close();
        }
      },
    );
  }
}
