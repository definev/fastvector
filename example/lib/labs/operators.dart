import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';

typedef _Json = Map<String, dynamic>;
_Json _prop(Object value) => {'a': 0, 'k': value};
_Json _spin(int degrees, int end) => {
  'a': 1,
  'k': [
    {
      't': 0,
      's': [0],
      'o': {
        'x': [0],
        'y': [0],
      },
      'i': {
        'x': [1],
        'y': [1],
      },
    },
    {
      't': end,
      's': [degrees],
    },
  ],
};
_Json _fill(List<num> rgb) => {'ty': 'fl', 'c': _prop(rgb), 'o': _prop(100)};
_Json _circle(double x, double y, double diameter) => {
  'ty': 'el',
  'p': _prop([x, y]),
  's': _prop([diameter, diameter]),
};
_Json _layer(int id, int turn, List<_Json> shapes, {bool pool = false}) => {
  'ty': 4,
  'ind': id,
  'ip': 0,
  'op': pool ? 146 : 120,
  'st': 0,
  'ks': {
    'p': _prop(pool ? [200, 150] : [120, 120]),
    'r': _spin(turn, pool ? 146 : 120),
  },
  'shapes': shapes,
};
const flowerPaper = Color(0xffb1a4ff);
const pond = Color(0xffa8edeb);

_Json _gradient(String name, List<num> start, List<num> end, List<num> stops) =>
    {
      'ty': 'gf',
      'nm': name,
      't': 1,
      's': _prop(start),
      'e': _prop(end),
      'g': {
        'p': 2,
        'k': _prop([0, ...stops.take(3), 1, ...stops.skip(3)]),
      },
      'o': _prop(100),
    };

/// One turning petal, repeated around a stationary, blinking face.
FastLottieComposition bloom({
  int copies = 12,
  double rounding = 16,
  double trim = 100,
  int merge = 0,
}) {
  final petals = _layer(1, 90, [
    {
      'ty': 'rc',
      's': _prop([38, 80]),
      'p': _prop([0, -66]),
      'r': _prop(0),
    },
    {'ty': 'rd', 'r': _prop(rounding)},
    if (merge != 0) ...[
      _circle(0, -98, 30),
      {'ty': 'mm', 'mm': merge},
    ],
    {'ty': 'tm', 's': _prop(0), 'e': _prop(trim), 'o': _prop(0), 'm': 1},
    _gradient('Petal', [0, -100], [0, -30], [1, 1, .97, 1, .69, .83]),
    {
      'ty': 'rp',
      'c': _prop(copies),
      'tr': {'r': _prop(360 / copies)},
    },
  ]);
  const dark = [.14, .08, .20];
  return FastLottieComposition.fromJson({
    'v': '5.12.2',
    'fr': 30,
    'ip': 0,
    'op': 120,
    'w': 240,
    'h': 240,
    'layers': [
      _layer(2, 0, [
        for (final x in [-15, 15])
          {
            'ty': 'el',
            'p': _prop([x, -7]),
            's': {
              'a': 1,
              'k': [
                for (final t in [0, 42, 45, 48, 99, 102, 105, 120])
                  {
                    't': t,
                    's': [8, t == 45 || t == 102 ? 2 : 21],
                  },
              ],
            },
          },
        _fill(dark),
      ]),
      _layer(3, 0, [
        {
          'ty': 'sh',
          'ks': _prop({
            'v': [
              [-21, 14],
              [21, 14],
            ],
            'i': [
              [0, 0],
              [-9, 17],
            ],
            'o': [
              [9, 17],
              [0, 0],
            ],
            'c': false,
          }),
        },
        {'ty': 'st', 'c': _prop(dark), 'w': _prop(5), 'lc': 2},
      ]),
      _layer(4, 0, [
        for (final x in [-28.0, 28.0]) _circle(x, 10, 13),
        _fill([1, .43, .33]),
      ]),
      _layer(5, 0, [
        _circle(0, 0, 94),
        _gradient('Sun', [0, -42], [0, 45], [1, .94, .19, 1, .65, .03]),
      ]),
      petals,
    ],
  }, options: const FastLottieOptions(indexProperties: true));
}

const petals = {
  'Pearl': [0xfffef7, 0xffb0d4],
  'Punch': [0xff5966, 0xc61665],
  'Pool': [0x76ffeb, 0x148ce3],
  'Grape': [0x9154f6, 0x461390],
};

const blends = [
  'Normal',
  'Multiply',
  'Screen',
  'Overlay',
  'Darken',
  'Lighten',
  'Color dodge',
  'Color burn',
  'Hard light',
  'Soft light',
  'Difference',
  'Exclusion',
  'Hue',
  'Saturation',
  'Color',
  'Luminosity',
  'Add',
];

