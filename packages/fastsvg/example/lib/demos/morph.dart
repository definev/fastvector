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
  int _selected = 0;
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

  void _selectShape(int index) {
    if (_mode == 0) {
      setState(() => _selected = index);
    } else {
      setState(() {
        if (index != _scrubTo) {
          _scrubFrom = _scrubTo;
          _scrubTo = index;
        }
      });
    }
  }

  void _cycleNext() {
    final len = _currentScenes.length;
    if (len < 2) return;
    setState(() {
      _selected = (_selected + 1) % len;
    });
  }

  void _toggleAutoPlay() {
    if (_autoTimer != null) {
      _autoTimer!.cancel();
      setState(() => _autoTimer = null);
      return;
    }
    if (_mode != 0) {
      setState(() => _mode = 0);
    }
    _cycleNext();
    setState(() {
      _autoTimer = Timer.periodic(
        const Duration(milliseconds: 950),
        (_) => _cycleNext(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final set = _currentSet;
    final scenes = _currentScenes;
    final currentSvg = set.items[_mode == 0 ? _selected : _scrubTo].svg;
    final activeColor = set.usesCurrentColor ? _tintColor : null;

    final stage = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _mode == 0 ? _cycleNext : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(36),
            child: LayoutBuilder(
              builder: (context, c) {
                final dim =
                    (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight).clamp(
                      96.0,
                      260.0,
                    );
                if (_mode == 0) {
                  return AnimatedFastSvgMorph.scene(
                    scenes[_selected],
                    width: dim,
                    height: dim,
                    spring: _springs[_springIndex],
                    currentColor: activeColor,
                  );
                }
                return FastSvgMorph.scenes(
                  from: scenes[_scrubFrom],
                  to: scenes[_scrubTo],
                  progress: AlwaysStoppedAnimation<double>(_progress),
                  width: dim,
                  height: dim,
                  currentColor: activeColor,
                );
              },
            ),
          ),
          Positioned(
            bottom: 14,
            child: Text(
              _mode == 0
                  ? '${set.items[_selected].name} · Tap stage or shapes rapidly to interrupt'
                  : '${set.items[_scrubFrom].name} → ${set.items[_scrubTo].name} '
                        '(${(_progress * 100).round()}%)',
              style: mono.copyWith(color: Colors.white60),
            ),
          ),
        ],
      ),
    );

    final shapeChips = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < set.items.length; i++)
          _ShapeChip(
            scene: scenes[i],
            name: set.items[i].name,
            selected: _mode == 0 ? i == _selected : i == _scrubTo,
            secondary: _mode == 1 && i == _scrubFrom,
            currentColor: set.usesCurrentColor
                ? (context.dark ? paper : ink)
                : null,
            onTap: () => _selectShape(i),
          ),
      ],
    );

    return PageShell(
      'SVG morph',
      Studio(stage, [
        Choices([for (final s in morphSets) s.title], _setIndex, _selectSet),
        shapeChips,
        Choices(const ['Spring', 'Scrub'], _mode, (v) {
          if (v == 1 && _autoTimer != null) {
            _autoTimer!.cancel();
            _autoTimer = null;
          }
          setState(() => _mode = v);
        }),
        if (_mode == 0)
          Choices(
            const ['Snappy', 'Smooth', 'Bouncy'],
            _springIndex,
            (v) => setState(() => _springIndex = v),
          )
        else
          Dial(
            'Progress',
            _progress,
            0,
            1,
            (v) => setState(() => _progress = v),
          ),
        if (set.usesCurrentColor)
          Swatches(_tintColor, (c) => setState(() => _tintColor = c)),
      ], background: midnight),
      actions: [
        IconButton(
          tooltip: _autoTimer != null ? 'Pause cycle' : 'Auto cycle',
          icon: Icon(
            _autoTimer != null ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
          onPressed: _toggleAutoPlay,
        ),
        EditButton(currentSvg),
      ],
    );
  }
}

class _ShapeChip extends StatelessWidget {
  const _ShapeChip({
    required this.scene,
    required this.name,
    required this.selected,
    required this.secondary,
    required this.currentColor,
    required this.onTap,
  });

  final FastSvgScene scene;
  final String name;
  final bool selected;
  final bool secondary;
  final Color? currentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? Theme.of(context).scaffoldBackgroundColor
        : context.foreground;
    final bg = selected
        ? context.foreground
        : secondary
        ? orange.withValues(alpha: .2)
        : context.panel;
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: fg,
        backgroundColor: bg,
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FastSvg.scene(
            scene,
            width: 18,
            height: 18,
            currentColor: selected ? fg : currentColor,
            renderMode: vector,
          ),
          const SizedBox(width: 7),
          Text(name, style: label.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
