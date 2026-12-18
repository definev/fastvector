import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'ui.dart';

const chickenPath = 'assets/illustrations/funky_chicken.json';
const bubblegum = Color(0xffffaed3);

/// Print behind the dancer. The rays are static so the animation keeps the beat.
class Groove extends CustomPainter {
  const Groove({this.poster = false});
  final bool poster;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final center = Offset(w * (poster ? .70 : .5), h * .54);
    final paint = Paint()..color = bubblegum;
    canvas.drawRect(Offset.zero & size, paint);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final r = size.longestSide * 1.6;
    final ray = Path()
      ..quadraticBezierTo(.33 * r, -.11 * r, r, .22 * r)
      ..lineTo(r, .47 * r)
      ..quadraticBezierTo(.33 * r, -.04 * r, 0, 0);
    paint.color = const Color(0xffffc2df);
    for (var i = 0; i < 15; i++) {
      canvas.drawPath(ray, paint);
      canvas.rotate(2 * math.pi / 15);
    }
    canvas.restore();
    final sparkle = Path()
      ..moveTo(0, -1.3)
      ..quadraticBezierTo(.08, -.12, 1, 0)
      ..quadraticBezierTo(.08, .12, 0, 1.3)
      ..quadraticBezierTo(-.08, .12, -1, 0)
      ..quadraticBezierTo(-.08, -.12, 0, -1.3);
    for (final (x, y, scale) in [
      (-.83, -.30, .048),
      (.84, -.28, .036),
      (.96, -.36, .016),
      (.84, .30, .061),
      (-.71, .29, .032),
    ]) {
      canvas.save();
      canvas.translate(
        center.dx + x * math.min(h * .52, w * (poster ? .264 : .43)),
        center.dy + y * h,
      );
      canvas.scale(scale * size.shortestSide);
      canvas.drawPath(sparkle, paint..color = ink);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(Groove oldDelegate) => oldDelegate.poster != poster;
}
