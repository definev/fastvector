import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../adapters/svg_engine.dart';
import '../bench_config.dart';

/// S1: Animated 100-Icon Wall — all 100 real-world SVGs visible and smoothly
/// animated every frame (no RepaintBoundary shortcut).
class S1IconWallScenario extends StatefulWidget {
  const S1IconWallScenario({super.key, required this.assets});

  final PreparedEngineAssets assets;

  @override
  State<S1IconWallScenario> createState() => _S1IconWallScenarioState();
}

class _S1IconWallScenarioState extends State<S1IconWallScenario>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = widget.assets.entries;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= constraints.maxHeight ? 10 : 5;
        final rows = (icons.length / cols).ceil();
        final cellW = constraints.maxWidth / cols;
        final cellH = constraints.maxHeight / rows;
        final iconSize = math.min(cellW, cellH) * 0.78;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * math.pi * 2.0;
            return Column(
              children: List<Widget>.generate(rows, (r) {
                return Expanded(
                  child: Row(
                    children: List<Widget>.generate(cols, (c) {
                      final idx = r * cols + c;
                      if (idx >= icons.length) {
                        return const Expanded(child: SizedBox.shrink());
                      }
                      final wave = math.sin(phase + (r * 0.45) + (c * 0.35));
                      final scale = 0.88 + 0.16 * (0.5 + 0.5 * wave);
                      final angle = 0.08 * wave;
                      return Expanded(
                        child: Center(
                          child: Transform.rotate(
                            angle: angle,
                            child: Transform.scale(
                              scale: scale,
                              child: widget.assets.buildWidget(
                                icons[idx],
                                width: iconSize,
                                height: iconSize,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            );
          },
        );
      },
    );
  }
}

/// S2: Infinite Scroll Feed — 240 items in a virtualized GridView.builder
/// continuously scrolling at 700 dp/s (cacheExtent=0 to test real mount/unmount).
class S2ScrollFeedScenario extends StatefulWidget {
  const S2ScrollFeedScenario({super.key, required this.assets});

  final PreparedEngineAssets assets;

  @override
  State<S2ScrollFeedScenario> createState() => _S2ScrollFeedScenarioState();
}

class _S2ScrollFeedScenarioState extends State<S2ScrollFeedScenario>
    with SingleTickerProviderStateMixin {
  static const int _itemCount = 240;
  static const double _speedDpPerSec = 700.0;

  final ScrollController _scroll = ScrollController();
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  double _dir = 1.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    if (dt <= 0 || dt > 0.25 || !_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.maxScrollExtent <= 0) return;
    var next = pos.pixels + _dir * _speedDpPerSec * dt;
    if (next >= pos.maxScrollExtent) {
      next = pos.maxScrollExtent;
      _dir = -1.0;
    } else if (next <= 0) {
      next = 0;
      _dir = 1.0;
    }
    _scroll.jumpTo(next);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = widget.assets.entries;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 700 ? 6 : 4;
        return GridView.builder(
          controller: _scroll,
          cacheExtent: 0,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: _itemCount,
          itemBuilder: (context, index) {
            final entry = icons[index % icons.length];
            return DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF181C24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: widget.assets.buildWidget(entry),
              ),
            );
          },
        );
      },
    );
  }
}

/// S3: Dynamic `currentColor` / Theme Switch Storm — cycles 12 distinct theme
/// colors every 250ms across `stress_particle_chart_512` (2,180 shapes) +
/// 32 multi-path `currentColor` + accent UI icons.
class S3ThemeSwitchScenario extends StatefulWidget {
  const S3ThemeSwitchScenario({
    super.key,
    required this.assets,
    required this.chartEntry,
    required this.themeIcons,
  });

  final PreparedEngineAssets assets;
  final SvgAssetEntry chartEntry;
  final List<SvgAssetEntry> themeIcons;

  @override
  State<S3ThemeSwitchScenario> createState() => _S3ThemeSwitchScenarioState();
}

