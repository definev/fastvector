import 'dart:async';
import 'dart:math' as math;

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';

class TrailLab extends StatefulWidget {
  const TrailLab({super.key});
  @override
  State<TrailLab> createState() => _TrailLabState();
}

class _TrailLabState extends State<TrailLab> {
  String id = '1f680';
  @override
  Widget build(BuildContext context) => LoadSample(
    'assets/tgs/emoji_u$id.tgs',
    (comp) => _Trail(
      key: ValueKey(id),
      comp: comp,
      picker: Options(
        const {'1f680': 'Rocket', '1f41d': 'Bee', '1f47b': 'Ghost'},
        id,
        (v) => setState(() => id = v),
      ),
    ),
  );
}

class _Trail extends StatefulWidget {
  const _Trail({super.key, required this.comp, required this.picker});
  final FastLottieComposition comp;
  final Widget picker;
  @override
  State<_Trail> createState() => _TrailState();
}

class _TrailState extends State<_Trail> with SingleTickerProviderStateMixin {
  late final player = FastLottiePlayer(widget.comp);
  late final clock = AnimationController(
    vsync: this,
    duration: widget.comp.duration,
  );
  final path = ValueNotifier<List<Offset>>([]);
  int echoes = 6;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) toggle();
    });
  }

  void toggle() => setState(() {
    if (clock.isAnimating) {
      clock.stop();
    } else {
      unawaited(clock.repeat());
    }
  });
  @override
  void dispose() {
    clock.dispose();
    path.dispose();
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Studio(
    stage: LayoutBuilder(
      builder: (context, bounds) {
        void trace(Offset p) {
          final next = Offset(
            (p.dx / bounds.maxWidth).clamp(0, 1),
            (p.dy / bounds.maxHeight).clamp(0, 1),
          );
          if (path.value.isNotEmpty &&
              (path.value.first - next).distance < .04) {
            return;
          }
          path.value = [next, ...path.value.take(11)];
        }

        return GestureDetector(
          onPanDown: (d) => trace(d.localPosition),
          onPanUpdate: (d) => trace(d.localPosition),
          child: CustomPaint(
            painter: _TrailPainter(clock, player, path, echoes),
            child: const Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Icon(Icons.gesture_rounded, color: Colors.white),
              ),
            ),
          ),
        );
      },
    ),
    bar: Timeline(
      clock,
      toggle,
      trailing: IconButton(
        tooltip: 'Reset path',
        icon: const Icon(Icons.replay_rounded),
        onPressed: () => path.value = [],
      ),
    ),
    controls: [
      widget.picker,
      Options(
        const {1: 'Solo', 6: '6 echoes', 12: '12 echoes'},
        echoes,
        (v) => setState(() => echoes = v),
      ),
    ],
  );
}

class _TrailPainter extends CustomPainter {
  _TrailPainter(this.clock, this.player, this.path, this.count)
    : super(repaint: Listenable.merge([clock, path]));
  final Animation<double> clock;
  final FastLottiePlayer player;
  final ValueNotifier<List<Offset>> path;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xff282160), BlendMode.src);
    final points = path.value;
    for (
      var i = points.isEmpty ? count - 1 : math.min(count, points.length) - 1;
      i >= 0;
      i--
    ) {
      final t = (clock.value - i * .043) % 1;
      final point = points.isEmpty
          ? Offset(
              .5 + .32 * math.sin(t * 2 * math.pi),
              .5 + .24 * math.sin(t * 4 * math.pi),
            )
          : points[i];
      final side = size.shortestSide * .32 * math.pow(.85, i);
      player.draw(
        canvas,
        Rect.fromCenter(
          center: Offset(point.dx * size.width, point.dy * size.height),
          width: side,
          height: side,
        ),
        t,
      );
    }
  }

  @override
  bool shouldRepaint(_TrailPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.player != player;
}
