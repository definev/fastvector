import 'package:material_ui/material_ui.dart';
import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';

import '../data/alpine.dart';
import '../gallery/ui.dart';
import 'editor.dart';

final mountainScene = FastSvgDocument.parse(alpine);

class Landscape extends StatefulWidget {
  const Landscape({this.compact = false, this.hour = 2, super.key});
  final bool compact;
  final double hour;
  @override
  State<Landscape> createState() => _LandscapeState();
}

class _LandscapeState extends State<Landscape>
    with SingleTickerProviderStateMixin {
  final controller = FastSvgController();
  late final AnimationController clock = AnimationController(
    vsync: this,
    lowerBound: 0,
    upperBound: 3,
    value: widget.hour,
    duration: const Duration(seconds: 12),
  )..addListener(_paint);
  bool birds = true, tower = true, playing = false;
  double wind = 0;
  late int selected = widget.hour.round();
  final custom = <String, Color>{};
  static const keys = ['sky', 'light', 'water', 'ink'];
  String token = keys.first;
  void open() => push(context, Landscape(hour: clock.value));
  Map<String, Color> get palette => {...skyColors(clock.value), ...custom};
  void _paint() {
    final t = clock.value;
    controller.batch(() {
      controller.setTokens(palette);
      controller.setClassOverride(
        'stars',
        FastSvgNodeOverride(opacity: (t - 2).clamp(0, 1)),
      );
      controller.setIdOverride(
        'sun',
        FastSvgNodeOverride(
          transform: Affine2D(
            1,
            0,
            0,
            1,
            (t - 2) * 36,
            (1 - (t - 1).abs()) * -42,
          ),
        ),
      );
      controller.setIdOverride(
        'birds',
        FastSvgNodeOverride(
          visible: birds,
          transform: Affine2D(1, 0, 0, 1, wind * 2, 0),
        ),
      );
      controller.setIdOverride('tower', FastSvgNodeOverride(visible: tower));
      controller.setIdOverride(
        'clouds',
        FastSvgNodeOverride(transform: Affine2D(1, 0, 0, 1, wind, 0)),
      );
    });
    if (playing && selected != t.round()) setState(() => selected = t.round());
  }

  @override
  void initState() {
    super.initState();
    _paint();
  }

  @override
  void dispose() {
    clock.dispose();
    controller.dispose();
    super.dispose();
  }

  void choose(int i) {
    setState(() {
      playing = false;
      selected = i;
    });
    clock.animateTo(
      i.toDouble(),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
  }

  void play() {
    setState(() => playing = !playing);
    if (playing) {
      clock.repeat(reverse: true);
    } else {
      clock.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final art = ClipRect(
      child: FittedBox(
        alignment: const Alignment(.39, 0),
        fit: BoxFit.cover,
        child: FastSvg.scene(
          mountainScene,
          width: 1440,
          height: 440,
          controller: controller,
          renderMode: vector,
          semanticsLabel: 'Alpine lake and fire lookout',
        ),
      ),
    );
    final panel = Material(
      shape: const StadiumBorder(),
      color: const Color(0xaa181225),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: playing ? 'Pause' : 'Play',
            onPressed: play,
            icon: Icon(
              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
            ),
          ),
          Container(width: 1, height: 20, color: Colors.white30),
          for (int i = 0; i < 4; i++)
            IconButton(
              tooltip: hours[i],
              onPressed: () => choose(i),
              icon: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected == i ? paper : Colors.transparent,
                ),
                width: 34,
                height: 34,
                child: Icon(
                  hourIcons[i],
                  color: selected == i ? ink : Colors.white,
                  size: 20,
                ),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40, height: 44),
            ),
          const SizedBox(width: 4),
        ],
      ),
    );
    if (widget.compact) {
      return LayoutBuilder(
        builder: (context, c) {
          final small = c.maxWidth < 510;
          return ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ArtButton(name: 'Open landscape', onTap: open, child: art),
                if (!small)
                  Positioned(
                    left: 26,
                    bottom: 20,
                    child: TextButton.icon(
                      onPressed: open,
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_outward_rounded, size: 22),
                      label: Text(
                        'Golden hour',
                        style: heavy.copyWith(fontSize: 34),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                Positioned(
                  right: small ? 8 : 24,
                  left: small ? 8 : null,
                  bottom: small ? 12 : 22,
                  child: small
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              panel,
                              const SizedBox(width: 4),
                              IconButton.filled(
                                tooltip: "Open landscape",
                                style: IconButton.styleFrom(
                                  backgroundColor: paper,
                                  foregroundColor: ink,
                                ),
                                onPressed: open,
                                icon: const Icon(Icons.arrow_outward_rounded),
                              ),
                            ],
                          ),
                        )
                      : panel,
                ),
              ],
            ),
          );
        },
      );
    }
    return PageShell(
      'CSS tokens',
      Studio(art, [
        panel,
        Choices(
          [for (final key in keys) '--$key'],
          keys.indexOf(token),
          (v) => setState(() => token = keys[v]),
        ),
        Swatches(palette[token]!, (v) {
          setState(() => custom[token] = v);
          _paint();
        }),
        Dial('Wind', wind, -100, 100, (v) {
          setState(() => wind = v);
          _paint();
        }, steps: 200),
        Wrap(
          spacing: 12,
          children: [
            FilterChip(
              label: const Text('#birds'),
              selected: birds,
              onSelected: (v) {
                setState(() => birds = v);
                _paint();
              },
            ),
            FilterChip(
              label: const Text('#tower'),
              selected: tower,
              onSelected: (v) {
                setState(() => tower = v);
                _paint();
              },
            ),
          ],
        ),
      ], minAspect: 1.45),
      actions: [
        if (custom.isNotEmpty)
          IconButton(
            tooltip: 'Reset colors',
            onPressed: () {
              setState(custom.clear);
              _paint();
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        IconButton(
          tooltip: "Edit SVG",
          icon: const Icon(Icons.code_rounded),
          onPressed: () =>
              push(context, Editor(source: alpine, tokens: palette)),
        ),
      ],
    );
  }
}
