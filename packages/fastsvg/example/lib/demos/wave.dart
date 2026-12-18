import 'dart:math' as math;

import 'package:fastsvg/fastsvg.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import 'icons.dart';

class Wave extends StatefulWidget {
  const Wave({super.key});
  @override
  State<Wave> createState() => _WaveState();
}

class _WaveState extends State<Wave> with SingleTickerProviderStateMixin {
  late final time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  final cache = FastSvgRasterCache();
  final scenes = localIcons.values.map((entry) => entry.$1).toList();
  int mode = 1;
  double count = 12;
  @override
  void dispose() {
    time.dispose();
    cache.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageShell(
    'Icon wave',
    Studio(
      LayoutBuilder(
        builder: (context, c) {
          final cell = c.maxWidth / count;
          final rows = (c.maxHeight / cell).ceil();
          return Stack(
            children: [
              for (int i = 0; i < rows * count; i++)
                Positioned(
                  left: (i % count) * cell,
                  top: (i ~/ count) * cell,
                  width: cell,
                  height: cell,
                  child: AnimatedBuilder(
                    animation: time,
                    child: Padding(
                      padding: EdgeInsets.all(cell * .12),
                      child: FastSvg.scene(
                        scenes[i % scenes.length],
                        currentColor: [butter, lilac, mint, orange][i % 4],
                        renderMode: FastSvgRenderMode.values[mode],
                        rasterCache: cache,
                      ),
                    ),
                    builder: (context, child) {
                      final phase =
                          time.value * math.pi * 2 +
                          (i % count) * .52 +
                          (i ~/ count) * .6;
                      return Transform.scale(
                        scale: .64 + .35 * math.sin(phase),
                        child: Transform.rotate(
                          angle: .38 * math.cos(phase),
                          child: child,
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      [
        Choices(
          const ['Raster', 'Vector'],
          mode,
          (v) => setState(() => mode = v),
        ),
        Dial(
          'Columns',
          count,
          6,
          18,
          (v) => setState(() => count = v),
          steps: 12,
        ),
        IconButton.filled(
          tooltip: time.isAnimating ? 'Pause' : 'Play',
          onPressed: () => setState(() {
            if (time.isAnimating) {
              time.stop();
            } else {
              time.repeat();
            }
          }),
          icon: Icon(
            time.isAnimating ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
      ],
    ),
  );
}
