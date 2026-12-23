import 'dart:async';

import 'package:fastsvg/fastsvg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/symbols.dart';
import '../gallery/ui.dart';
import 'editor.dart';

final class MorphPreset {
  const MorphPreset(this.name, this.svg);
  final String name;
  final String svg;
}

final class MorphSet {
  const MorphSet(this.title, this.items, {this.usesCurrentColor = false});
  final String title;
  final List<MorphPreset> items;
  final bool usesCurrentColor;
}

const _h = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">';
const _hs =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
    'fill="none" stroke="currentColor" stroke-width="2.1" '
    'stroke-linecap="round" stroke-linejoin="round">';

final List<MorphSet> morphSets = [
  const MorphSet('Filled', [
    MorphPreset(
      'Play',
      '$_h<path d="M7 4.8 L19.8 12 L7 19.2 Z" fill="#ff542f"/></svg>',
    ),
    MorphPreset(
      'Pause',
      '$_h'
          '<rect x="5.5" y="4.5" width="4.5" height="15" rx="1.6" fill="#ffd575"/>'
          '<rect x="14" y="4.5" width="4.5" height="15" rx="1.6" fill="#ffd575"/>'
          '</svg>',
    ),
    MorphPreset(
      'Stop',
      '$_h<rect x="5.5" y="5.5" width="13" height="13" rx="2.6" fill="#abe1cf"/></svg>',
    ),
    MorphPreset(
      'Heart',
      '$_h<path d="M12 20.4 C12 20.4 3.5 15 3.5 9.2 C3.5 6.3 5.7 4.2 8.4 4.2 '
          'C10.1 4.2 11.4 5.1 12 6.4 C12.6 5.1 13.9 4.2 15.6 4.2 '
          'C18.3 4.2 20.5 6.3 20.5 9.2 C20.5 15 12 20.4 12 20.4 Z" '
          'fill="#ff6b8b"/></svg>',
    ),
    MorphPreset(
      'Star',
      '$_h<path d="M12 2.8 L14.8 8.6 L21.2 9.5 L16.6 14 L17.7 20.3 '
          'L12 17.3 L6.3 20.3 L7.4 14 L2.8 9.5 L9.2 8.6 Z" '
          'fill="#c8b8ff"/></svg>',
    ),
    MorphPreset(
      'Bolt',
      '$_h<path d="M13.5 2.5 L4.8 13.5 H11.4 L10.2 21.5 L19.2 10.5 H12.6 Z" '
          'fill="#ffbf28"/></svg>',
    ),
  ]),
  const MorphSet('Strokes', [
    MorphPreset(
      'Menu',
      '$_hs'
          '<line x1="4" y1="6.5" x2="20" y2="6.5"/>'
          '<line x1="4" y1="12" x2="20" y2="12"/>'
          '<line x1="4" y1="17.5" x2="20" y2="17.5"/>'
          '</svg>',
    ),
    MorphPreset(
      'Close',
      '$_hs'
          '<line x1="6" y1="6" x2="18" y2="18"/>'
          '<line x1="18" y1="6" x2="6" y2="18"/>'
          '</svg>',
    ),
    MorphPreset(
      'Plus',
      '$_hs'
          '<line x1="12" y1="5" x2="12" y2="19"/>'
          '<line x1="5" y1="12" x2="19" y2="12"/>'
          '</svg>',
    ),
    MorphPreset(
      'Check',
      '$_hs<path d="M4.5 12.6 L9.6 17.6 L19.6 6.8"/>'
          '</svg>',
    ),
    MorphPreset(
      'Arrow',
      '$_hs'
          '<line x1="5" y1="12" x2="19" y2="12"/>'
          '<path d="M13 6 L19 12 L13 18"/>'
          '</svg>',
    ),
    MorphPreset(
      'Search',
      '$_hs'
          '<circle cx="10.5" cy="10.5" r="6"/>'
          '<line x1="15.2" y1="15.2" x2="20" y2="20"/>'
          '</svg>',
    ),
  ], usesCurrentColor: true),
  const MorphSet('Weather', [
    MorphPreset(
      'Sun',
      '$_h'
          '<circle id="orb" cx="12" cy="12" r="4.8" fill="#ffd575"/>'
          '<path id="accent1" d="M12 2.4 V5 M12 19 V21.6 M2.4 12 H5 M19 12 H21.6" '
          'stroke="#ff9e44" stroke-width="2" stroke-linecap="round"/>'
          '<path id="accent2" d="M5.2 5.2 L7 7 M17 17 L18.8 18.8 M18.8 5.2 L17 7 M7 17 L5.2 18.8" '
          'stroke="#ffd575" stroke-width="2" stroke-linecap="round"/>'
          '</svg>',
    ),
    MorphPreset(
      'Moon',
      '$_h'
          '<path id="orb" d="M15.4 4.2 C10.6 4.6 7 8.7 7.4 13.6 C7.8 18.1 11.7 21.1 16.2 20.6 '
          'C18.1 20.4 19.7 19.5 20.9 18.2 C16.6 18.5 13 15.2 12.8 10.9 '
          'C12.7 8.1 13.7 5.8 15.4 4.2 Z" fill="#c8b8ff"/>'
          '<circle id="accent1" cx="17.8" cy="7.2" r="1.3" fill="#ffd575"/>'
          '<circle id="accent2" cx="20.2" cy="11.2" r="0.9" fill="#abe1cf"/>'
          '</svg>',
    ),
    MorphPreset(
      'Cloud',
      '$_h'
          '<path id="orb" d="M6.8 16.8 H17.6 C19.8 16.8 21.4 15.1 21.4 13 '
          'C21.4 11 19.9 9.4 17.9 9.2 C17.3 6.5 14.9 4.5 12 4.5 '
          'C8.9 4.5 6.4 6.8 6 9.8 C4.1 10.1 2.6 11.7 2.6 13.7 '
          'C2.6 15.5 4.4 16.8 6.8 16.8 Z" fill="#abe1cf"/>'
          '<line id="accent1" x1="9" y1="19" x2="8" y2="21.5" '
          'stroke="#60a5fa" stroke-width="2" stroke-linecap="round"/>'
          '<line id="accent2" x1="15" y1="19" x2="14" y2="21.5" '
          'stroke="#60a5fa" stroke-width="2" stroke-linecap="round"/>'
          '</svg>',
    ),
    MorphPreset(
      'Storm',
      '$_h'
          '<path id="orb" d="M6.8 14.5 H17.6 C19.8 14.5 21.4 12.9 21.4 10.9 '
          'C21.4 9 19.9 7.5 17.9 7.3 C17.3 4.8 14.9 3 12 3 '
          'C8.9 3 6.4 5.2 6 8 C4.1 8.3 2.6 9.8 2.6 11.6 '
          'C2.6 13.3 4.4 14.5 6.8 14.5 Z" fill="#94a3b8"/>'
          '<path id="accent1" d="M13 13.5 L9.5 18 H12.4 L11.4 22 L15.5 16.8 H12.6 Z" '
          'fill="#ffd575"/>'
          '</svg>',
    ),
  ]),
  MorphSet('Studio', [
    for (final icon in semanticIcons.take(6)) MorphPreset(icon.name, icon.svg),
  ], usesCurrentColor: true),
];