class _S3ThemeSwitchScenarioState extends State<S3ThemeSwitchScenario>
    with SingleTickerProviderStateMixin {
  static final List<Color> _palette = List<Color>.generate(
    12,
    (i) => HSLColor.fromAHSL(1.0, (i * 31.0) % 360.0, 0.78, 0.58).toColor(),
  );

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // 12 colors × 250ms = 3000ms full cycle.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final step =
            (_controller.value * _palette.length).floor() % _palette.length;
        final color = _palette[step];
        final pulse = 0.97 + 0.03 * math.sin(_controller.value * math.pi * 8);

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 5,
                child: Center(
                  child: Transform.scale(
                    scale: pulse,
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: widget.assets.buildWidget(
                        widget.chartEntry,
                        currentColor: color,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                flex: 4,
                child: LayoutBuilder(
                  builder: (context, c) {
                    const cols = 8;
                    final rows = (widget.themeIcons.length / cols).ceil();
                    final sz =
                        math.min(c.maxWidth / cols, c.maxHeight / rows) * 0.76;
                    return Column(
                      children: List<Widget>.generate(rows, (r) {
                        return Expanded(
                          child: Row(
                            children: List<Widget>.generate(cols, (col) {
                              final idx = r * cols + col;
                              if (idx >= widget.themeIcons.length) {
                                return const Expanded(child: SizedBox.shrink());
                              }
                              return Expanded(
                                child: Center(
                                  child: widget.assets.buildWidget(
                                    widget.themeIcons[idx],
                                    width: sz,
                                    height: sz,
                                    currentColor: color,
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// S4 & S5: Complex Hero Pan & Zoom — cycles through 5 heavy SVGs (2s each)
/// at full viewport with smooth continuous zoom (1.0x ↔ 2.4x) and Lissajous pan.
class PanZoomShowcaseScenario extends StatefulWidget {
  const PanZoomShowcaseScenario({super.key, required this.assets});

  final PreparedEngineAssets assets;

  @override
  State<PanZoomShowcaseScenario> createState() =>
      _PanZoomShowcaseScenarioState();
}

class _PanZoomShowcaseScenarioState extends State<PanZoomShowcaseScenario>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // 5 assets × 2s = 10s cycle matching MEASURE_SEC=10s.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.assets.entries;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side =
            math.min(constraints.maxWidth, constraints.maxHeight) * 0.92;
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final idx = (t * entries.length).floor() % entries.length;
            final localT = (t * entries.length) - idx;
            final angle = localT * math.pi * 2.0;
            final zoom = 1.0 + 1.4 * (0.5 - 0.5 * math.cos(angle));
            final dx = math.sin(angle) * side * 0.16;
            final dy = math.sin(angle * 2.0) * side * 0.10;

            return ClipRect(
              child: Center(
                child: Transform.translate(
                  offset: Offset(dx, dy),
                  child: Transform.scale(
                    scale: zoom,
                    child: SizedBox(
                      width: side,
                      height: side,
                      child: widget.assets.buildWidget(
                        entries[idx],
                        width: side,
                        height: side,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// S6: Cold Launch Storm (TTFF) — mounts 69 cold SVGs (64 icons + 5 stress)
/// simultaneously on screen from raw strings / `.vec` bytes with empty caches
/// and reports exact completion once every loader & placeholder finishes.
class S6ColdLaunchScenario extends StatefulWidget {
  const S6ColdLaunchScenario({
    super.key,
    required this.engine,
    required this.entries,
    required this.onAllLoaded,
  });

  final BenchEngine engine;
  final List<SvgAssetEntry> entries;
  final VoidCallback onAllLoaded;

  @override
  State<S6ColdLaunchScenario> createState() => _S6ColdLaunchScenarioState();
}

class _S6ColdLaunchScenarioState extends State<S6ColdLaunchScenario> {
  int _loadedCount = 0;
  bool _signaled = false;
  bool _checkScheduled = false;

  void _scheduleCheck() {
    if (_signaled || _checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted || _signaled) return;
      if (_loadedCount >= widget.entries.length) {
        _signaled = true;
        widget.onAllLoaded();
      }
    });
  }

  void _onTileReady() {
    _loadedCount++;
    if (_loadedCount >= widget.entries.length) {
      _scheduleCheck();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= constraints.maxHeight ? 10 : 7;
        final rows = (entries.length / cols).ceil();
        return Column(
          children: List<Widget>.generate(rows, (r) {
            return Expanded(
              child: Row(
                children: List<Widget>.generate(cols, (c) {
                  final idx = r * cols + c;
                  if (idx >= entries.length) {
                    return const Expanded(child: SizedBox.shrink());
                  }
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: ColdSvgTile(
                        engine: widget.engine,
                        entry: entries[idx],
                        onReady: _onTileReady,
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        );
      },
    );
  }
}
