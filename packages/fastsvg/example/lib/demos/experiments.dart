import 'package:fastsvg/fastsvg.dart';
import 'package:fastvector/fastvector.dart';
import 'package:material_ui/material_ui.dart';

import '../data/prints.dart';
import '../gallery/ui.dart';
import 'editor.dart';

enum Experiment {
  silk('Filters', midnight),
  print('Patterns', Color(0xffffbabb)),
  orbits('Blend modes', Color(0xfffff1d0)),
  lines('Strokes & markers', midnight);

  const Experiment(this.title, this.background);
  final String title;
  final Color background;
  String sample() => switch (this) {
    silk => ribbon(twist: .35),
    print => textile(1, .88, 0, 0),
    orbits => planets(42, 0),
    lines => trails(16, 0, 0),
  };
}

class Effects extends StatefulWidget {
  const Effects(this.demo, {super.key});
  final Experiment demo;
  @override
  State<Effects> createState() => _EffectsState();
}

class _EffectsState extends State<Effects> {
  double amount = .35,
      size = .88,
      rotation = 0,
      dash = 16,
      offset = 0,
      overlap = 42;
  int mode = 0, shape = 1, loops = 3;
  void pick(int v) => setState(() => mode = v);
  @override
  Widget build(BuildContext context) {
    final experiment = widget.demo;
    final (xml, controls) = switch (experiment) {
      Experiment.silk => (
        ribbon(twist: amount, effect: mode, loops: loops),
        [
          Choices(const ['Original', 'Blur', 'Shadow', 'Hue'], mode, pick),
          Dial('Twist', amount, 0, 1, (v) => setState(() => amount = v)),
          Dial(
            'Loops',
            loops.toDouble(),
            1,
            9,
            (v) => setState(() => loops = v.round()),
            steps: 8,
          ),
        ],
      ),
      Experiment.print => (
        textile(shape, size, rotation, mode),
        [
          Choices(
            const ['Quarter', 'Bloom', 'Fold'],
            shape,
            (v) => setState(() => shape = v),
          ),
          Choices(const ['Tile', 'Clip', 'Mask'], mode, pick),
          Dial(
            'Scale',
            size,
            .4,
            2,
            (v) => setState(() => size = v),
            suffix: '×',
          ),
          Dial(
            'Angle',
            rotation,
            0,
            180,
            (v) => setState(() => rotation = v),
            steps: 180,
            suffix: '°',
          ),
        ],
      ),
      Experiment.orbits => (
        planets(overlap, mode),
        [
          Choices(
            const ['Multiply', 'Screen', 'Difference', 'Normal'],
            mode,
            pick,
          ),
          Dial('Distance', overlap, 0, 88, (v) => setState(() => overlap = v)),
        ],
      ),
      Experiment.lines => (
        trails(dash, offset, mode),
        [
          Choices(const ['Round', 'Square', 'Butt'], mode, pick),
          Dial('Dash', dash, 1, 60, (v) => setState(() => dash = v)),
          Dial('Offset', offset, -80, 80, (v) => setState(() => offset = v)),
        ],
      ),
    };
    return PageShell(
      experiment.title,
      Studio(
        FastSvg.string(xml, renderMode: vector),
        controls,
        background: experiment.background,
      ),
      actions: [EditButton(xml)],
    );
  }
}

class ColorBook extends StatefulWidget {
  const ColorBook({super.key});
  @override
  State<ColorBook> createState() => _ColorBookState();
}

class _ColorBookState extends State<ColorBook> {
  final ctrl = FastSvgController();
  Color paint = colors[1];
  bool all = false;
  final history = <({String key, bool group, FastSvgNodeOverride? before})>[];
  void fill(FastSvgHitResult hit) {
    final group = all && hit.classes.isNotEmpty;
    final key = group ? hit.classes.first : hit.nodeId;
    if (key == null) return;
    history.add((
      group: group,
      key: key,
      before: (group ? ctrl.classOverrides : ctrl.idOverrides)[key],
    ));
    final update = FastSvgNodeOverride(fill: Color32(paint.toARGB32()));
    if (group) {
      ctrl.setClassOverride(key, update);
    } else {
      ctrl.setIdOverride(key, update);
    }
    setState(() {});
  }

  void undo() {
    final change = history.removeLast();
    final before = change.before;
    if (change.group) {
      if (before == null) {
        ctrl.removeClassOverride(change.key);
      } else {
        ctrl.setClassOverride(change.key, before);
      }
    } else {
      if (before == null) {
        ctrl.removeIdOverride(change.key);
      } else {
        ctrl.setIdOverride(change.key, before);
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageShell(
    'Tap to paint',
    Studio(
      MouseRegion(
        cursor: SystemMouseCursors.precise,
        child: FastSvg.string(
          flower,
          controller: ctrl,
          renderMode: vector,
          onTapNode: fill,
          semanticsLabel: 'Paint the flower',
        ),
      ),
      [
        Swatches(paint, (v) => setState(() => paint = v)),
        Choices(
          const ['#id', '.class'],
          all ? 1 : 0,
          (v) => setState(() => all = v == 1),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Undo',
              onPressed: history.isEmpty ? null : undo,
              icon: const Icon(Icons.undo_rounded),
            ),
            Text(
              history.isEmpty
                  ? 'Tap a petal'
                  : '${history.last.group ? "." : "#"}${history.last.key}',
              style: mono,
            ),
            IconButton(
              tooltip: 'Reset',
              onPressed: history.isEmpty
                  ? null
                  : () {
                      ctrl.clear();
                      setState(history.clear);
                    },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ],
      background: lilac,
    ),
    actions: [EditButton(flower)],
  );
}
