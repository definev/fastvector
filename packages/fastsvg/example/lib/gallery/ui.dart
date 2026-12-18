import 'package:material_ui/material_ui.dart';
import 'package:fastsvg/fastsvg.dart';

const orange = Color(0xffff542f);
const ink = Color(0xff19191c);
const paper = Color(0xfffaf9f6);
const lilac = Color(0xffc8b8ff);
const midnight = Color(0xff181627);
const butter = Color(0xffffd575);
const mint = Color(0xffabe1cf);
const vector = FastSvgRenderMode.vector;
const heavy = TextStyle(
  fontSize: 26,
  fontWeight: FontWeight.w700,
  letterSpacing: -.8,
);
const label = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
const mono = TextStyle(fontFamily: 'monospace', fontSize: 12);
const colors = [
  Color(0xff22202a),
  Color(0xffff542f),
  Color(0xffffbf28),
  Color(0xff54bd79),
  Color(0xff395dff),
  Color(0xff9b5cf6),
  Color(0xffff88bf),
  Color(0xfffff9e7),
];

extension CanvasTheme on BuildContext {
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get panel => dark ? const Color(0xff28282d) : const Color(0xffedede9);
  Color get foreground => dark ? paper : ink;
  double get gutter => MediaQuery.sizeOf(this).width < 600 ? 16 : 32;
}

class Frame extends StatelessWidget {
  const Frame(this.child, {super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1264),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.gutter),
        child: child,
      ),
    ),
  );
}

class PageShell extends StatelessWidget {
  const PageShell(this.title, this.body, {this.actions = const [], super.key});
  final String title;
  final Widget body;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: label.copyWith(fontSize: 19)),
      centerTitle: true,
      actions: actions,
      scrolledUnderElevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    ),
    body: SafeArea(child: Frame(body)),
  );
}

void push(BuildContext context, Widget child) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => child));

class Choices extends StatelessWidget {
  const Choices(this.options, this.index, this.select, {super.key});
  final List<String> options;
  final int index;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    alignment: WrapAlignment.center,
    children: [
      for (var i = 0; i < options.length; i++)
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            minimumSize: const Size(0, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: i == index
                ? Theme.of(context).scaffoldBackgroundColor
                : context.foreground,
            backgroundColor: i == index ? context.foreground : context.panel,
          ),
          onPressed: () => select(i),
          child: Text(options[i], style: label),
        ),
    ],
  );
}

class Swatches extends StatelessWidget {
  const Swatches(this.value, this.select, {super.key});
  final Color value;
  final ValueChanged<Color> select;
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      for (final color in colors)
        Semantics(
          selected: value == color,
          child: IconButton(
            tooltip: '#${color.toARGB32().toRadixString(16).substring(2)}',
            onPressed: () => select(color),
            constraints: const BoxConstraints.tightFor(width: 39, height: 43),
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
            ),
            icon: Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
              child: value == color
                  ? Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: color.computeLuminance() < .28
                          ? Colors.white
                          : ink,
                    )
                  : null,
            ),
          ),
        ),
    ],
  );
}

class Dial extends StatelessWidget {
  const Dial(
    this.name,
    this.value,
    this.min,
    this.max,
    this.update, {
    super.key,
    this.suffix = '',
    this.steps,
  });
  final String name, suffix;
  final double value, min, max;
  final ValueChanged<double> update;
  final int? steps;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 460),
    child: Row(
      children: [
        Text(name, style: label),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: steps,
            onChanged: update,
          ),
        ),
        Text(
          '${value.toStringAsFixed(steps != null ? 0 : 1)}$suffix',
          style: mono,
        ),
      ],
    ),
  );
}

// Scroll as a unit on very short screens or when the keyboard is open.
class Studio extends StatelessWidget {
  const Studio(
    this.canvas,
    this.controls, {
    super.key,
    this.background = midnight,
    this.minAspect = .85,
  });
  final Widget canvas;
  final List<Widget> controls;
  final Color background;
  final double minAspect;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      return SingleChildScrollView(
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: background,
                child: SizedBox(
                  width: c.maxWidth,
                  height: (c.maxHeight - 220)
                      .clamp(245, 620)
                      .clamp(0, c.maxWidth / minAspect)
                      .toDouble(),
                  child: canvas,
                ),
              ),
            ),
            const SizedBox(height: 18),
            for (final control in controls)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: control,
              ),
            const SizedBox(height: 10),
          ],
        ),
      );
    },
  );
}

class ArtButton extends StatefulWidget {
  const ArtButton({
    required this.child,
    required this.onTap,
    required this.name,
    super.key,
  });
  final Widget child;
  final VoidCallback onTap;
  final String name;
  @override
  State<ArtButton> createState() => _ArtButtonState();
}

class _ArtButtonState extends State<ArtButton> {
  bool hover = false;
  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.name,
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTap,
        onHover: (v) => setState(() => hover = v),
        child: AnimatedScale(
          scale: hover ? 0.98 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    ),
  );
}