/// Compact static triptych preview shown on the Gallery card (`t=0 → 0.5 → 1`).
class MorphCardPreview extends StatelessWidget {
  const MorphCardPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final from = morphSets[0].items[0].svg; // Play
    final to = morphSets[0].items[4].svg; // Star
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final t in const [0.0, 0.5, 1.0])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: t == 0.5 ? .12 : .05,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: FastSvgMorph.strings(
                        from: from,
                        to: to,
                        progress: AlwaysStoppedAnimation<double>(t),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class MorphDemo extends StatefulWidget {
  const MorphDemo({super.key});

  @override
  State<MorphDemo> createState() => _MorphDemoState();
}

class _MorphDemoState extends State<MorphDemo> {
  int _setIndex = 0;
  int _selected = 3;
  int _mode = 0; // 0 = Spring (implicit/interruptible), 1 = Scrub (controlled)
  int _springIndex = 0; // 0 = Snappy, 1 = Smooth, 2 = Bouncy
  int _scrubFrom = 0;
  int _scrubTo = 1;
  double _progress = 0.5;
  Color _tintColor = const Color(0xfffff9e7);
  Timer? _autoTimer;

  late final List<List<FastSvgScene>> _scenes = [
    for (final set in morphSets)
      [for (final item in set.items) FastSvgDocument.parse(item.svg)],
  ];

  static const _springs = [
    FastSvgMorphSprings.snappy,
    FastSvgMorphSprings.smooth,
    FastSvgMorphSprings.bouncy,
  ];

  MorphSet get _currentSet => morphSets[_setIndex];
  List<FastSvgScene> get _currentScenes => _scenes[_setIndex];

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  void _selectSet(int index) {
    if (index == _setIndex) return;
    setState(() {
      _setIndex = index;
      _selected = 0;
      _scrubFrom = 0;
      _scrubTo = _currentScenes.length > 1 ? 1 : 0;
    });
  }

  bool _editingFrom = false;

  void _stop() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  void _selectShape(int index) {
    setState(() {
      _stop();
      if (_mode == 0) {
        _selected = index;
      } else if (_editingFrom) {
        if (index == _scrubTo) _scrubTo = _scrubFrom;
        _scrubFrom = index;
      } else {
        if (index == _scrubFrom) _scrubFrom = _scrubTo;
        _scrubTo = index;
      }
    });
  }

  void _changeMode(int mode) {
    if (_mode == mode) return;
    setState(() {
      _stop();
      if (mode == 1) {
        _scrubFrom = _selected;
        _scrubTo = (_selected + 1) % _currentScenes.length;
        _editingFrom = false;
        _progress = .5;
      } else {
        _selected = _progress < .5 ? _scrubFrom : _scrubTo;
      }
      _mode = mode;
    });
  }

  void _advance(int delta) => setState(() {
    _selected = (_selected + delta) % _currentScenes.length;
  });

  void _toggleAutoPlay() {
    if (_autoTimer != null) {
      setState(_stop);
      return;
    }
    _advance(1);
    _autoTimer = Timer.periodic(
      const Duration(milliseconds: 950),
      (_) => _advance(1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final set = _currentSet;
    final scenes = _currentScenes;
    final spring = _mode == 0;
    final target = spring
        ? _selected
        : _editingFrom
        ? _scrubFrom
        : _scrubTo;
    final tint = set.usesCurrentColor ? _tintColor : null;
    final lightStage = tint != null && tint.computeLuminance() < .12;
    final fg = lightStage ? ink : paper;
    final accent =
        tint ??
        switch (_setIndex) {
          0 => [
            orange,
            butter,
            mint,
            const Color(0xffff6b8b),
            lilac,
            const Color(0xffffbf28),
          ][target],
          _ => [butter, lilac, mint, const Color(0xff94a3b8)][target],
        };
    final stage = ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: ColoredBox(
        color: lightStage ? const Color(0xffe5e3f0) : midnight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: .68,
                    colors: [
                      accent.withValues(alpha: .25),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: CustomPaint(painter: _Grid(fg)),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: spring ? () => _advance(1) : null,
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final dim = (c.biggest.shortestSide * .7).clamp(
                        0.0,
                        340.0,
                      );
                      return spring
                          ? AnimatedFastSvgMorph.scene(
                              scenes[_selected],
                              width: dim,
                              height: dim,
                              spring: _springs[_springIndex],
                              currentColor: tint,
                            )
                          : FastSvgMorph.scenes(
                              from: scenes[_scrubFrom],
                              to: scenes[_scrubTo],
                              progress: AlwaysStoppedAnimation<double>(
                                _progress,
                              ),
                              width: dim,
                              height: dim,
                              currentColor: tint,
                            );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 18,
              right: 18,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    spring ? set.items[target].name.toUpperCase() : 'SCRUB',
                    style: label.copyWith(
                      color: fg,
                      fontSize: 12,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    spring
                        ? '0${target + 1} / 0${scenes.length}'
                        : '${(_progress * 100).round()}%',
                    style: mono.copyWith(color: fg),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 10,
              left: 12,
              right: 12,
              child: IconTheme(
                data: IconThemeData(color: fg),
                child: spring
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: 'Previous shape',
                            onPressed: () => _advance(-1),
                            icon: const Icon(Icons.skip_previous_rounded),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: fg,
                              foregroundColor: lightStage ? paper : midnight,
                            ),
                            tooltip: _autoTimer == null
                                ? 'Auto cycle'
                                : 'Pause cycle',
                            onPressed: _toggleAutoPlay,
                            icon: Icon(
                              _autoTimer == null
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Next shape',
                            onPressed: () => _advance(1),
                            icon: const Icon(Icons.skip_next_rounded),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          for (final i in [_scrubFrom, _scrubTo]) ...[
                            FastSvg.scene(
                              scenes[i],
                              width: 30,
                              height: 30,
                              currentColor: tint,
                              renderMode: vector,
                            ),
                            if (i == _scrubFrom)
                              Expanded(
                                child: Slider(
                                  activeColor: fg,
                                  inactiveColor: fg.withValues(alpha: .22),
                                  value: _progress,
                                  onChanged: (v) =>
                                      setState(() => _progress = v),
                                ),
                              ),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );

    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Segments([for (final s in morphSets) s.title], _setIndex, _selectSet),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            final columns = scenes.length == 4 ? (c.maxWidth < 300 ? 2 : 4) : 3;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < scenes.length; i++)
                  SizedBox(
                    width: (c.maxWidth - 8 * (columns - 1)) / columns,
                    child: _Tile(
                      selected: i == target,
                      onTap: () => _selectShape(i),
                      name: set.items[i].name,
                      icon: FastSvg.scene(
                        scenes[i],
                        width: 34,
                        height: 34,
                        renderMode: vector,
                        currentColor: i == target ? paper : context.foreground,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        _Segments(const ['Spring', 'Scrub'], _mode, _changeMode),
        const SizedBox(height: 12),
        if (spring)
          Row(
            children: [
              for (var i = 0; i < _springs.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _Tile(
                    selected: i == _springIndex,
                    onTap: () => setState(() => _springIndex = i),
                    name: const ['Snappy', 'Smooth', 'Bouncy'][i],
                    icon: CustomPaint(
                      size: const Size(52, 23),
                      painter: _Curve(
                        i,
                        i == _springIndex ? lilac : context.foreground,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          )
        else
          Row(
            children: [
              for (final from in [true, false]) ...[
                if (!from)
                  IconButton(
                    tooltip: 'Swap shapes',
                    icon: const Icon(Icons.swap_horiz_rounded),
                    onPressed: () => setState(() {
                      final previous = _scrubFrom;
                      _scrubFrom = _scrubTo;
                      _scrubTo = previous;
                    }),
                  ),
                Expanded(
                  child: _Tile(
                    selected: _editingFrom == from,
                    onTap: () => setState(() => _editingFrom = from),
                    name: set.items[from ? _scrubFrom : _scrubTo].name,
                    icon: Text(
                      from ? 'FROM' : 'TO',
                      style: mono.copyWith(
                        color: _editingFrom == from
                            ? lilac
                            : context.foreground,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        if (set.usesCurrentColor) ...[
          const SizedBox(height: 16),
          Swatches(_tintColor, (c) => setState(() => _tintColor = c)),
        ],
      ],
    );
    return PageShell(
      'SVG morph',
      LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 820;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: wide
                ? Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: (c.maxHeight - 24).clamp(440.0, 720.0),
                          child: stage,
                        ),
                      ),
                      const SizedBox(width: 28),
                      SizedBox(width: 380, child: controls),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(
                        height: (c.maxHeight - 412).clamp(228.0, 420.0),
                        child: stage,
                      ),
                      const SizedBox(height: 16),
                      controls,
                    ],
                  ),
          );
        },
      ),
      actions: [EditButton(set.items[target].svg)],
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments(this.names, this.index, this.select);
  final List<String> names;
  final int index;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.panel,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: Semantics(
              selected: index == i,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: index == i ? context.foreground : null,
                  foregroundColor: index == i
                      ? Theme.of(context).scaffoldBackgroundColor
                      : context.foreground,
                ),
                onPressed: () => select(i),
                child: FittedBox(child: Text(names[i], style: label)),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.selected,
    required this.onTap,
    required this.name,
    required this.icon,
  });
  final bool selected;
  final VoidCallback onTap;
  final String name;
  final Widget icon;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? midnight : context.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          width: 2,
          color: selected ? lilac : Colors.transparent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
          child: Column(
            children: [
              icon,
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name,
                  style: label.copyWith(
                    fontSize: 13,
                    color: selected ? paper : context.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Grid extends CustomPainter {
  const _Grid(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..color = color.withValues(alpha: .15);
    for (double x = center.dx % 18; x < size.width; x += 18) {
      for (double y = center.dy % 18; y < size.height; y += 18) {
        canvas.drawCircle(Offset(x, y), .85, paint);
      }
    }
    paint
      ..style = PaintingStyle.stroke
      ..color = color.withValues(alpha: .09);
    for (final r in [.35, .46]) {
      canvas.drawCircle(center, size.shortestSide * r, paint);
    }
  }

  @override
  bool shouldRepaint(_Grid old) => color != old.color;
}

class _Curve extends CustomPainter {
  const _Curve(this.index, this.color);
  final int index;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(1, 21);
    switch (index) {
      case 0:
        path
          ..cubicTo(9, 21, 7, 2, 17, 5)
          ..quadraticBezierTo(24, 8, 32, 7);
      case 1:
        path.cubicTo(17, 21, 17, 7, 42, 7);
      case 2:
        path
          ..cubicTo(8, 21, 9, -7, 18, 5)
          ..cubicTo(28, 21, 28, 1, 38, 7)
          ..quadraticBezierTo(43, 10, 47, 7);
    }
    canvas.drawPath(
      path..lineTo(51, 7),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Curve old) => index != old.index || color != old.color;
}