/// Overlapping pools beneath the frog. The matte and mask clip the top pool
/// before blending it against the water, so all 17 blend modes have a backdrop.
FastLottieComposition layers({
  int blend = 1,
  int matte = 0,
  bool mask = false,
  double distance = 32,
}) {
  _Json pool(int id, int turn, List<_Json> shapes) =>
      _layer(id, turn, shapes, pool: true);
  return FastLottieComposition.fromJson({
    'v': '5.12.2',
    'fr': 30,
    'ip': 0,
    'op': 146,
    'w': 400,
    'h': 300,
    'layers': [
      if (matte != 0)
        pool(1, -360, [
          _circle(0, -33, 188),
          _gradient('Matte', [0, -120], [0, 60], [1, 1, 1, .05, .05, .05]),
        ]),
      pool(2, 360, [
        _circle(0, -distance, 188),
        _gradient('Lagoon', [0, -125], [0, 74], [.44, .90, 1, .03, .56, .95]),
      ])..addAll({
        'bm': blend,
        'tt': matte,
        if (mask)
          'masksProperties': [
            {
              'mode': 'a',
              'inv': true,
              'pt': _prop({
                'v': [
                  [-15, -170],
                  [15, -170],
                  [15, 170],
                  [-15, 170],
                ],
                'i': List.filled(4, [0, 0]),
                'o': List.filled(4, [0, 0]),
                'c': true,
              }),
            },
          ],
      }),
      pool(3, -360, [
        _circle(distance, 0, 184),
        _gradient('Tide', [0, -93], [0, 93], [.2, .77, .81, .78, 1, .94]),
      ]),
      pool(4, 0, [
        _circle(0, 0, 224),
        _fill([.53, .9, .97]),
      ]),
    ],
  });
}

class PondArt extends StatelessWidget {
  const PondArt({super.key, this.water, this.clock});
  final FastLottieComposition? water;
  final Animation<double>? clock;
  static final preview = layers();
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      FastLottie(
        composition: water ?? preview,
        controller: clock,
        mode: vector,
        repaintBoundary: true,
        excludeFromSemantics: true,
      ),
      FastLottie.asset(
        'assets/illustrations/frog.json',
        controller: clock,
        mode: vector,
        repaintBoundary: true,
        semanticLabel: 'Jumping frog',
      ),
    ],
  );
}

class Operators extends StatefulWidget {
  const Operators({super.key, this.composite = false});
  final bool composite;
  @override
  State<Operators> createState() => _OperatorsState();
}

class _OperatorsState extends State<Operators>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(vsync: this, duration: comp.duration);
  int copies = 12, merge = 0, blend = 1, matte = 0;
  String shade = petals.keys.first;
  double rounding = 16, trim = 100, distance = 32;
  bool mask = false;
  late FastLottieComposition comp = create();
  FastLottieComposition create() => widget.composite
      ? layers(blend: blend, matte: matte, mask: mask, distance: distance)
      : bloom(copies: copies, rounding: rounding, trim: trim, merge: merge);
  void edit(VoidCallback change) => setState(() {
    change();
    comp = create();
  });
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) toggle();
    });
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  void toggle() => setState(() {
    if (clock.isAnimating) {
      clock.stop();
    } else {
      unawaited(clock.repeat());
    }
  });
  @override
  Widget build(BuildContext context) => Studio(
    stage: ColoredBox(
      color: widget.composite ? pond : flowerPaper,
      child: widget.composite
          ? PondArt(water: comp, clock: clock)
          : FastLottie(
              composition: comp.withStyle(
                FastLottieStyle(
                  values: [
                    LottieTarget.path(['**', 'Petal'])
                        .gradientRgb(petals[shade]!),
                  ],
                ),
              ),
              controller: clock,
              mode: vector,
            ),
    ),
    bar: Timeline(clock, toggle),
    controls: widget.composite
        ? [
            DropdownButton<int>(
              isExpanded: true,
              value: blend,
              items: [
                for (final (i, name) in blends.indexed)
                  DropdownMenuItem(value: i, child: Text(name)),
              ],
              onChanged: (v) {
                if (v != null) edit(() => blend = v);
              },
            ),
            const Text('Track matte', style: label),
            Options(
              const {0: 'Off', 1: 'Alpha', 2: 'Alpha−', 3: 'Luma', 4: 'Luma−'},
              matte,
              (v) => edit(() => matte = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Cutout mask'),
              value: mask,
              onChanged: (v) => edit(() => mask = v),
            ),
            Dial('Spread', distance, 0, 55, (v) => edit(() => distance = v)),
          ]
        : [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final entry in petals.entries)
                  IconButton(
                    tooltip: entry.key,
                    onPressed: () => setState(() => shade = entry.key),
                    icon: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            for (final c in entry.value) Color(0xff000000 | c),
                          ],
                        ),
                      ),
                      child: entry.key == shade
                          ? const Icon(Icons.check_rounded, color: ink)
                          : null,
                    ),
                  ),
              ],
            ),
            Options(
              const {4: '4 petals', 8: '8', 12: '12', 16: '16', 24: '24'},
              copies,
              (v) => edit(() => copies = v),
            ),
            Dial('Corners', rounding, 0, 16, (v) => edit(() => rounding = v)),
            Dial(
              'Trim',
              trim,
              5,
              100,
              (v) => edit(() => trim = v),
              readout: '${trim.round()}%',
            ),
            const Text('Merge paths', style: label),
            Options(
              const {0: 'Off', 2: 'Add', 3: 'Cut', 4: 'Intersect', 5: 'Xor'},
              merge,
              (v) => edit(() => merge = v),
            ),
          ],
  );
}
