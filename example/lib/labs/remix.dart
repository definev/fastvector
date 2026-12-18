import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/groove.dart';
import '../gallery/ui.dart';

class Remix extends StatelessWidget {
  const Remix({super.key});
  @override
  Widget build(BuildContext context) => LoadSample(
    chickenPath,
    (base) => _Mixer(base),
    options: const FastLottieOptions(indexProperties: true),
  );
}

class _Mixer extends StatefulWidget {
  const _Mixer(this.base);
  final FastLottieComposition base;
  @override
  State<_Mixer> createState() => _RemixState();
}

class _RemixState extends State<_Mixer> with SingleTickerProviderStateMixin {
  FastLottieComposition get base => widget.base;
  late final clock = AnimationController(vsync: this, duration: base.duration);
  double angle = 0, scale = .8, opacity = 1;
  Offset offset = Offset.zero;
  int palette = 0;
  bool pulse = false;
  // Body, shadow and the two tones of the sunglasses.
  static const colors = [
    [0xffdf0a, 0xffb403, 0xf27ad4, 0xe256bf],
    [0x51efb7, 0x00ad99, 0xffd75f, 0xff8747],
    [0xff84b4, 0xf24678, 0x95edff, 0x41acfe],
    [0xb397ff, 0x8554e8, 0xdbff68, 0x75d98d],
  ];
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dancer = LottieTarget.path(['cipa 2']);
    final body = LottieTarget.originalRgb(0xffdf0a);
    final c = colors[palette];
    // The inner dance loop runs 40 frames at 0.8 stretch (32 on the main timeline).
    final styled = base.withStyle(
      FastLottieStyle(
        values: [
          dancer.translate(offset),
          dancer.rotateBy(angle),
          dancer.scaleBy(scale),
          dancer.multiplyOpacity(opacity),
          if (pulse)
            body.rgbKeyframes([
              (frame: 0, value: c[0], hold: false),
              (frame: 20, value: c[2], hold: false),
              (frame: 40, value: c[0], hold: false),
            ])
          else
            body.rgb(c[0]),
          LottieTarget.originalRgb(0xffb403).rgb(c[1]),
          LottieTarget.originalRgb(0xf27ad4).rgb(c[2]),
          LottieTarget.originalRgb(0xe256bf).rgb(c[3]),
        ],
      ),
    );
    return Studio(
      stage: CustomPaint(
        painter: const Groove(),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final size = bounds.biggest.shortestSide;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanUpdate: (d) => setState(() {
                final next = offset + d.delta * (base.width / size);
                offset = Offset(
                  next.dx.clamp(-100, 100),
                  next.dy.clamp(-100, 100),
                );
              }),
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FastLottie(
                      composition: styled,
                      repaintBoundary: true,
                      controller: clock,
                      mode: vector,
                      semanticLabel: 'Drag chicken',
                    ),
                    const Positioned(
                      left: 18,
                      bottom: 16,
                      child: Icon(Icons.open_with_rounded, color: ink),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bar: Timeline(
        clock,
        toggle,
        trailing: IconButton(
          tooltip: 'Reset mix',
          icon: const Icon(Icons.replay_rounded),
          onPressed: () => setState(() {
            angle = 0;
            scale = .8;
            opacity = 1;
            offset = Offset.zero;
            palette = 0;
            pulse = false;
          }),
        ),
      ),
      controls: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            for (var i = 0; i < colors.length; i++)
              IconButton(
                tooltip: ['Lemon', 'Mint', 'Candy', 'Grape'][i],
                style: IconButton.styleFrom(
                  backgroundColor: Color(0xff000000 | colors[i][0]),
                ),
                onPressed: () => setState(() => palette = i),
                icon: Icon(
                  Icons.check_rounded,
                  color: i == palette ? ink : Colors.transparent,
                ),
              ),
            IconButton.filledTonal(
              tooltip: 'Color keyframes',
              isSelected: pulse,
              onPressed: () => setState(() => pulse = !pulse),
              icon: Icon(
                pulse ? Icons.auto_awesome : Icons.auto_awesome_outlined,
              ),
            ),
          ],
        ),
        Dial(
          'Rotation',
          angle,
          -180,
          180,
          (v) => setState(() => angle = v),
          readout: '${angle.round()}°',
        ),
        Dial(
          'Scale',
          scale,
          .3,
          1.2,
          (v) => setState(() => scale = v),
          readout: '${(scale * 100).round()}%',
        ),
        Dial(
          'Opacity',
          opacity,
          .1,
          1,
          (v) => setState(() => opacity = v),
          readout: '${(opacity * 100).round()}%',
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Colors & transforms', style: note),
          children: [
            for (final binding in base.bindings.where(
              (b) => b.path.length == 1 || b.originalRgb != null,
            ))
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${binding.path.join(' / ')} · ${binding.property.name}',
                  style: note,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
