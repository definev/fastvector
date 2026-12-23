import 'dart:async';
import 'dart:math' as math;

import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Ready-made spring descriptions for [AnimatedFastSvgMorph] transitions.
abstract final class FastSvgMorphSprings {
  /// A critically damped transition without overshoot.
  static const smooth = SpringDescription(mass: 1, stiffness: 170, damping: 26);

  /// A fast, crisp transition with subtle overshoot.
  static const snappy = SpringDescription(mass: 1, stiffness: 420, damping: 30);

  /// A lively transition with visible overshoot.
  static const bouncy = SpringDescription(mass: 1, stiffness: 420, damping: 18);
}

/// Controlled SVG morph widget driven by any [Animation<double>] [progress]
/// (e.g., gestures, scroll position, or an explicit `AnimationController`).
///
/// Repaints directly on every [progress] tick without rebuilding the widget
/// tree or allocating intermediate geometry buffers.
class FastSvgMorph extends StatefulWidget {
  /// Morphs between two precompiled [FastSvgScene]s.
  const FastSvgMorph.scenes({
    super.key,
    required FastSvgScene this.from,
    required FastSvgScene this.to,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : _fromString = null,
       _toString = null,
       plan = null,
       compileOptions = const SvgCompileOptions();

  /// Parses two SVG XML strings and morphs between them.
  const FastSvgMorph.strings({
    super.key,
    required String from,
    required String to,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : from = null,
       to = null,
       _fromString = from,
       _toString = to,
       plan = null;

  /// Morphs using a caller-owned, precomputed [FastSvgMorphPlan].
  const FastSvgMorph.plan({
    super.key,
    required FastSvgMorphPlan this.plan,
    required this.progress,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.strokeWidthScale = 1.0,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : from = null,
       to = null,
       _fromString = null,
       _toString = null,
       pointCount = null,
       compileOptions = const SvgCompileOptions();

  final FastSvgScene? from;
  final FastSvgScene? to;
  final String? _fromString;
  final String? _toString;
  final FastSvgMorphPlan? plan;

  /// Normalized animation progress (`0.0` = `from`, `1.0` = `to`).
  /// Values outside `[0, 1]` are clamped to `[0, 1]` for controlled morphs.
  final Animation<double> progress;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool matchTextDirection;
  final Color? currentColor;
  final Color? tint;
  final Map<String, Color>? tokens;
  final double strokeWidthScale;
  final int? pointCount;
  final SvgCompileOptions compileOptions;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  @override
  State<FastSvgMorph> createState() => _FastSvgMorphState();
}

final class _FastSvgMorphState extends State<FastSvgMorph> {
  late FastSvgMorphPlan _plan;
  late FastSvgMorphScratch _scratch;

  @override
  void initState() {
    super.initState();
    _rebuildPlan();
  }

  @override
  void didUpdateWidget(FastSvgMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        !identical(widget.plan, oldWidget.plan) ||
        !identical(widget.from, oldWidget.from) ||
        !identical(widget.to, oldWidget.to) ||
        widget._fromString != oldWidget._fromString ||
        widget._toString != oldWidget._toString ||
        widget.pointCount != oldWidget.pointCount ||
        widget.compileOptions != oldWidget.compileOptions;
    if (changed) {
      _rebuildPlan();
    }
  }

  void _rebuildPlan() {
    if (widget.plan case final explicit?) {
      _plan = explicit;
    } else if (widget.from != null && widget.to != null) {
      _plan = FastSvgMorphPlan(
        from: widget.from!,
        to: widget.to!,
        pointCount: widget.pointCount,
      );
    } else {
      _plan = FastSvgMorphPlan.fromStrings(
        widget._fromString!,
        widget._toString!,
        options: widget.compileOptions,
        pointCount: widget.pointCount,
      );
    }
    _scratch = _plan.createScratch();
  }

  @override
  Widget build(BuildContext context) {
    return _buildMorphCanvas(
      context: context,
      plan: _plan,
      scratch: _scratch,
      settledScene: null,
      animation: widget.progress,
      clampProgress: true,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      matchTextDirection: widget.matchTextDirection,
      currentColor: widget.currentColor,
      tint: widget.tint,
      tokens: widget.tokens,
      strokeWidthScale: widget.strokeWidthScale,
      semanticsLabel: widget.semanticsLabel ?? _plan.toScene.semanticsLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}

/// Implicitly animated, interruptible, spring-driven SVG morph widget.
///
/// Whenever the target SVG changes, [AnimatedFastSvgMorph] morphs smoothly from
/// whatever shape and colors are currently on screen—even when interrupted
/// mid-transition—preserving spring velocity across retargets and settling back
/// onto the exact vector [FastSvgScene] at rest.
class AnimatedFastSvgMorph extends StatefulWidget {
  /// Displays [scene] and morphs smoothly whenever [scene] changes.
  const AnimatedFastSvgMorph.scene(
    FastSvgScene this.scene, {
    super.key,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : _sourceString = null,
       compileOptions = const SvgCompileOptions();

  /// Parses [source] and morphs smoothly whenever [source] changes.
  const AnimatedFastSvgMorph.string(
    String source, {
    super.key,
    this.spring = FastSvgMorphSprings.snappy,
    this.onEnd,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
    this.currentColor,
    this.tint,
    this.tokens,
    this.strokeWidthScale = 1.0,
    this.pointCount,
    this.compileOptions = const SvgCompileOptions(),
    this.semanticsLabel,
    this.excludeFromSemantics = false,
  }) : scene = null,
       _sourceString = source;

  final FastSvgScene? scene;
  final String? _sourceString;

  /// Physics spring driving transitions (defaults to [FastSvgMorphSprings.snappy]).
  final SpringDescription spring;

  /// Invoked when the spring settles on the target scene.
  final VoidCallback? onEnd;

  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool matchTextDirection;
  final Color? currentColor;
  final Color? tint;
  final Map<String, Color>? tokens;
  final double strokeWidthScale;
  final int? pointCount;
  final SvgCompileOptions compileOptions;
  final String? semanticsLabel;
  final bool excludeFromSemantics;

  @override
  State<AnimatedFastSvgMorph> createState() => _AnimatedFastSvgMorphState();
}

final class _AnimatedFastSvgMorphState extends State<AnimatedFastSvgMorph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1.0,
  );

  late FastSvgScene _settledScene;
  FastSvgMorphPlan? _plan;
  FastSvgMorphScratch? _scratch;
  var _transitioning = false;
  var _disableAnimations = false;
  var _devicePixelRatio = 1.0;
  var _generation = 0;

  FastSvgScene _resolveScene(AnimatedFastSvgMorph w) {
    if (w.scene case final explicit?) return explicit;
    return FastSvgDocument.parse(w._sourceString!, options: w.compileOptions);
  }

  @override
  void initState() {
    super.initState();
    _settledScene = _resolveScene(widget);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    final disable = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _disableAnimations = disable;
    if (disable && _transitioning) {
      _settle(_plan?.toScene ?? _settledScene);
    }
  }

  @override
  void didUpdateWidget(AnimatedFastSvgMorph oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sourceChanged =
        !identical(widget.scene, oldWidget.scene) ||
        widget._sourceString != oldWidget._sourceString ||
        widget.compileOptions != oldWidget.compileOptions;
    if (!sourceChanged) return;

    final nextScene = _resolveScene(widget);
    if (identical(nextScene, _settledScene) && !_transitioning) return;
    _retarget(nextScene, oldWidget);
  }

  @override
  void dispose() {
    _generation++;
    _controller.dispose();
    super.dispose();
  }

  void _settle(FastSvgScene target) {
    _generation++;
    _controller
      ..stop()
      ..value = 1.0;
    _plan = null;
    _scratch = null;
    _transitioning = false;
    _settledScene = target;
  }

  void _retarget(FastSvgScene nextScene, AnimatedFastSvgMorph oldWidget) {
    if (_disableAnimations || !_isValidSpring(widget.spring)) {
      _settle(nextScene);
      return;
    }

    final gen = ++_generation;
    final velocity = _transitioning && _controller.isAnimating
        ? _controller.velocity
        : 0.0;

    final FastSvgMorphPlan nextPlan;
    if (_transitioning && _plan != null) {
      final previous = oldWidget;
      final color =
          previous.currentColor ??
          (_plan!.usesCurrentColor ? IconTheme.of(context).color : null);
      final snap = _plan!.snapshot(
        _controller.value,
        context: FastSvgDrawContext(
          currentColor: color == null ? null : Color32(color.toARGB32()),
          tokens: _convertTokens(previous.tokens),
        ),
      );
      nextPlan = FastSvgMorphPlan.fromSnapshot(
        snap,
        nextScene,
        pointCount: widget.pointCount,
      );
    } else {
      nextPlan = FastSvgMorphPlan(
        from: _settledScene,
        to: nextScene,
        pointCount: widget.pointCount,
      );
    }

    _plan = nextPlan;
    _scratch = nextPlan.createScratch();
    _transitioning = true;
    _controller.value = 0.0;

    final dim = math.max(
      widget.width ?? nextScene.width,
      widget.height ?? nextScene.height,
    );
    final distanceTolerance = _endpointDistanceTolerance(
      dim,
      _devicePixelRatio,
    );
    final simulation = SpringSimulation(
      widget.spring,
      0.0,
      1.0,
      velocity.clamp(-14.0, 14.0).toDouble(),
      snapToEnd: true,
      tolerance: Tolerance(distance: distanceTolerance),
    );

    unawaited(_runSpring(simulation, nextScene, gen));
  }

  Future<void> _runSpring(
    SpringSimulation simulation,
    FastSvgScene target,
    int gen,
  ) async {
    try {
      await _controller.animateWith(simulation).orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || gen != _generation) return;
    setState(() {
      _settle(target);
    });
    widget.onEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    final activePlan = _plan;
    return _buildMorphCanvas(
      context: context,
      plan: activePlan,
      scratch: _scratch,
      settledScene: activePlan == null ? _settledScene : null,
      animation: _controller,
      clampProgress: false,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      alignment: widget.alignment,
      matchTextDirection: widget.matchTextDirection,
      currentColor: widget.currentColor,
      tint: widget.tint,
      tokens: widget.tokens,
      strokeWidthScale: widget.strokeWidthScale,
      semanticsLabel:
          widget.semanticsLabel ??
          activePlan?.toScene.semanticsLabel ??
          _settledScene.semanticsLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
    );
  }
}

bool _isValidSpring(SpringDescription spring) =>
    spring.mass.isFinite &&
    spring.mass > 0 &&
    spring.stiffness.isFinite &&
    spring.stiffness > 0 &&
    spring.damping.isFinite &&
    spring.damping >= 0;

double _endpointDistanceTolerance(double size, double dpr) {
  final pixels = math.max(1.0, size * dpr);
  return (0.25 / pixels).clamp(1e-4, 1e-2).toDouble();
}

Map<String, Color32> _convertTokens(Map<String, Color>? raw) {
  if (raw == null || raw.isEmpty) return const {};
  return {
    for (final e in raw.entries)
      (e.key.startsWith('--') ? e.key : '--${e.key}'): Color32(
        e.value.toARGB32(),
      ),
  };
}

Widget _buildMorphCanvas({
  required BuildContext context,
  required FastSvgMorphPlan? plan,
  required FastSvgMorphScratch? scratch,
  required FastSvgScene? settledScene,
  required Animation<double> animation,
  required bool clampProgress,
  required double? width,
  required double? height,
  required BoxFit fit,
  required AlignmentGeometry alignment,
  required bool matchTextDirection,
  required Color? currentColor,
  required Color? tint,
  required Map<String, Color>? tokens,
  required double strokeWidthScale,
  required String? semanticsLabel,
  required bool excludeFromSemantics,
}) {
  final usesCurrentColor =
      plan?.usesCurrentColor ?? settledScene?.usesCurrentColor ?? false;
  Color32? currentColor32;
  if (currentColor != null) {
    currentColor32 = Color32(currentColor.toARGB32());
  } else if (usesCurrentColor) {
    final inherited = IconTheme.of(context).color;
    if (inherited != null) {
      currentColor32 = Color32(inherited.toARGB32());
    }
  }

  final drawContext = FastSvgDrawContext(
    currentColor: currentColor32,
    tint: tint == null ? null : Color32(tint.toARGB32()),
    tokens: _convertTokens(tokens),
    strokeWidthScale: strokeWidthScale,
  );

  final TextDirection? textDirection =
      matchTextDirection || alignment is! Alignment
      ? Directionality.maybeOf(context)
      : null;
  final resolvedAlignment = alignment is Alignment
      ? alignment
      : alignment.resolve(textDirection);
  final flipHorizontal =
      matchTextDirection && textDirection == TextDirection.rtl;

  final intrinsicW = width ?? plan?.toWidth ?? settledScene?.width ?? 24.0;
  final intrinsicH = height ?? plan?.toHeight ?? settledScene?.height ?? 24.0;

  Widget child = CustomPaint(
    size: Size(intrinsicW, intrinsicH),
    painter: _FastSvgMorphPainter(
      plan: plan,
      scratch: scratch,
      settledScene: settledScene,
      animation: animation,
      clampProgress: clampProgress,
      fit: fit,
      alignment: resolvedAlignment,
      flipHorizontal: flipHorizontal,
      drawContext: drawContext,
    ),
  );

  if (width != null || height != null) {
    child = SizedBox(width: width, height: height, child: child);
  }

  if (!excludeFromSemantics &&
      semanticsLabel != null &&
      semanticsLabel.isNotEmpty) {
    child = Semantics(label: semanticsLabel, image: true, child: child);
  }

  return child;
}

final class _FastSvgMorphPainter extends CustomPainter {
  _FastSvgMorphPainter({
    required this.plan,
    required this.scratch,
    required this.settledScene,
    required this.animation,
    required this.clampProgress,
    required this.fit,
    required this.alignment,
    required this.flipHorizontal,
    required this.drawContext,
  }) : super(repaint: plan != null ? animation : null);

  final FastSvgMorphPlan? plan;
  final FastSvgMorphScratch? scratch;
  final FastSvgScene? settledScene;
  final Animation<double> animation;
  final bool clampProgress;
  final BoxFit fit;
  final Alignment alignment;
  final bool flipHorizontal;
  final FastSvgDrawContext drawContext;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final activePlan = plan;
    final double srcW;
    final double srcH;
    final double t;
    if (activePlan != null) {
      t = clampProgress
          ? animation.value.clamp(0.0, 1.0).toDouble()
          : animation.value;
      srcW = activePlan.widthAt(t);
      srcH = activePlan.heightAt(t);
    } else if (settledScene case final scene?) {
      t = 1.0;
      srcW = scene.width;
      srcH = scene.height;
    } else {
      return;
    }
    if (srcW <= 0 || srcH <= 0) return;

    final fitted = applyBoxFit(fit, Size(srcW, srcH), size);
    final dstRect = alignment.inscribe(fitted.destination, Offset.zero & size);
    if (dstRect.isEmpty) return;

    final viewport = Rect2D.fromLTRB(
      dstRect.left,
      dstRect.top,
      dstRect.right,
      dstRect.bottom,
    );

    if (flipHorizontal) {
      canvas
        ..save()
        ..translate(dstRect.left + dstRect.right, 0)
        ..scale(-1, 1);
    }

    final vectorCanvas = FlutterVectorCanvas(canvas);
    if (activePlan != null) {
      activePlan.draw(
        vectorCanvas,
        t,
        viewport: viewport,
        context: drawContext,
        scratch: scratch,
      );
    } else if (settledScene case final scene?) {
      scene.draw(vectorCanvas, viewport: viewport, context: drawContext);
    }

    if (flipHorizontal) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FastSvgMorphPainter old) =>
      !identical(old.plan, plan) ||
      !identical(old.settledScene, settledScene) ||
      old.animation != animation ||
      old.clampProgress != clampProgress ||
      old.fit != fit ||
      old.alignment != alignment ||
      old.flipHorizontal != flipHorizontal ||
      old.drawContext.currentColor != drawContext.currentColor ||
      old.drawContext.tint != drawContext.tint ||
      old.drawContext.strokeWidthScale != drawContext.strokeWidthScale ||
      !mapEquals(old.drawContext.tokens, drawContext.tokens);
}
