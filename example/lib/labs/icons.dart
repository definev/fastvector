import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/motion_sets.dart';
import '../models/sample_catalog.dart';
import 'player.dart';

class IconGallery extends StatefulWidget {
  const IconGallery({super.key});
  @override
  State<IconGallery> createState() => _IconGalleryState();
}

class _IconGalleryState extends State<IconGallery> {
  MotionSet set = MotionSet.interface;
  int mode = 1, weatherIndex = 1, uiIndex = 0;
  Color? color;
  double stroke = 2;
  static const _colors = {
    'Ink': ink,
    'Violet': purple,
    'Pine': Color(0xff006b50),
    'Red': Color(0xffcf254f),
  };
  static const _inks = [
    Color(0xffdf2855),
    Color(0xff6d40cd),
    Color(0xffc55b0c),
    Color(0xff006d83),
    Color(0xff254ebd),
    Color(0xffae3187),
  ];

  bool get ui => set == MotionSet.interface;
  int get selected => ui ? uiIndex : weatherIndex;
  FastLottieStyle style(int i) => ui
      ? FastLottieStyle(
          values: [
            LottieTarget.slot('color.primary')
                .color(color ?? _inks[i % _inks.length]),
            LottieTarget.slot('style.outline.width').strokeWidth(stroke),
          ],
        )
      : FastLottieStyle.empty;

  @override
  Widget build(BuildContext context) {
    final icons = motionSets[set]!;
    final sample = icons[selected];
    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Options(
          {for (final family in MotionSet.values) family: family.label},
          set,
          (family) => setState(() => set = family),
        ),
        if (ui)
          Row(
            children: [
              IconButton(
                visualDensity: const VisualDensity(horizontal: -2),
                tooltip: 'Original palette',
                onPressed: () => setState(() => color = null),
                icon: const Icon(Icons.palette_outlined),
              ),
              for (final entry in _colors.entries)
                IconButton(
                  visualDensity: const VisualDensity(horizontal: -2),
                  tooltip: entry.key,
                  icon: Icon(
                    color == entry.value ? Icons.check_circle : Icons.circle,
                    color: entry.value,
                  ),
                  onPressed: () => setState(() => color = entry.value),
                ),
              Expanded(
                child: Slider(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  key: const Key('icon-stroke'),
                  min: 1,
                  max: 3,
                  value: stroke,
                  onChanged: (v) => setState(() => stroke = v),
                ),
              ),
            ],
          ),
        Options(
          const {0: 'Tap', 1: 'Loop', 2: 'Wave'},
          mode,
          (v) => setState(() => mode = v),
        ),
      ],
    );
    final preview = Pressable(
      description: 'Open timeline',
      onTap: () =>
          unawaited(openLab(context, 'Timeline', PlayerLab(initial: sample))),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: ui
                ? [
                    Color.lerp(
                      color ?? _inks[selected % _inks.length],
                      Colors.white,
                      .75,
                    )!,
                    paper,
                  ]
                : const [Color(0xff79b3f6), Color(0xffcceaff)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 25, top: 12),
              child: FastLottie.asset(
                sample.assetPath,
                mode: vector,
                style: style(selected),
                errorBuilder: failed,
                semanticLabel: sample.title,
                repaintBoundary: true,
              ),
            ),
            Positioned(
              left: 16,
              right: 14,
              bottom: 12,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      sample.title,
                      style: heading.copyWith(fontSize: 19),
                    ),
                  ),
                  const Icon(Icons.arrow_outward_rounded, size: 20),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 14,
              child: Text(sample.subtitle, style: label.copyWith(fontSize: 11)),
            ),
          ],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth >= 760;
        final columns = wide ? 6 : 4;
        final grid = GridView.builder(
          itemCount: icons.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
          ),
          itemBuilder: (context, i) => _Keycap(
            key: ValueKey(icons[i].id),
            sample: icons[i],
            style: style(i),
            mode: mode,
            phase: i / icons.length,
            selected: selected == i,
            background: ui
                ? Color.lerp(
                    color ?? _inks[i % _inks.length],
                    Colors.white,
                    .91,
                  )!
                : const [
                    Color(0xff99c3f8),
                    Color(0xffa2b8f6),
                    Color(0xffaadcfb),
                    Color(0xff93c8ff),
                  ][(i + i ~/ columns) % 4],
            choose: () => setState(() {
              if (ui) {
                uiIndex = i;
              } else {
                weatherIndex = i;
              }
            }),
          ),
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    SizedBox(
                      width: 300,
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 16,
                          children: [
                            SizedBox(height: 300, child: preview),
                            controls,
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: grid),
                  ],
                )
              : Column(
                  spacing: 10,
                  children: [
                    if (bounds.maxHeight > (ui ? 475 : 405))
                      SizedBox(
                        height: (bounds.maxHeight * .28).clamp(128, 225),
                        width: double.infinity,
                        child: preview,
                      ),
                    controls,
                    Expanded(child: grid),
                  ],
                ),
        );
      },
    );
  }
}

class _Keycap extends StatelessWidget {
  const _Keycap({
    super.key,
    required this.sample,
    required this.style,
    required this.mode,
    required this.phase,
    required this.selected,
    required this.choose,
    required this.background,
  });
  final SampleAnimation sample;
  final FastLottieStyle style;
  final int mode;
  final double phase;
  final bool selected;
  final VoidCallback choose;
  final Color background;

  @override
  Widget build(BuildContext context) => LoadSample(
    sample.assetPath,
    options: const FastLottieOptions(indexProperties: true),
    (base) => _IconPlayer(config: this, base: base),
  );
}

class _IconPlayer extends StatefulWidget {
  const _IconPlayer({required this.config, required this.base});
  final _Keycap config;
  final FastLottieComposition base;
  @override
  State<_IconPlayer> createState() => _IconPlayerState();
}

class _IconPlayerState extends State<_IconPlayer>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: widget.base.duration,
  );
  bool reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context);
    sync();
  }

  @override
  void didUpdateWidget(_IconPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.mode != widget.config.mode) sync();
  }

  void sync() {
    clock.value = 0;
    if (reduced) return;
    if (widget.config.mode == 1) unawaited(clock.repeat());
    if (widget.config.mode == 2) {
      clock.value = (1 - widget.config.phase) % 1;
      unawaited(clock.repeat(period: const Duration(milliseconds: 3400)));
    }
  }

  void play() {
    if (widget.config.mode == 0 && !reduced) unawaited(clock.forward(from: 0));
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tile = widget.config;
    return Pressable(
      description: tile.sample.title,
      onEnter: play,
      onTap: () {
        tile.choose();
        play();
      },
      child: AnimatedContainer(
        duration: quick,
        decoration: BoxDecoration(
          color: tile.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            width: 2.5,
            color: tile.selected ? ink : Colors.transparent,
          ),
        ),
        child: FractionallySizedBox(
          widthFactor: .9,
          heightFactor: .9,
          child: FastLottie(
            composition: widget.base.withStyle(tile.style),
            mode: vector,
            controller: tile.mode == 2
                ? clock.drive(CurveTween(curve: const Interval(0, .46)))
                : clock,
            repaintBoundary: true,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
