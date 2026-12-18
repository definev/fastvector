import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';

void main() {
  const svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <style>
    .bg { fill: var(--bg, #1E293B); }
    .accent { fill: currentColor; }
  </style>
  <rect id="card" class="bg" x="4" y="4" width="56" height="56" rx="14" />
  <circle id="dot" class="accent" cx="32" cy="32" r="14" />
</svg>
''';

  // Parse and compile once into an immutable FastSvgScene.
  final scene = FastSvgDocument.parse(svg);

  // Restyle at draw time without reparsing the XML.
  const drawContext = FastSvgDrawContext(
    currentColor: Color32(0xFF38BDF8),
    tokens: {'--bg': Color32(0xFF0F172A)},
  );

  // Hit-test directly against vector geometry.
  final hit = scene.hitTest(const Offset2D(32, 32), context: drawContext);

  // Rasterize headlessly to premultiplied BGRA8888 pixels.
  final backend = SoftwareVectorBackend();
  final surface = scene.renderToSurface(
    backend,
    128,
    128,
    context: drawContext,
  );
  try {
    final bgra = surface.copyBgraBytes();
    // ignore: avoid_print
    print(
      'Rendered ${bgra.length} bytes '
      '(hit: #${hit?.nodeId}, diagnostics: ${scene.diagnostics.length})',
    );
  } finally {
    surface.dispose();
    backend.dispose();
  }
}
