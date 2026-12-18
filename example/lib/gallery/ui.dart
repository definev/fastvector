import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

const ink = Color(0xff1c1b24);
const paper = Color(0xfffaf9f6);
const muted = Color(0xff6b6973);
const line = Color(0xffe9e7e3);
const accent = Color(0xfffe5436);
const purple = Color(0xff5c47d4);
const mint = Color(0xffbcf1d6);
const peach = Color(0xffffcdb9);
const lilac = Color(0xffded6ff);
const sky = Color(0xffc5e4ff);
const yellow = Color(0xffffdf78);
const vector = FastLottieRenderMode.vector();
const radius = BorderRadius.all(Radius.circular(26));
const quick = Duration(milliseconds: 160);
const ease = Cubic(.19, 1, .22, 1);
const heading = TextStyle(
  fontSize: 26,
  fontWeight: FontWeight.w700,
  letterSpacing: -.9,
  height: 1.08,
);
const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
const note = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: muted);

Future<void> openLab(BuildContext context, String title, Widget page) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Back',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              style: heading,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: page),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onEnter,
    this.description,
  });
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onEnter;
  final String? description;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool over = false, down = false, focused = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      label: widget.description,
      child: FocusableActionDetector(
        onShowFocusHighlight: (v) => setState(() => focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        mouseCursor: SystemMouseCursors.click,
        child: MouseRegion(
          onEnter: (_) {
            setState(() => over = true);
            widget.onEnter?.call();
          },
          onExit: (_) => setState(() => over = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => down = true),
            onTapUp: (_) => setState(() => down = false),
            onTapCancel: () => setState(() => down = false),
            child: AnimatedScale(
              scale: reduce
                  ? 1
                  : down
                  ? .97
                  : over
                  ? 1.012
                  : 1,
              duration: quick,
              curve: ease,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: focused ? Border.all(color: purple, width: 3) : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Options<T> extends StatelessWidget {
  const Options(this.choices, this.selected, this.onChanged, {super.key});
  final Map<T, String> choices;
  final T selected;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: const Color(0xffeeedea),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final entry in choices.entries)
          Expanded(
            child: Semantics(
              selected: entry.key == selected,
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: entry.key == selected ? Colors.white : ink,
                  backgroundColor: entry.key == selected
                      ? ink
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  minimumSize: const Size(0, 38),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => onChanged(entry.key),
                child: FittedBox(child: Text(entry.value, style: label)),
              ),
            ),
          ),
      ],
    ),
  );
}

class Studio extends StatelessWidget {
  const Studio({
    super.key,
    required this.stage,
    required this.controls,
    this.bar,
  });
  final Widget stage;
  final List<Widget> controls;
  final Widget? bar;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 760;
      final viewport = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: (bounds.maxHeight * (wide ? .82 : .43)).clamp(
              wide ? 320.0 : 185.0,
              600.0,
            ),
            width: double.infinity,
            child: ClipRRect(borderRadius: radius, child: stage),
          ),
          ?bar,
        ],
      );
      final tools = Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: radius,
          color: Colors.white,
          border: Border.all(color: line),
        ),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: controls,
          ),
        ),
      );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: viewport),
                  const SizedBox(width: 20),
                  SizedBox(width: 344, child: tools),
                ],
              )
            : Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [viewport, tools],
              ),
      );
    },
  );
}

class Dial extends StatelessWidget {
  const Dial(
    this.name,
    this.value,
    this.min,
    this.max,
    this.onChanged, {
    super.key,
    this.readout,
  });
  final String name;
  final String? readout;
  final double value, min, max;
  final ValueChanged<double> onChanged;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(name, style: label),
      Expanded(
        child: Slider(min: min, max: max, value: value, onChanged: onChanged),
      ),
      Text(readout ?? value.toStringAsFixed(1), style: note),
    ],
  );
}

class Timeline extends StatelessWidget {
  const Timeline(
    this.clock,
    this.toggle, {
    super.key,
    this.sliderKey,
    this.trailing,
    this.reverse = false,
  });
  final AnimationController clock;
  final VoidCallback toggle;
  final Key? sliderKey;
  final bool reverse;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: [
        IconButton.filled(
          tooltip: clock.isAnimating ? 'Pause' : 'Play',
          onPressed: toggle,
          icon: Icon(
            clock.isAnimating ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: clock,
            builder: (context, _) => Slider(
              key: sliderKey,
              value: reverse ? 1 - clock.value : clock.value,
              onChanged: (v) {
                if (clock.isAnimating) toggle();
                clock.value = reverse ? 1 - v : v;
              },
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

Widget loading(BuildContext context) =>
    const Center(child: CircularProgressIndicator.adaptive());
Widget failed(BuildContext context, Object error, VoidCallback retry) => Center(
  child: IconButton.filled(
    tooltip: 'Retry · $error',
    onPressed: retry,
    icon: const Icon(Icons.refresh_rounded),
  ),
);

class LoadSample extends StatefulWidget {
  const LoadSample(
    this.path,
    this.builder, {
    super.key,
    this.options = const FastLottieOptions(),
  });
  final String path;
  final FastLottieOptions options;
  final Widget Function(FastLottieComposition) builder;
  @override
  State<LoadSample> createState() => _LoadSampleState();
}

class _LoadSampleState extends State<LoadSample> {
  Future<FastLottieComposition> load() =>
      FastLottieComposition.loadAsset(widget.path, options: widget.options);
  late var future = load();
  @override
  void didUpdateWidget(LoadSample oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path || oldWidget.options != widget.options) {
      future = load();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return loading(context);
      }
      if (snapshot.hasError) {
        return failed(
          context,
          snapshot.error!,
          () => setState(() => future = load()),
        );
      }
      return widget.builder(snapshot.requireData);
    },
  );
}
