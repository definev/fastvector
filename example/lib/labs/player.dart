import 'dart:async';
import 'dart:math' as math;

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/sample_catalog.dart';

// Extend the sky and soil through the transparent margins of the film.
const fieldBackdrop = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xfffce5c5),
      Color(0xfffce5c5),
      Color(0xff503326),
      Color(0xff503326),
    ],
    stops: [0, .5, .51, 1],
  ),
);

class PlayerLab extends StatefulWidget {
  const PlayerLab({super.key, this.initial});
  final SampleAnimation? initial;
  @override
  State<PlayerLab> createState() => _PlayerLabState();
}

class _PlayerLabState extends State<PlayerLab> {
  late SampleAnimation sample = widget.initial ?? timelineSamples.first;
  final pictures = FastLottiePictureCache();
  final raster = FastLottieRasterCache();
  @override
  void dispose() {
    pictures.dispose();
    raster.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LoadSample(
    sample.assetPath,
    (comp) => _Player(
      key: ValueKey(sample.id),
      landscape: sample.id == 'tractor',
      comp: comp,
      pictures: pictures,
      raster: raster,
      picker: DropdownButtonHideUnderline(
        child: DropdownButton<SampleAnimation>(
          isExpanded: true,
          value: sample,
          items: [
            for (final item in {
              sample,
              ?widget.initial,
              ...timelineSamples,
              ...sampleAnimations.where(
                (s) => s.category == SampleCategory.showcase,
              ),
            })
              DropdownMenuItem(
                value: item,
                child: Text(item.title, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            if (v != null) setState(() => sample = v);
          },
        ),
      ),
    ),
  );
}

class _Player extends StatefulWidget {
  const _Player({
    super.key,
    required this.comp,
    required this.landscape,
    required this.picker,
    required this.pictures,
    required this.raster,
  });
  final FastLottieComposition comp;
  final bool landscape;
  final Widget picker;
  final FastLottiePictureCache pictures;
  final FastLottieRasterCache raster;
  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> with SingleTickerProviderStateMixin {
  late final comp = widget.comp;
  late final clock = AnimationController(vsync: this, duration: comp.duration);
  double speed = 1, zoom = 1, split = .5;
  int mode = 0;
  bool smooth = false, backward = false, once = false;
  BoxFit fit = BoxFit.contain;
  late final reverse = ReverseAnimation(clock);
  Animation<double> get progress => backward ? reverse : clock;
  @override
  void initState() {
    super.initState();
    clock.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          !comp.isStatic &&
          !MediaQuery.disableAnimationsOf(context)) {
        toggle();
      }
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
      once = false;
      unawaited(clock.repeat());
    }
  });
  int get frame => math.min(
    comp.frameCount - 1,
    (progress.value * (comp.endFrame - comp.startFrame) + 1e-7).floor(),
  );
  void step(int delta) => setState(() {
    final value =
        ((frame + delta) % comp.frameCount) / (comp.endFrame - comp.startFrame);
    clock.value = backward ? 1 - value : value;
  });
  @override
  Widget build(BuildContext context) {
    Widget view(FastLottieRenderMode mode) => FastLottie(
      composition: comp,
      controller: progress,
      mode: mode,
      fit: fit,
    );
    final direct = view(
      FastLottieRenderMode.vector(
        pictureCache: widget.pictures,
        useFrameRate: !smooth,
      ),
    );
    final shared = view(
      FastLottieRenderMode.raster(
        cache: widget.raster,
        resolutionScale: .5,
        maximumFrameRate: 24,
      ),
    );
    // Tractor includes transparent margins in its original 400 × 310 frame.
    final framing = widget.landscape ? 1.26 : .75;
    final background = widget.landscape
        ? fieldBackdrop
        : const BoxDecoration(color: mint);
    Widget magnify(Widget child) => Transform.scale(
      scale: zoom,
      child: FractionallySizedBox(
        widthFactor: framing,
        heightFactor: framing,
        child: child,
      ),
    );
    return Studio(
      stage: DecoratedBox(
        decoration: background,
        child: LayoutBuilder(
          builder: (context, bounds) {
            if (mode == 3) {
              return _Prepared(
                key: ValueKey((
                  bounds.biggest,
                  MediaQuery.devicePixelRatioOf(context),
                )),
                comp: comp,
                clock: progress,
                side: bounds.biggest.shortestSide * framing,
                zoom: zoom,
              );
            }
            if (mode != 2) return magnify(mode == 0 ? direct : shared);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (d) => setState(
                () => split = (d.localPosition.dx / bounds.maxWidth).clamp(
                  .03,
                  .97,
                ),
              ),
              child: MouseRegion(
                cursor: SystemMouseCursors.resizeColumn,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    magnify(direct),
                    ClipRect(
                      clipper: _Reveal(split),
                      child: DecoratedBox(
                        decoration: background,
                        child: magnify(shared),
                      ),
                    ),
                    Positioned(
                      left: bounds.maxWidth * split - 1,
                      top: 0,
                      bottom: 0,
                      width: 2,
                      child: const ColoredBox(color: ink),
                    ),
                    Positioned(
                      left: bounds.maxWidth * split - 16,
                      top: bounds.maxHeight / 2 - 16,
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundColor: ink,
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 14,
                      top: 12,
                      child: Text('Raster', style: label),
                    ),
                    const Positioned(
                      right: 14,
                      top: 12,
                      child: Text('Vector', style: label),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bar: comp.isStatic
          ? null
          : Timeline(
              clock,
              toggle,
              reverse: backward,
              trailing: AnimatedBuilder(
                animation: clock,
                builder: (context, _) =>
                    Text('${frame + 1} / ${comp.frameCount}', style: note),
              ),
            ),
      controls: [
        widget.picker,
        Options(
          const {0: 'Vector', 1: 'Raster', 2: 'Split', 3: 'Baked'},
          mode,
          (v) => setState(() => mode = v),
        ),
        if (!comp.isStatic) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: 'Previous frame',
                onPressed: () => step(-1),
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              IconButton(
                tooltip: 'Play once',
                onPressed: () => setState(() {
                  once = true;
                  unawaited(clock.forward(from: 0));
                }),
                icon: const Icon(Icons.play_circle_outline_rounded),
              ),
              IconButton(
                tooltip: 'Reverse playback',
                isSelected: backward,
                icon: const Icon(Icons.fast_rewind_rounded),
                onPressed: () => setState(() {
                  final playing = clock.isAnimating;
                  backward = !backward;
                  clock.value = 1 - clock.value;
                  if (playing) {
                    once = false;
                    unawaited(clock.repeat());
                  }
                }),
              ),
              IconButton(
                tooltip: 'Next frame',
                onPressed: () => step(1),
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ],
          ),
          Options(
            {.25: '¼×', .5: '½×', 1.0: '1×', 2.0: '2×'},
            speed,
            (v) => setState(() {
              speed = v;
              clock.duration = Duration(
                microseconds: math.max(
                  1,
                  (comp.duration.inMicroseconds / v).round(),
                ),
              );
              if (clock.isAnimating) {
                unawaited(once ? clock.forward() : clock.repeat());
              }
            }),
          ),
        ],
        Dial(
          'Zoom',
          zoom,
          1,
          5,
          (v) => setState(() => zoom = v),
          readout: '${zoom.toStringAsFixed(1)}×',
        ),
        if (!comp.isStatic && (mode == 0 || mode == 2))
          Options(
            {false: '${comp.frameRate.round()} fps', true: 'Subframes'},
            smooth,
            (v) => setState(() => smooth = v),
          ),
        if (mode != 3)
          Options(
            const {
              BoxFit.contain: 'Contain',
              BoxFit.cover: 'Cover',
              BoxFit.fill: 'Fill',
            },
            fit,
            (v) => setState(() => fit = v),
          ),
        if (comp.isStatic) const Text('Static', style: note),
        if (mode == 1 || mode == 2)
          const Text('Raster · ½ resolution · 24 fps cap', style: note),
      ],
    );
  }
}

class _Reveal extends CustomClipper<Rect> {
  const _Reveal(this.fraction);
  final double fraction;
  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);
  @override
  bool shouldReclip(_Reveal oldClipper) => oldClipper.fraction != fraction;
}

class _Prepared extends StatefulWidget {
  const _Prepared({
    super.key,
    required this.comp,
    required this.clock,
    required this.side,
    required this.zoom,
  });
  final FastLottieComposition comp;
  final Animation<double> clock;
  final double side, zoom;
  @override
  State<_Prepared> createState() => _PreparedState();
}

class _PreparedState extends State<_Prepared> {
  late final player = FastLottiePlayer(widget.comp);
  Future<void>? task;
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    task ??= player.prepareRaster(
      width: widget.side,
      height: widget.side,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      maximumBytes: 16 * 1024 * 1024,
      fitBudget: true,
    );
    return FutureBuilder(
      future: task,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return failed(
            context,
            snapshot.error!,
            () => setState(() => task = null),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return loading(context);
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Transform.scale(
                scale: widget.zoom,
                child: FastLottieView(
                  player: player,
                  progress: widget.clock,
                  width: widget.side,
                  height: widget.side,
                ),
              ),
            ),
            Positioned(
              left: 16,
              top: 12,
              child: Text(formatBytes(player.rasterBytes), style: note),
            ),
          ],
        );
      },
    );
  }
}
