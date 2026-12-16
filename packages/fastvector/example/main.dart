import 'package:fastvector/fastvector.dart';

void main() {
  final backend = SoftwareVectorBackend();
  final surface = PixelBufferSurface(128, 128);
  final canvas = backend.openCanvas(surface);

  try {
    final fill = VectorPaint()
      ..shader = VectorGradient.linear(
        const Offset2D(16, 16),
        const Offset2D(112, 112),
        const [Color32(0xFF1FE0F4), Color32(0xFF0364F7)],
        const [0.0, 1.0],
      );
    canvas.drawRoundedRect(const Rect2D.fromLTWH(16, 16, 96, 96), 20, fill);

    final bgra = surface.copyBgraBytes();
    // Premultiplied BGRA8888 output (128 * 128 * 4 bytes).
    // ignore: avoid_print
    print('Rendered ${bgra.length} bytes (SIMD: $isSimdSupported)');
  } finally {
    canvas.dispose();
    surface.dispose();
    backend.dispose();
  }
}
