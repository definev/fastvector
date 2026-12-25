import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Uint32List> _renderFlutter(
  int width,
  int height,
  void Function(VectorCanvas canvas) draw,
) async {
  final recorder = ui.PictureRecorder();
  final uiCanvas = ui.Canvas(recorder);
  final canvas = FlutterVectorCanvas(uiCanvas);
  draw(canvas);
  canvas.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final surface = await FlutterPixelBridge.fromImage(image);
    try {
      return Uint32List.fromList(surface.buffer.typedList);
    } finally {
      surface.dispose();
    }
  } finally {
    image.dispose();
  }
}

Uint32List _renderCpu(
  int width,
  int height,
  void Function(VectorCanvas canvas) draw,
) {
  final backend = SoftwareVectorBackend(preferNative: false);
  final surface = PixelBufferSurface(width, height);
  final canvas = backend.openCanvas(surface);
  try {
    draw(canvas);
    return Uint32List.fromList(surface.buffer.typedList);
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}

int _maxChannelDiff(Uint32List a, Uint32List b) {
  var maxDiff = 0;
  for (var i = 0; i < a.length; i++) {
    final pa = a[i], pb = b[i];
    for (var shift = 0; shift <= 24; shift += 8) {
      final d = (((pa >>> shift) & 255) - ((pb >>> shift) & 255)).abs();
      if (d > maxDiff) maxDiff = d;
    }
  }
  return maxDiff;
}

double _meanChannelDiff(Uint32List a, Uint32List b) {
  var total = 0;
  for (var i = 0; i < a.length; i++) {
    final pa = a[i], pb = b[i];
    for (var shift = 0; shift <= 24; shift += 8) {
      total += (((pa >>> shift) & 255) - ((pb >>> shift) & 255)).abs();
    }
  }
  return total / (a.length * 4);
}

void main() {
  test(
    'CPU and Flutter match on gradientTransform (linear & radial)',
    () async {
      const w = 64, h = 48;
      const bboxTransform = Affine2D(48, 6, -4, 32, 8, 8);

      void drawLinear(VectorCanvas c) {
        c.drawRect(
          const Rect2D.fromLTWH(4, 4, 56, 40),
          VectorPaint()
            ..shader = VectorGradient.linear(
              Offset2D.zero,
              const Offset2D(1, 0),
              const [
                Color32(0xFF1FE0F4),
                Color32(0xFF1294EC),
                Color32(0xFF0364F7),
              ],
              const [0.0, 0.5, 1.0],
              transform: bboxTransform,
            ),
        );
      }

      void drawRadial(VectorCanvas c) {
        c.drawRect(
          const Rect2D.fromLTWH(4, 4, 56, 40),
          VectorPaint()
            ..shader = VectorGradient.radial(
              const Offset2D(0.5, 0.5),
              0.5,
              const [
                Color32(0xFFFCD514),
                Color32(0xFFF0AE04),
                Color32(0xFFDE9302),
              ],
              const [0.0, 0.6, 1.0],
              transform: bboxTransform,
            ),
        );
      }

      final cpuLin = _renderCpu(w, h, drawLinear);
      final fltLin = await _renderFlutter(w, h, drawLinear);
      expect(_maxChannelDiff(cpuLin, fltLin), lessThanOrEqualTo(3));

      final cpuRad = _renderCpu(w, h, drawRadial);
      final fltRad = await _renderFlutter(w, h, drawRadial);
      expect(_maxChannelDiff(cpuRad, fltRad), lessThanOrEqualTo(3));
    },
  );

  test(
    'CPU and Flutter match on SVG BT.709 luminance mask and srcOut',
    () async {
      const w = 32, h = 32;
      const rect = Rect2D.fromLTWH(0, 0, 32, 32);

      for (final maskColor in const [
        Color32(0xFFFF0000),
        Color32(0xFF00FF00),
        Color32(0xFF0000FF),
      ]) {
        void draw(VectorCanvas c) {
          c.compositeMatte(
            rect,
            mode: MatteMode2D.svgLuminance,
            content: (canvas) => canvas.drawRect(
              rect,
              VectorPaint()..color = const Color32(0xFF000000),
            ),
            matte: (canvas) =>
                canvas.drawRect(rect, VectorPaint()..color = maskColor),
          );
        }

        final cpu = _renderCpu(w, h, draw);
        final flt = await _renderFlutter(w, h, draw);
        expect(_maxChannelDiff(cpu, flt), lessThanOrEqualTo(1));
      }

      void drawSrcOut(VectorCanvas c) {
        c.drawRect(
          const Rect2D.fromLTWH(4, 4, 16, 16),
          VectorPaint()..color = const Color32(0xFF0000FF),
        );
        c.drawRect(
          const Rect2D.fromLTWH(12, 12, 16, 16),
          VectorPaint()
            ..color = const Color32(0xFFFF0000)
            ..blendMode = BlendMode2D.srcOut,
        );
      }

      final cpuOut = _renderCpu(w, h, drawSrcOut);
      final fltOut = await _renderFlutter(w, h, drawSrcOut);
      expect(_maxChannelDiff(cpuOut, fltOut), lessThanOrEqualTo(1));
    },
  );

  test(
    'CPU and Flutter match on arcToSvg, quadraticTo, and elliptical RRect',
    () async {
      const w = 64, h = 64;
      void draw(VectorCanvas c) {
        final path = c.paths.create()
          ..moveTo(10, 32)
          ..arcToSvg(22, 14, 25, true, true, 54, 32)
          ..quadraticTo(32, 58, 10, 32)
          ..close();
        c.drawBezierPath(
          path,
          VectorPaint()..color = const Color32(0xFF1294EC),
        );
        c.drawRoundedRect(
          const Rect2D.fromLTWH(6, 6, 20, 12),
          8,
          VectorPaint()..color = const Color32(0xFFFCD514),
          radiusY: 3,
        );
      }

      final cpu = _renderCpu(w, h, draw);
      final flt = await _renderFlutter(w, h, draw);
      expect(_meanChannelDiff(cpu, flt), lessThan(0.5));
    },
  );

  test(
    'DartVectorPath and _FlutterPath match on getBounds, contains, and tangent',
    () {
      final recorder = ui.PictureRecorder();
      final fltCanvas = FlutterVectorCanvas(ui.Canvas(recorder));
      final dartPath = DartVectorPath();
      final fltPath = fltCanvas.paths.create();

      for (final p in <VectorPath>[dartPath, fltPath]) {
        p
          ..moveTo(10, 20)
          ..quadraticTo(40, 0, 70, 20)
          ..cubicTo(90, 40, 50, 80, 10, 60)
          ..close();
      }

      final db = dartPath.getBounds();
      final fb = fltPath.getBounds();
      // DartVectorPath.getBounds computes exact tight curve extrema (y_min = 10.0
      // on quadraticTo(40, 0, 70, 20)), while Flutter's ui.Path.getBounds returns
      // the control-point hull (y_min = 0.0). Tight bounds must sit within hull.
      expect(db.top, closeTo(10.0, 0.1));
      expect(db.left, greaterThanOrEqualTo(fb.left - 0.1));
      expect(db.top, greaterThanOrEqualTo(fb.top - 0.1));
      expect(db.right, lessThanOrEqualTo(fb.right + 0.1));
      expect(db.bottom, lessThanOrEqualTo(fb.bottom + 0.1));

      for (final pt in const [
        Offset2D(40, 35),
        Offset2D(2, 2),
        Offset2D(85, 75),
      ]) {
        expect(dartPath.contains(pt), fltPath.contains(pt));
      }

      final dt = dartPath.computeMetrics().single.getTangentForOffset(30)!;
      final ft = fltPath.computeMetrics().single.getTangentForOffset(30)!;
      expect(dt.position.dx, closeTo(ft.position.dx, 0.5));
      expect(dt.position.dy, closeTo(ft.position.dy, 0.5));
      expect(dt.vector.dx, closeTo(ft.vector.dx, 0.05));
      expect(dt.vector.dy, closeTo(ft.vector.dy, 0.05));

      fltCanvas.dispose();
      recorder.endRecording().dispose();
    },
  );
}
