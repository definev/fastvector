import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const FastVectorExampleApp());

class FastVectorExampleApp extends StatelessWidget {
  const FastVectorExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: CustomPaint(size: Size(160, 160), painter: _BadgePainter()),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter();

  @override
  void paint(Canvas flutterCanvas, Size size) {
    final canvas = FlutterVectorCanvas(flutterCanvas);
    try {
      final fill = VectorPaint()
        ..shader = VectorGradient.linear(
          const Offset2D(0, 0),
          Offset2D(size.width, size.height),
          const [Color32(0xFF1FE0F4), Color32(0xFF0364F7)],
          const [0.0, 1.0],
        );
      canvas.drawRoundedRect(
        Rect2D.fromLTWH(0, 0, size.width, size.height),
        28,
        fill,
      );
    } finally {
      canvas.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _BadgePainter oldDelegate) => false;
}
