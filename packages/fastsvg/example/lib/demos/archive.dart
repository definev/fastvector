import 'dart:math' as math;

import 'package:fastsvg/fastsvg.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import 'editor.dart';

const archiveFiles = {
  'Tiger': 'classic/Ghostscript_Tiger',
  'Firefox': 'classic/Firefox_Logo_2017',
  'SVG': 'classic/SVG_Logo',
  'Flutter': 'classic/flutter_logo',
  'Dart': 'classic/dart',
  'US flag': 'classic/Flag_of_the_United_States',
  'Knight': 'classic/chess_knight',
  'Devil': 'classic/blend_mode_devil',
  'Smile': 'classic/emoji_u1f600',
  'Equation': 'classic/equation',
  'Copilot': 'classic/copilot',
  'Serbia': 'classic/rs',
  'FastVector': 'logo',
  'Atlas': 'stress_dense_map_512',
  'Glass': 'stress_glass_ui_filters_512',
  'Landscape': 'stress_hero_illustration_512',
  'Masks': 'stress_nested_clips_masks_512',
  'Particles': 'stress_particle_chart_512',
};
String pathFor(String name) => 'assets/svg/${archiveFiles[name]}.svg';

class Archive extends StatelessWidget {
  const Archive({super.key});
  @override
  Widget build(BuildContext context) => Frame(
    GridView.builder(
      padding: const EdgeInsets.only(bottom: 24, top: 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 280,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: archiveFiles.length,
      itemBuilder: (context, i) {
        final name = archiveFiles.keys.elementAt(i);
        return ArtButton(
          name: name,
          onTap: () => push(context, Compare(name)),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: [
                butter,
                const Color(0xffe7e7fa),
                mint,
                const Color(0xffffdbd1),
                const Color(0xffe0eff6),
                const Color(0xfff0e6dd),
              ][i % 6],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SizedBox.expand(
                    child: FastSvg.asset(
                      pathFor(name),
                      renderMode: vector,
                      placeholderBuilder: (_) => const Center(
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorBuilder: (_, _, retry) => Center(
                        child: IconButton(
                          tooltip: 'Retry',
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: retry,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(name, style: label.copyWith(color: ink)),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class Compare extends StatefulWidget {
  const Compare(this.name, {super.key});
  final String name;
  @override
  State<Compare> createState() => _CompareState();
}

class _CompareState extends State<Compare> {
  double split = .5, zoom = 1;
  int bg = 0;
  Offset pan = Offset.zero;
  final cache = FastSvgRasterCache();
  Future<(String, FastSvgScene)>? source;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (source != null) return;
    final bundle = DefaultAssetBundle.of(context);
    final asset = pathFor(widget.name);
    source = Future.wait<Object>([
      bundle.loadString(asset),
      FastSvg.precacheAsset(asset, bundle: bundle),
    ]).then((values) => (values[0] as String, values[1] as FastSvgScene));
  }

  @override
  void dispose() {
    cache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: source,
    builder: (context, data) {
      if (!data.hasData) {
        return PageShell(
          widget.name,
          Center(
            child: data.hasError
                ? Text(data.error.toString())
                : const CircularProgressIndicator(),
          ),
        );
      }
      final (xml, scene) = data.requireData;
      final art = LayoutBuilder(
        builder: (context, c) {
          final fitted = applyBoxFit(
            BoxFit.contain,
            Size(scene.width, scene.height),
            c.biggest,
          ).destination;
          Offset constrainPan(Offset value) {
            final x = math.max(0.0, (fitted.width * zoom - c.maxWidth) / 2);
            final y = math.max(0.0, (fitted.height * zoom - c.maxHeight) / 2);
            return Offset(value.dx.clamp(-x, x), value.dy.clamp(-y, y));
          }

          Widget render(FastSvgRenderMode mode) => Transform.translate(
            offset: constrainPan(pan),
            child: Transform.scale(
              scale: zoom,
              child: FastSvg.scene(
                scene,
                renderMode: mode,
                rasterCache: cache,
                onReady: mode == vector
                    ? null
                    : () {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() {});
                        });
                      },
              ),
            ),
          );
          void slide(double x) =>
              setState(() => split = (x / c.maxWidth).clamp(.04, .96));
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onDoubleTap: () => setState(() {
                  pan = Offset.zero;
                  zoom = zoom == 1 ? 4 : 1;
                }),
                onPanUpdate: (d) {
                  setState(() => pan = constrainPan(pan + d.delta));
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    for (final mode in FastSvgRenderMode.values)
                      ClipRect(
                        clipper: _Slice(split, mode == vector),
                        child: render(mode),
                      ),
                  ],
                ),
              ),
              for (final mode in FastSvgRenderMode.values)
                Positioned(
                  top: 12,
                  left: mode == vector ? null : 12,
                  right: mode == vector ? 12 : null,
                  child: Chip(
                    label: Text(mode == vector ? 'Vector' : 'Raster'),
                    side: BorderSide.none,
                  ),
                ),
              Positioned(
                top: 0,
                bottom: 0,
                left: c.maxWidth * split - 24,
                width: 48,
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeColumn,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: (d) =>
                        slide(split * c.maxWidth + d.delta.dx),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(width: 2, color: ink),
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: ink,
                          foregroundColor: paper,
                          child: Icon(Icons.swap_horiz_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
      return PageShell(
        widget.name,
        Studio(art, [
          Dial(
            'Zoom',
            zoom,
            1,
            12,
            (v) => setState(() {
              pan = pan * ((v - 1) / math.max(.001, zoom - 1));
              zoom = v;
            }),
            suffix: '×',
          ),
          Choices(
            const ['Paper', 'Ink', 'Gold'],
            bg,
            (v) => setState(() => bg = v),
          ),
          Text(
            '${scene.geometries.length} paths   ·   ${(cache.currentBytes / 1024).round()} KB raster',
            style: mono,
          ),
        ], background: [const Color(0xffeeeae2), midnight, butter][bg]),
        actions: [EditButton(xml)],
      );
    },
  );
}

class _Slice extends CustomClipper<Rect> {
  const _Slice(this.split, this.right);
  final double split;
  final bool right;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    right ? size.width * split : 0,
    0,
    right ? size.width : size.width * split,
    size.height,
  );
  @override
  bool shouldReclip(_Slice old) => old.split != split || old.right != right;
}
