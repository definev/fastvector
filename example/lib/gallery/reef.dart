import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The frame stays still while the selected dotLottie composition plays.
class Reef extends CustomPainter {
  const Reef([this.theme = 'Coral']);
  final String? theme;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final colors = switch (theme) {
      'Lagoon' => const [
        Color(0xff47c9ff),
        Color(0xff1269bd),
        Color(0xff173080),
      ],
      'Aurora' => const [
        Color(0xff806df4),
        Color(0xff4c40ad),
        Color(0xff211859),
      ],
      _ => const [Color(0xff47dedc), Color(0xff078ec4), Color(0xff073876)],
    };
    final paint = Paint();
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(bounds),
    );
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x44ffffff), Color(0x00ffffff)],
    ).createShader(bounds);
    for (final (x, width) in [(.24, .04), (.31, .14), (.49, .04), (.85, .18)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x * w, 0)
          ..relativeLineTo(width * w, 0)
          ..lineTo((x + width * 1.6 - .28) * w, h * .91)
          ..lineTo((x - .39) * w, h * .91)
          ..close(),
        paint,
      );
    }
    paint.shader = null;
    final s = size.shortestSide;
    final random = math.Random(23);
    for (var i = 0; i < 45; i++) {
      canvas.drawCircle(
        Offset(w * random.nextDouble(), h * random.nextDouble()),
        s * (.0015 + .004 * random.nextDouble()),
        paint..color = const Color(0x5cffffff),
      );
    }
    for (final (x, y, r) in [
      (.21, .36, .025),
      (.24, .30, .012),
      (.17, .18, .015),
      (.81, .53, .022),
      (.85, .45, .012),
      (.79, .20, .032),
      (.72, .15, .012),
    ]) {
      final center = Offset(x * w, y * h);
      canvas.drawCircle(center, s * r, paint..color = const Color(0x2bffffff));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: s * r * .81),
        3.6,
        1.4,
        false,
        paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = s * r * .22
          ..color = const Color(0xaaffffff),
      );
      paint.style = PaintingStyle.fill;
    }
    for (final right in [false, true]) {
      canvas.save();
      canvas.translate(right ? w : 0, h);
      canvas.scale((right ? -1 : 1) * s, s);
      final height = right ? .41 : .30;
      for (final (x, k) in [(.025, 1.05), (.077, .74), (.13, .5), (.20, .3)]) {
        final top = height * k;
        canvas.drawPath(
          Path()
            ..moveTo(x - .04, 0)
            ..cubicTo(x + .03, -top * .46, x - .11, -top * .68, x + .012, -top)
            ..cubicTo(x - .023, -top * .64, x + .09, -top * .38, x + .032, 0),
          paint..color = const Color(0x80233374),
        );
      }
      for (final (x, y, r) in [
        (.28, .03, .093),
        (.15, .04, .14),
        (.01, .00, .16),
      ]) {
        canvas.drawCircle(
          Offset(x, y),
          r,
          paint..color = const Color(0x990f245b),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Reef oldDelegate) => theme != oldDelegate.theme;
}
