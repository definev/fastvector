import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../data/prints.dart';
import '../gallery/ui.dart';
import 'editor.dart';

final _illustration = svg('''
<rect width="360" height="300" fill="#ffd89d"/>
<circle cx="242" cy="98" r="68" fill="#ff5733"/>
<path d="M0 122H360V300H0Z" fill="#3f79af"/>
<g stroke="#fff6cf" fill="none" stroke-width="3">
<path d="M182 132H311M222 142H293M238 155H266M56 241H108M181 247H207M227 262H248M100 270H156M32 183H51M261 184H290"/>
</g>
<path d="M69 185L166 40V185Z" fill="#fff8dd"/>
<path d="M175 88L229 185H175Z" fill="#ffb42b"/>
<path d="M54 194H251L222 221H86Z" fill="#172558"/>
''');
final _embedded =
    'data:image/svg+xml;base64,${base64Encode(utf8.encode(_illustration))}';

String stamp({String? href, int fit = 1, double angle = -9}) => svg('''
<g transform="rotate($angle 180 150)">
 <rect x="80" y="29" width="200" height="242" fill="#fff9df"/>
 <rect x="80" y="29" width="200" height="242" fill="none" stroke="#fff9df" stroke-width="14" stroke-dasharray="8 6"/>
 <rect x="93" y="42" width="174" height="216" fill="#ffd89d"/>
 <image href="${href ?? _embedded}" x="93" y="42" width="174" height="216" preserveAspectRatio="${['xMidYMid meet', 'xMidYMid slice', 'none'][fit]}" image-rendering="pixelated"/>
</g>
<g fill="none" stroke="#221730" stroke-width="3" opacity=".78" transform="rotate(12 258 198)">
<circle cx="258" cy="198" r="48"/><circle cx="258" cy="198" r="40" stroke-dasharray="3 3"/>
<path d="M232 198Q252 180 271 192T335 192M232 210Q252 192 271 204T335 204M232 222Q252 204 271 216T335 216"/>
</g>''');

// Render a small pixel version locally so both image sources work offline.
Future<Uint8List> _pixels() async {
  final recorder = ui.PictureRecorder();
  final canvas = FlutterVectorCanvas(ui.Canvas(recorder));
  FastSvgDocument.parse(_illustration)
      .draw(canvas, viewport: const Rect2D.fromLTWH(0, 0, 72, 60));
  final picture = recorder.endRecording();
  final image = await picture.toImage(72, 60);
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return Uint8List.sublistView(bytes!);
}

class Postcard extends StatefulWidget {
  const Postcard({super.key});
  @override
  State<Postcard> createState() => _PostcardState();
}

class _PostcardState extends State<Postcard> {
  int source = 0, fit = 1;
  double angle = -9;
  late final png = _pixels();
  Future<Uint8List?> resolve(String href) async =>
      href == 'boat.png' ? await png : null;
  @override
  Widget build(BuildContext context) {
    final xml = stamp(
      href: source == 1 ? 'boat.png' : null,
      fit: fit,
      angle: angle,
    );
    return PageShell(
      'Image fills',
      Studio(
        FastSvg.memory(
          utf8.encode(xml),
          renderMode: vector,
          compileOptions: const SvgCompileOptions(allowExternalImageRefs: true),
          imageResolver: resolve,
        ),
        [
          Choices(
            const ['Nested SVG', 'PNG resolver'],
            source,
            (v) => setState(() => source = v),
          ),
          Choices(
            const ['Meet', 'Slice', 'Stretch'],
            fit,
            (v) => setState(() => fit = v),
          ),
          Dial(
            'Rotate',
            angle,
            -20,
            20,
            (v) => setState(() => angle = v),
            steps: 40,
            suffix: '°',
          ),
        ],
        background: const Color(0xffffa29e),
      ),
      actions: [if (source == 0) EditButton(xml)],
    );
  }
}
