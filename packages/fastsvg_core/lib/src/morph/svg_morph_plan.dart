import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import '../compiler.dart';
import '../diagnostics.dart';
import '../effects.dart';
import '../runtime_style.dart';
import '../scene.dart';
import '../value_parsers.dart';
import 'morph_contour.dart';
import 'morph_plan.dart';
import 'morph_resample.dart';

const _minVisibleOpacity = 1.0 / 255.0;

final class _MorphGradientStop {
  const _MorphGradientStop({
    required this.offset,
    required this.paint,
    required this.opacity,
  });

  final double offset;
  final _MorphPaint paint;
  final double opacity;
}

/// Normalized linear or radial gradient preserved across morph frames so
/// gradients interpolate smoothly instead of flattening to a single solid color.
final class _MorphGradient {
  const _MorphGradient({
    required this.isRadial,
    required this.units,
    required this.tileMode,
    required this.stops,
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.cx,
    required this.cy,
    required this.r,
    required this.fx,
    required this.fy,
    required this.fr,
    this.transform,
  });

  final bool isRadial;
  final SvgUnits units;
  final TileMode2D tileMode;
  final List<_MorphGradientStop> stops;
  final double x1, y1, x2, y2;
  final double cx, cy, r;
  final double fx, fy, fr;
  final Affine2D? transform;

  bool get usesCurrentColor => stops.any((s) => s.paint.usesCurrentColor);

  Color32 evaluateAt(
    double offset,
    FastSvgDrawContext context,
    Color32 defaultCurrentColor,
  ) {
    if (stops.isEmpty) return const Color32(0x00000000);
    Color32 resolveStop(_MorphGradientStop s) {
      final base =
          s.paint.resolve(context, defaultCurrentColor) ?? defaultCurrentColor;
      return _multiplyAlpha(base, s.opacity);
    }

    if (offset <= stops.first.offset) return resolveStop(stops.first);
    if (offset >= stops.last.offset) return resolveStop(stops.last);
    for (var i = 0; i + 1 < stops.length; i++) {
      final a = stops[i];
      final b = stops[i + 1];
      if (offset <= b.offset) {
        final span = b.offset - a.offset;
        if (span <= 1e-9) return resolveStop(b);
        final localT = ((offset - a.offset) / span).clamp(0.0, 1.0);
        return _lerpColor32(resolveStop(a), resolveStop(b), localT);
      }
    }
    return resolveStop(stops.last);
  }
}

/// Resolved solid/token/`currentColor`/gradient paint descriptor for a morph
/// layer.
final class _MorphPaint {
  const _MorphPaint({
    this.color,
    this.usesCurrentColor = false,
    this.tokenName,
    this.fallbackColor,
    this.gradient,
  });

  static const none = _MorphPaint();

  /// Base concrete color when not overridden by `currentColor` or CSS token.
  final Color32? color;

  /// Whether this paint tracks `context.currentColor` at draw time.
  final bool usesCurrentColor;

  /// Optional CSS custom property token name (`--...`) for runtime override.
  final String? tokenName;

  /// Fallback color if [tokenName] is absent from `context.tokens`.
  final Color32? fallbackColor;

  /// Optional normalized gradient paint server.
  final _MorphGradient? gradient;

  bool get isVisible =>
      gradient != null ||
      color != null ||
      usesCurrentColor ||
      tokenName != null ||
      fallbackColor != null;

  bool get anyCurrentColor =>
      usesCurrentColor || (gradient?.usesCurrentColor ?? false);

  Color32? resolve(FastSvgDrawContext context, Color32 defaultCurrentColor) {
    if (tokenName case final token?) {
      final override = context.tokens[token];
      if (override != null) return override;
      if (usesCurrentColor) {
        return context.currentColor ?? fallbackColor ?? defaultCurrentColor;
      }
      return fallbackColor ?? color;
    }
    if (usesCurrentColor) {
      return context.currentColor ?? color ?? defaultCurrentColor;
    }
    return color;
  }

  /// Representative static color for matching heuristic comparisons.
  Color32? get representativeColor => color ?? fallbackColor;
}

/// Flattened, normalized visual layer extracted from a [FastSvgScene] or
/// captured by [FastSvgMorphPlan.snapshot].
final class _MorphLayer {
  _MorphLayer({
    required this.id,
    required this.classes,
    required this.semanticRole,
    required this.layerRank,
    required this.shape,
    required this.fill,
    required this.fillOpacity,
    required this.fillRule,
    required this.stroke,
    required this.strokeOpacity,
    required this.strokeWidth,
    required this.nonScalingStroke,
    required this.strokeCap,
    required this.strokeJoin,
    required this.strokeMiterLimit,
    required this.paintOrder,
    required this.blendMode,
    required this.opacity,
    required this.orderIndex,
    required this.defaultCurrentColor,
    this.contourVelocities,
  }) : bounds = shape.bounds,
       centroid = _shapeCentroid(shape),
       area = _shapeArea(shape),
       perimeter = _shapePerimeter(shape);

  final String? id;
  final List<String> classes;
  final SvgSemanticRole? semanticRole;
  final int layerRank;
  final MorphShape shape;
  final _MorphPaint fill;
  final double fillOpacity;
  final FillRule2D fillRule;
  final _MorphPaint stroke;
  final double strokeOpacity;
  final double strokeWidth;
  final bool nonScalingStroke;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final List<SvgPaintStep> paintOrder;
  final BlendMode2D blendMode;
  final double opacity;
  final int orderIndex;
  final Color32 defaultCurrentColor;

  /// Optional per-contour instantaneous vertex velocities (`dP/dt`) captured
  /// during an interrupted transition for C1-continuous directional retargeting.
  final List<Float64List>? contourVelocities;

  final Rect2D bounds;
  final (double, double) centroid;
  final double area;
  final double perimeter;

  bool get hasFill => fill.isVisible && fillOpacity > 0;
  bool get hasStroke =>
      stroke.isVisible && strokeOpacity > 0 && strokeWidth > 0;
  bool get isAllClosed =>
      shape.contours.isNotEmpty && shape.contours.every((c) => c.isClosed);
  bool get isAllOpen =>
      shape.contours.isNotEmpty && shape.contours.every((c) => !c.isClosed);
}

/// Frozen intermediate state captured from an active [FastSvgMorphPlan] so a
/// transition can be interrupted mid-flight and smoothly retargeted to a new
/// [FastSvgScene].
final class FastSvgMorphSnapshot {
  FastSvgMorphSnapshot._({
    required this.width,
    required this.height,
    required this.normWidth,
    required this.normHeight,
    required this.preserveAspectRatio,
    required this.rootColor,
    required this.usesCurrentColor,
    required List<_MorphLayer> layers,
  }) : _layers = List<_MorphLayer>.unmodifiable(layers);

  /// Intrinsic width at the time of the snapshot.
  final double width;

  /// Intrinsic height at the time of the snapshot.
  final double height;

  /// Normalized isotropic width (`<= 1.0`).
  final double normWidth;

  /// Normalized isotropic height (`<= 1.0`).
  final double normHeight;

  /// Effective aspect-ratio alignment at the time of the snapshot.
  final SvgPreserveAspectRatio preserveAspectRatio;

  /// Effective root `currentColor` fallback.
  final Color32 rootColor;

  /// Whether any layer in this snapshot depends on runtime `currentColor`.
  final bool usesCurrentColor;

  final List<_MorphLayer> _layers;

  /// Number of live shape layers captured in this snapshot.
  int get layerCount => _layers.length;
}

/// Reusable caller-owned scratch buffers for zero-allocation per-frame
/// [FastSvgMorphPlan.draw] calls.
final class FastSvgMorphScratch {
  FastSvgMorphScratch._(this._plan);

  final FastSvgMorphPlan _plan;
  final List<Float64List> _lineBuffer = <Float64List>[Float64List(4)];
  final VectorPaint _fill = VectorPaint();
  final VectorPaint _stroke = VectorPaint()..style = VectorStyle.stroke;
  final VectorPaint _tintPaint = VectorPaint();
  Color32? _lastTintColor;
  VectorPath? _path;
  Type? _pathFactoryType;

  VectorPath _obtainPath(VectorPathFactory factory) {
    final type = factory.runtimeType;
    if (_path != null && identical(_pathFactoryType, type)) {
      return _path!;
    }
    _pathFactoryType = type;
    return _path = factory.create();
  }

  VectorPaint _obtainTintPaint(Color32 tint) {
    if (_lastTintColor != tint) {
      _lastTintColor = tint;
      _tintPaint.colorFilter = VectorColorFilter.mode(tint, BlendMode2D.srcIn);
    }
    return _tintPaint;
  }
}

final class _MorphLayerPair {
  _MorphLayerPair({
    required this.pathPlan,
    required this.fromFill,
    required this.toFill,
    required this.fromFillOpacity,
    required this.toFillOpacity,
    required this.fromStroke,
    required this.toStroke,
    required this.fromStrokeOpacity,
    required this.toStrokeOpacity,
    required this.fromStrokeWidth,
    required this.toStrokeWidth,
    required this.fromNonScalingStroke,
    required this.toNonScalingStroke,
    required this.fromOpacity,
    required this.toOpacity,
    required this.fillRule,
    required this.strokeCap,
    required this.strokeJoin,
    required this.strokeMiterLimit,
    required this.paintOrder,
    required this.blendMode,
    required this.fromDefaultColor,
    required this.toDefaultColor,
    required this.fromId,
    required this.toId,
    required this.fromClasses,
    required this.toClasses,
    required this.fromRole,
    required this.toRole,
    required this.fromRank,
    required this.toRank,
    required this.id,
    required this.isMatched,
    required this.isDeparting,
  });

  // Retain the complete correspondence for snapshots. Only the draw plan
  // omits interior points that remain collinear throughout the entire morph.
  late final MorphPathPlan drawPlan = pathPlan.compactForDraw();
  late final bool isSingleOpenLine =
      drawPlan.items.length == 1 &&
      drawPlan.items.single.source.length == 4 &&
      !drawPlan.items.single.isClosed;

  final MorphPathPlan pathPlan;
  final _MorphPaint fromFill;
  final _MorphPaint toFill;
  final double fromFillOpacity;
  final double toFillOpacity;
  final _MorphPaint fromStroke;
  final _MorphPaint toStroke;
  final double fromStrokeOpacity;
  final double toStrokeOpacity;
  final double fromStrokeWidth;
  final double toStrokeWidth;
  final bool fromNonScalingStroke;
  final bool toNonScalingStroke;
  final double fromOpacity;
  final double toOpacity;
  final FillRule2D fillRule;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final List<SvgPaintStep> paintOrder;
  final BlendMode2D blendMode;
  final Color32 fromDefaultColor;
  final Color32 toDefaultColor;
  final String? fromId;
  final String? toId;
  final List<String> fromClasses;
  final List<String> toClasses;
  final SvgSemanticRole? fromRole;
  final SvgSemanticRole? toRole;
  final int fromRank;
  final int toRank;
  final String? id;
  final bool isMatched;
  final bool isDeparting;
}

/// Reusable, immutable morph plan between two compiled [FastSvgScene]s (or from
/// an interrupted [FastSvgMorphSnapshot] to a new [FastSvgScene]).
///
/// Supports:
/// - Filled and stroked SVGs (both closed loops and open paths)
/// - Multi-layer SVGs with exact `#id` pairing (including `<g id>`) + optimal
///   Hungarian matching + scene-level rigid-block alignment
/// - Perceptual Oklab color, gradient, opacity, stroke width, runtime override
///   (`palette` / `idOverrides` / `classOverrides` / `tokens` / `currentColor`),
///   and viewport aspect-ratio interpolation
/// - Exact resting endpoints (`t == 0` and `t == 1` render the original scenes)
/// - Mid-flight interruption via [snapshot] and [FastSvgMorphPlan.fromSnapshot]
///   with directional spring velocity projection
/// - Allocation-free per-frame rendering onto any [VectorCanvas] (GPU or CPU)
final class FastSvgMorphPlan {
  /// Plans a morph between two compiled [FastSvgScene]s.
  ///
  /// When [pointCount] is omitted, each contour receives an adaptive
  /// power-of-two sample count (`64..2048`) suitable for FFT alignment.
  factory FastSvgMorphPlan({
    required FastSvgScene from,
    required FastSvgScene to,
    int? pointCount,
  }) {
    final (fromNormW, fromNormH, fromLayers) = _extractSceneLayers(
      from,
      pointCount: pointCount,
    );
    final (toNormW, toNormH, toLayers) = _extractSceneLayers(
      to,
      pointCount: pointCount,
    );
    final (pairs, _) = _buildLayerPairs(fromLayers, toLayers);
    return FastSvgMorphPlan._(
      fromScene: from,
      toScene: to,
      fromWidth: from.width,
      fromHeight: from.height,
      toWidth: to.width,
      toHeight: to.height,
      fromNormWidth: fromNormW,
      fromNormHeight: fromNormH,
      toNormWidth: toNormW,
      toNormHeight: toNormH,
      fromPreserveAspectRatio: from.preserveAspectRatio,
      toPreserveAspectRatio: to.preserveAspectRatio,
      usesCurrentColor: from.usesCurrentColor || to.usesCurrentColor,
      pairs: pairs,
      projectedVelocity: 0.0,
    );
  }

  /// Parses two SVG XML strings and plans a morph between them.
  factory FastSvgMorphPlan.fromStrings(
    String fromSvg,
    String toSvg, {
    SvgCompileOptions options = const SvgCompileOptions(),
    int? pointCount,
  }) => FastSvgMorphPlan(
    from: FastSvgDocument.parse(fromSvg, options: options),
    to: FastSvgDocument.parse(toSvg, options: options),
    pointCount: pointCount,
  );

  /// Continues an interrupted morph smoothly from [snapshot] to [to].
  factory FastSvgMorphPlan.fromSnapshot(
    FastSvgMorphSnapshot snapshot,
    FastSvgScene to, {
    int? pointCount,
  }) {
    final (toNormW, toNormH, toLayers) = _extractSceneLayers(
      to,
      pointCount: pointCount,
    );
    final (pairs, projectedVelocity) = _buildLayerPairs(
      snapshot._layers,
      toLayers,
    );
    return FastSvgMorphPlan._(
      fromScene: null,
      toScene: to,
      fromWidth: snapshot.width,
      fromHeight: snapshot.height,
      toWidth: to.width,
      toHeight: to.height,
      fromNormWidth: snapshot.normWidth,
      fromNormHeight: snapshot.normHeight,
      toNormWidth: toNormW,
      toNormHeight: toNormH,
      fromPreserveAspectRatio: snapshot.preserveAspectRatio,
      toPreserveAspectRatio: to.preserveAspectRatio,
      usesCurrentColor: snapshot.usesCurrentColor || to.usesCurrentColor,
      pairs: pairs,
      projectedVelocity: projectedVelocity,
    );
  }

  FastSvgMorphPlan._({
    required this.fromScene,
    required this.toScene,
    required this.fromWidth,
    required this.fromHeight,
    required this.toWidth,
    required this.toHeight,
    required double fromNormWidth,
    required double fromNormHeight,
    required double toNormWidth,
    required double toNormHeight,
    required SvgPreserveAspectRatio fromPreserveAspectRatio,
    required SvgPreserveAspectRatio toPreserveAspectRatio,
    required this.usesCurrentColor,
    required List<_MorphLayerPair> pairs,
    required this.projectedVelocity,
  }) : _fromNormWidth = fromNormWidth,
       _fromNormHeight = fromNormHeight,
       _toNormWidth = toNormWidth,
       _toNormHeight = toNormHeight,
       _fromPreserveAspectRatio = fromPreserveAspectRatio,
       _toPreserveAspectRatio = toPreserveAspectRatio,
       _samePreserveAspectRatio =
           fromPreserveAspectRatio.alignX == toPreserveAspectRatio.alignX &&
           fromPreserveAspectRatio.alignY == toPreserveAspectRatio.alignY &&
           fromPreserveAspectRatio.slice == toPreserveAspectRatio.slice &&
           fromPreserveAspectRatio.none == toPreserveAspectRatio.none,
       _pairs = List<_MorphLayerPair>.unmodifiable(pairs);

  /// Original source scene, or `null` when created via [fromSnapshot].
  final FastSvgScene? fromScene;

  /// Original target scene.
  final FastSvgScene toScene;

  /// Intrinsic width at `t = 0`.
  final double fromWidth;

  /// Intrinsic height at `t = 0`.
  final double fromHeight;

  /// Intrinsic width at `t = 1`.
  final double toWidth;

  /// Intrinsic height at `t = 1`.
  final double toHeight;

  final double _fromNormWidth;
  final double _fromNormHeight;
  final double _toNormWidth;
  final double _toNormHeight;
  final SvgPreserveAspectRatio _fromPreserveAspectRatio;
  final SvgPreserveAspectRatio _toPreserveAspectRatio;
  final bool _samePreserveAspectRatio;
  final List<_MorphLayerPair> _pairs;

  /// Whether either endpoint references `currentColor`.
  final bool usesCurrentColor;

  /// Directional spring velocity projected onto this plan's initial direction
  /// when created via [FastSvgMorphPlan.fromSnapshot] from a snapshot captured
  /// with non-zero `velocity`.
  ///
  /// Positive values continue momentum along `0 -> 1`; negative values preserve
  /// momentum when reversing direction so spring retargets decelerate and turn
  /// around smoothly without an abrupt velocity flip.
  final double projectedVelocity;

  /// Number of morphing layer pairs in this plan.
  int get layerCount => _pairs.length;

  /// Interpolated intrinsic width at progress [t].
  double widthAt(double t) {
    final clamped = t.clamp(0.0, 1.0).toDouble();
    return fromWidth + (toWidth - fromWidth) * clamped;
  }

  /// Interpolated intrinsic height at progress [t].
  double heightAt(double t) {
    final clamped = t.clamp(0.0, 1.0).toDouble();
    return fromHeight + (toHeight - fromHeight) * clamped;
  }

  double _normWidthAt(double t) {
    final clamped = t.clamp(0.0, 1.0).toDouble();
    return _fromNormWidth + (_toNormWidth - _fromNormWidth) * clamped;
  }

  double _normHeightAt(double t) {
    final clamped = t.clamp(0.0, 1.0).toDouble();
    return _fromNormHeight + (_toNormHeight - _fromNormHeight) * clamped;
  }

  /// Allocates reusable scratch storage for zero-allocation [draw] calls.
  FastSvgMorphScratch createScratch() => FastSvgMorphScratch._(this);

  /// Freezes the interpolated visual state at [t] so a running animation can
  /// be interrupted and retargeted via [FastSvgMorphPlan.fromSnapshot].
  ///
  /// Pass the same [context] used for drawing to capture runtime colors and
  /// overrides. Pass the current progress [velocity] (units/sec) to enable
  /// C1-continuous directional velocity projection on the retargeted plan.
  FastSvgMorphSnapshot snapshot(
    double t, {
    FastSvgDrawContext context = const FastSvgDrawContext(),
    double velocity = 0.0,
  }) {
    if (!t.isFinite) {
      throw ArgumentError.value(t, 't', 'Must be finite');
    }
    final clampedStyleT = t.clamp(0.0, 1.0).toDouble();
    final layers = <_MorphLayer>[];
    var snapshotUsesCurrent = false;
    final captureVelocity = velocity.isFinite && velocity.abs() > 1e-6;

    for (var i = 0; i < _pairs.length; i++) {
      final pair = _pairs[i];
      final fromOv = _resolveLayerOverride(
        pair.fromId,
        pair.fromClasses,
        context,
      );
      final toOv = _resolveLayerOverride(pair.toId, pair.toClasses, context);
      final fromOp = _effectiveLayerOpacity(pair.fromOpacity, fromOv);
      final toOp = _effectiveLayerOpacity(pair.toOpacity, toOv);
      final opacity = _lerp(fromOp, toOp, clampedStyleT);
      if (opacity < _minVisibleOpacity) continue;

      final fillOpacity = _lerp(
        pair.fromFillOpacity,
        pair.toFillOpacity,
        clampedStyleT,
      );
      final strokeOpacity = _lerp(
        pair.fromStrokeOpacity,
        pair.toStrokeOpacity,
        clampedStyleT,
      );
      final fromSw = _effectiveStrokeWidth(
        pair.fromStrokeWidth,
        fromOv,
        scale: 1.0,
      );
      final toSw = _effectiveStrokeWidth(pair.toStrokeWidth, toOv, scale: 1.0);
      final strokeWidth = _lerp(fromSw, toSw, clampedStyleT);

      final effFill = fillOpacity * opacity;
      final effStroke = strokeOpacity * opacity;
      if (effFill < _minVisibleOpacity &&
          (effStroke < _minVisibleOpacity || strokeWidth <= 1e-6)) {
        continue;
      }

      final fillPaint = _snapshotPaint(
        context,
        pair.fromFill,
        pair.toFill,
        pair.fromDefaultColor,
        pair.toDefaultColor,
        fromOv?.fill,
        toOv?.fill,
        pair.fromRole,
        pair.toRole,
        pair.fromRank,
        pair.toRank,
        clampedStyleT,
      );
      final strokePaint = _snapshotPaint(
        context,
        pair.fromStroke,
        pair.toStroke,
        pair.fromDefaultColor,
        pair.toDefaultColor,
        fromOv?.stroke,
        toOv?.stroke,
        pair.fromRole,
        pair.toRole,
        pair.fromRank,
        pair.toRank,
        clampedStyleT,
      );
      if (fillPaint.anyCurrentColor || strokePaint.anyCurrentColor) {
        snapshotUsesCurrent = true;
      }

      List<Float64List>? velocities;
      if (captureVelocity) {
        velocities = _sampleContourVelocities(pair.pathPlan, t, velocity);
      }

      layers.add(
        _MorphLayer(
          id: pair.id,
          classes: pair.toClasses.isNotEmpty
              ? pair.toClasses
              : pair.fromClasses,
          semanticRole: pair.toRole ?? pair.fromRole,
          layerRank: pair.toRank,
          shape: pair.pathPlan.snapshot(t),
          fill: fillPaint,
          fillOpacity: fillOpacity,
          fillRule: pair.fillRule,
          stroke: strokePaint,
          strokeOpacity: strokeOpacity,
          strokeWidth: strokeWidth,
          nonScalingStroke: clampedStyleT < 0.5
              ? pair.fromNonScalingStroke
              : pair.toNonScalingStroke,
          strokeCap: pair.strokeCap,
          strokeJoin: pair.strokeJoin,
          strokeMiterLimit: pair.strokeMiterLimit,
          paintOrder: pair.paintOrder,
          blendMode: pair.blendMode,
          opacity: opacity,
          orderIndex: i,
          defaultCurrentColor: _lerpColor32(
            pair.fromDefaultColor,
            pair.toDefaultColor,
            clampedStyleT,
          ),
          contourVelocities: velocities,
        ),
      );
    }

    return FastSvgMorphSnapshot._(
      width: widthAt(t),
      height: heightAt(t),
      normWidth: _normWidthAt(t),
      normHeight: _normHeightAt(t),
      preserveAspectRatio: clampedStyleT < 0.5
          ? _fromPreserveAspectRatio
          : _toPreserveAspectRatio,
      rootColor: _lerpColor32(
        fromScene?.rootColor ?? const Color32(0xFF000000),
        toScene.rootColor ?? const Color32(0xFF000000),
        clampedStyleT,
      ),
      usesCurrentColor: snapshotUsesCurrent,
      layers: layers,
    );
  }

  /// Draws the morphed SVG at progress [t] onto [canvas] within [viewport].
  ///
  /// At exact resting endpoints (`t == 0.0` when [fromScene] is present, or
  /// `t == 1.0`), delegates directly to the original [FastSvgScene.draw] so
  /// resting frames preserve full vector fidelity (exact Béziers, gradients,
  /// masks, filters, etc.).
  void draw(
    VectorCanvas canvas,
    double t, {
    Rect2D? viewport,
    FastSvgDrawContext context = const FastSvgDrawContext(),
    FastSvgMorphScratch? scratch,
  }) {
    if (!t.isFinite) {
      throw ArgumentError.value(t, 't', 'Must be finite');
    }
    final target = viewport ?? Rect2D.fromLTWH(0, 0, widthAt(t), heightAt(t));
    if (target.isEmpty) return;

    if (t == 0.0 && fromScene != null) {
      fromScene!.draw(canvas, viewport: target, context: context);
      return;
    }
    if (t == 1.0) {
      toScene.draw(canvas, viewport: target, context: context);
      return;
    }
    if (_pairs.isEmpty) return;

    final activeScratch = (scratch != null && identical(scratch._plan, this))
        ? scratch
        : createScratch();
    final styleT = t.clamp(0.0, 1.0).toDouble();
    final normW = _normWidthAt(t);
    final normH = _normHeightAt(t);
    if (normW <= 1e-9 || normH <= 1e-9) return;

    final hasTint = context.tint != null;
    if (hasTint) {
      canvas.saveLayer(target, activeScratch._obtainTintPaint(context.tint!));
    }

    final normBox = Rect2D.fromLTWH(0, 0, normW, normH);
    final Affine2D boxXf;
    if (_samePreserveAspectRatio) {
      boxXf = _toPreserveAspectRatio.computeTransform(normBox, target);
    } else {
      final fromXf = _fromPreserveAspectRatio.computeTransform(normBox, target);
      final toXf = _toPreserveAspectRatio.computeTransform(normBox, target);
      boxXf = Affine2D(
        _lerp(fromXf.a, toXf.a, styleT),
        _lerp(fromXf.b, toXf.b, styleT),
        _lerp(fromXf.c, toXf.c, styleT),
        _lerp(fromXf.d, toXf.d, styleT),
        _lerp(fromXf.tx, toXf.tx, styleT),
        _lerp(fromXf.ty, toXf.ty, styleT),
      );
    }
    final viewportScale = _averageAffineScale(boxXf);
    final path = activeScratch._obtainPath(canvas.paths);
    final strokeScale = context.strokeWidthScale * viewportScale;
    final hasNodeOverrides =
        context.idOverrides.isNotEmpty || context.classOverrides.isNotEmpty;

    try {
      for (var i = 0; i < _pairs.length; i++) {
        final pair = _pairs[i];
        final fromOv = hasNodeOverrides
            ? _resolveLayerOverride(pair.fromId, pair.fromClasses, context)
            : null;
        final toOv = hasNodeOverrides
            ? _resolveLayerOverride(pair.toId, pair.toClasses, context)
            : null;
        final fromOp = _effectiveLayerOpacity(pair.fromOpacity, fromOv);
        final toOp = _effectiveLayerOpacity(pair.toOpacity, toOv);
        final layerOpacity = _lerp(fromOp, toOp, styleT);
        if (layerOpacity <= 1e-4) continue;

        final fillOpacity =
            _lerp(pair.fromFillOpacity, pair.toFillOpacity, styleT) *
            layerOpacity;
        final strokeOpacity =
            _lerp(pair.fromStrokeOpacity, pair.toStrokeOpacity, styleT) *
            layerOpacity;

        final fromSwScale = pair.fromNonScalingStroke
            ? context.strokeWidthScale
            : strokeScale;
        final toSwScale = pair.toNonScalingStroke
            ? context.strokeWidthScale
            : strokeScale;
        final fromSw = _effectiveStrokeWidth(
          pair.fromStrokeWidth,
          fromOv,
          scale: fromSwScale,
        );
        final toSw = _effectiveStrokeWidth(
          pair.toStrokeWidth,
          toOv,
          scale: toSwScale,
        );
        final strokeWidth = _lerp(fromSw, toSw, styleT);

        final drawFill = fillOpacity > 1e-4;
        final drawStroke = strokeOpacity > 1e-4 && strokeWidth >= 0.25;
        if (!drawFill && !drawStroke) continue;

        final drawPlan = pair.drawPlan;
        final preserveDots =
            drawStroke && !drawFill && pair.strokeCap != StrokeCap2D.butt;
        final line =
            !drawFill &&
            canvas is VectorLineCanvas &&
            pair.isSingleOpenLine &&
            pair.fromStroke.gradient == null &&
            pair.toStroke.gradient == null;

        final skipCollapsed = !drawFill && !pair.isMatched;
        final lineBuf = activeScratch._lineBuffer;
        if (line) {
          drawPlan.interpolate(t, lineBuf, transform: boxXf);
          final pts = lineBuf.single;
          final dx = pts[2] - pts[0], dy = pts[3] - pts[1];
          final lengthSq = dx * dx + dy * dy;
          final item = drawPlan.items.single;
          if (skipCollapsed && (item.sourceCollapsed || item.targetCollapsed)) {
            if (lengthSq < .75 * .75) continue;
          } else if (lengthSq <= 1e-12 && !preserveDots) {
            continue;
          }
        } else {
          final hasGeometry = drawPlan.writeToPath(
            t,
            path,
            fillRule: pair.fillRule,
            transform: boxXf,
            minSegmentLength: 0.25,
            collinearTolerance: 0.03,
            // Only coalesce shallow joins on round strokes. Miter and bevel
            // joins can amplify even small changes in the incoming tangent.
            strokeTolerance:
                drawStroke && !drawFill && pair.strokeJoin == StrokeJoin2D.round
                ? (0.18 / strokeWidth).clamp(0.0, 0.05)
                : 0.0,
            minTotalLength: skipCollapsed ? 0.75 : 0.0,
            skipCollapsedDegenerate: skipCollapsed,
            preserveDegeneratePoints: preserveDots,
          );
          if (!hasGeometry) continue;
        }

        if (identical(pair.paintOrder, defaultPaintOrder)) {
          if (drawFill) {
            _emitLayerFill(
              canvas,
              activeScratch,
              pair,
              path,
              boxXf,
              context,
              fromOv,
              toOv,
              styleT,
              fillOpacity,
            );
          }
          if (drawStroke) {
            _emitLayerStroke(
              canvas,
              activeScratch,
              pair,
              path,
              boxXf,
              context,
              fromOv,
              toOv,
              styleT,
              strokeOpacity,
              strokeWidth,
              line,
              lineBuf,
            );
          }
        } else {
          for (final step in pair.paintOrder) {
            if (step == SvgPaintStep.fill && drawFill) {
              _emitLayerFill(
                canvas,
                activeScratch,
                pair,
                path,
                boxXf,
                context,
                fromOv,
                toOv,
                styleT,
                fillOpacity,
              );
            } else if (step == SvgPaintStep.stroke && drawStroke) {
              _emitLayerStroke(
                canvas,
                activeScratch,
                pair,
                path,
                boxXf,
                context,
                fromOv,
                toOv,
                styleT,
                strokeOpacity,
                strokeWidth,
                line,
                lineBuf,
              );
            }
          }
        }
      }
    } finally {
      activeScratch._fill
        ..shader = null
        ..blendMode = BlendMode2D.srcOver;
      activeScratch._stroke
        ..shader = null
        ..blendMode = BlendMode2D.srcOver;
      if (hasTint) canvas.restore();
    }
  }
}

void _emitLayerFill(
  VectorCanvas canvas,
  FastSvgMorphScratch scratch,
  _MorphLayerPair pair,
  VectorPath path,
  Affine2D boxXf,
  FastSvgDrawContext context,
  FastSvgNodeOverride? fromOv,
  FastSvgNodeOverride? toOv,
  double styleT,
  double fillOpacity,
) {
  final useGradient =
      context.palette == null &&
      fromOv?.fill == null &&
      toOv?.fill == null &&
      (pair.fromFill.gradient != null || pair.toFill.gradient != null);
  if (useGradient) {
    final shader = _resolveInterpolatedGradient(
      pair.fromFill,
      pair.toFill,
      pair.fromDefaultColor,
      pair.toDefaultColor,
      styleT,
      fillOpacity,
      context,
      path,
      boxXf,
    );
    if (shader != null) {
      scratch._fill
        ..shader = shader
        ..blendMode = pair.blendMode
        ..color = const Color32(0xFFFFFFFF);
      canvas.drawBezierPath(path, scratch._fill);
      return;
    }
  }
  final fillColor = _resolveInterpolatedLayerColor(
    pair.fromFill,
    pair.toFill,
    pair.fromDefaultColor,
    pair.toDefaultColor,
    fromOv?.fill,
    toOv?.fill,
    pair.fromRole,
    pair.toRole,
    pair.fromRank,
    pair.toRank,
    styleT,
    context,
  );
  if (fillColor != null) {
    final finalColor = _multiplyAlpha(fillColor, fillOpacity);
    if ((finalColor.argb >>> 24) > 0) {
      scratch._fill
        ..shader = null
        ..blendMode = pair.blendMode
        ..color = finalColor;
      canvas.drawBezierPath(path, scratch._fill);
    }
  }
}

void _emitLayerStroke(
  VectorCanvas canvas,
  FastSvgMorphScratch scratch,
  _MorphLayerPair pair,
  VectorPath path,
  Affine2D boxXf,
  FastSvgDrawContext context,
  FastSvgNodeOverride? fromOv,
  FastSvgNodeOverride? toOv,
  double styleT,
  double strokeOpacity,
  double strokeWidth,
  bool line,
  List<Float64List> lineBuf,
) {
  final useGradient =
      !line &&
      context.palette == null &&
      fromOv?.stroke == null &&
      toOv?.stroke == null &&
      (pair.fromStroke.gradient != null || pair.toStroke.gradient != null);
  if (useGradient) {
    final shader = _resolveInterpolatedGradient(
      pair.fromStroke,
      pair.toStroke,
      pair.fromDefaultColor,
      pair.toDefaultColor,
      styleT,
      strokeOpacity,
      context,
      path,
      boxXf,
    );
    if (shader != null) {
      scratch._stroke
        ..shader = shader
        ..blendMode = pair.blendMode
        ..color = const Color32(0xFFFFFFFF)
        ..strokeWidth = strokeWidth
        ..strokeCap = pair.strokeCap
        ..strokeJoin = pair.strokeJoin
        ..strokeMiterLimit = pair.strokeMiterLimit;
      canvas.drawBezierPath(path, scratch._stroke);
      return;
    }
  }
  final strokeColor = _resolveInterpolatedLayerColor(
    pair.fromStroke,
    pair.toStroke,
    pair.fromDefaultColor,
    pair.toDefaultColor,
    fromOv?.stroke,
    toOv?.stroke,
    pair.fromRole,
    pair.toRole,
    pair.fromRank,
    pair.toRank,
    styleT,
    context,
  );
  if (strokeColor != null) {
    final finalColor = _multiplyAlpha(strokeColor, strokeOpacity);
    if ((finalColor.argb >>> 24) > 0) {
      scratch._stroke
        ..shader = null
        ..blendMode = pair.blendMode
        ..color = finalColor
        ..strokeWidth = strokeWidth
        ..strokeCap = pair.strokeCap
        ..strokeJoin = pair.strokeJoin
        ..strokeMiterLimit = pair.strokeMiterLimit;
      if (line) {
        final pts = lineBuf.single;
        (canvas as VectorLineCanvas).drawStrokeLine(
          pts[0],
          pts[1],
          pts[2],
          pts[3],
          scratch._stroke,
        );
      } else {
        canvas.drawBezierPath(path, scratch._stroke);
      }
    }
  }
}

typedef _SceneLayers = (double, double, List<_MorphLayer>);

// Keep one sampling resolution per live scene. Plans and scratch buffers are
// transition-specific and must never be shared through this cache.
final _layerCache = Expando<_CachedLayers>('fastsvg morph layers');

final class _CachedLayers {
  _CachedLayers(FastSvgScene scene, this.pointCount, this.layers)
    : revisions = [for (final path in scene.geometries) path.revision];

  final int? pointCount;
  final _SceneLayers layers;
  final List<int> revisions;

  bool matches(FastSvgScene scene, int? count) {
    if (pointCount != count) return false;
    for (var i = 0; i < revisions.length; i++) {
      if (scene.geometries[i].revision != revisions[i]) return false;
    }
    return true;
  }
}

_SceneLayers _extractSceneLayers(FastSvgScene scene, {int? pointCount}) {
  final cached = _layerCache[scene];
  if (cached != null && cached.matches(scene, pointCount)) return cached.layers;
  final layers = _sampleSceneLayers(scene, pointCount: pointCount);
  _layerCache[scene] = _CachedLayers(scene, pointCount, layers);
  return layers;
}

int _countDescendantShapes(List<SvgNode> nodes) {
  var count = 0;
  for (final node in nodes) {
    if (node is SvgShapeNode) {
      if (node.visible) count++;
    } else if (node is SvgGroupNode) {
      count += _countDescendantShapes(node.children);
    }
    if (count > 1) return count;
  }
  return count;
}

_SceneLayers _sampleSceneLayers(FastSvgScene scene, {int? pointCount}) {
  final w = scene.width > 0 ? scene.width : 1.0;
  final h = scene.height > 0 ? scene.height : 1.0;
  final maxDim = math.max(w, h);
  final normW = w / maxDim;
  final normH = h / maxDim;

  final vb = scene.viewBox ?? Rect2D.fromLTWH(0, 0, w, h);
  final targetBox = Rect2D.fromLTWH(0, 0, w, h);
  var rootXf = scene.preserveAspectRatio.computeTransform(vb, targetBox);
  if (scene.rootTransform case final xf?) {
    rootXf = xf * rootXf;
  }
  final normRootXf = Affine2D(1 / maxDim, 0, 0, 1 / maxDim, 0, 0) * rootXf;

  final defaultColor = scene.rootColor ?? const Color32(0xFF000000);
  final layers = <_MorphLayer>[];
  var shapeRank = 0;

  void walk(
    List<SvgNode> nodes,
    Affine2D ctm,
    double opacity,
    String? inheritedGroupId,
    BlendMode2D inheritedBlendMode,
  ) {
    for (final node in nodes) {
      final nodeOpacity = opacity * node.opacity;
      if (nodeOpacity <= 0) continue;
      final localCtm = node.transform != null ? ctm * node.transform! : ctm;
      final effectiveBlend = node.blendMode != BlendMode2D.srcOver
          ? node.blendMode
          : inheritedBlendMode;

      switch (node) {
        case SvgGroupNode():
          // Inherit `#id` from single-shape wrapper groups (common in Figma
          // and Illustrator exports) so exact `#id` pairing still works.
          String? groupId;
          if (node.id != null &&
              node.id!.isNotEmpty &&
              _countDescendantShapes(node.children) == 1) {
            groupId = node.id;
          } else {
            groupId = inheritedGroupId;
          }
          walk(node.children, localCtm, nodeOpacity, groupId, effectiveBlend);
        case SvgShapeNode():
          if (!node.visible) continue;
          if (node.geometryIndex < 0 ||
              node.geometryIndex >= scene.geometries.length) {
            continue;
          }
          final geom = scene.geometries[node.geometryIndex];
          final fill = _resolveScenePaint(scene, node.fill, localCtm);
          final stroke = _resolveScenePaint(scene, node.stroke, localCtm);
          // SVG defaults `fill` to black even on open single-segment paths
          // that enclose zero area; treat zero-area paths as stroke-only so
          // multi-segment stroke paths decompose cleanly.
          final hasFill =
              fill.isVisible && node.fillOpacity > 0 && geom.canEncloseArea;
          final hasStroke =
              stroke.isVisible &&
              node.strokeOpacity > 0 &&
              node.strokeWidth > 0;
          if (!hasFill && !hasStroke) continue;

          final currentRank = shapeRank++;
          final contours = extractMorphContours(
            geom,
            transform: localCtm,
            forceClosed: hasFill && !hasStroke,
          );
          if (contours.isEmpty) continue;

          final avgScale = _averageAffineScale(localCtm);
          final scaledStrokeWidth = hasStroke
              ? (node.nonScalingStroke
                    ? node.strokeWidth
                    : node.strokeWidth * avgScale)
              : 0.0;
          final nodeId = (node.id != null && node.id!.isNotEmpty)
              ? node.id
              : inheritedGroupId;

          // Stroke-only paths with multiple subpaths (e.g. sun rays, chip
          // pins, icon bars) do not form filled holes; splitting them into
          // individual layers lets unmatched strokes fade opacity and taper
          // strokeWidth cleanly instead of leaving un-faded fragments.
          if (!hasFill && hasStroke && contours.length > 1) {
            for (final contour in contours) {
              final shape = sampleMorphContours(
                <MorphCubicContour>[contour],
                pointCount: pointCount,
                fillRule: node.fillRule,
              );
              if (shape.isEmpty) continue;
              layers.add(
                _MorphLayer(
                  id: null,
                  classes: node.classes,
                  semanticRole: node.semanticRole,
                  layerRank: currentRank,
                  shape: shape,
                  fill: _MorphPaint.none,
                  fillOpacity: 0.0,
                  fillRule: node.fillRule,
                  stroke: stroke,
                  strokeOpacity: node.strokeOpacity,
                  strokeWidth: scaledStrokeWidth,
                  nonScalingStroke: node.nonScalingStroke,
                  strokeCap: node.strokeCap,
                  strokeJoin: node.strokeJoin,
                  strokeMiterLimit: node.strokeMiterLimit,
                  paintOrder: node.paintOrder,
                  blendMode: effectiveBlend,
                  opacity: nodeOpacity,
                  orderIndex: layers.length,
                  defaultCurrentColor: defaultColor,
                ),
              );
            }
            continue;
          }

          final shape = sampleMorphContours(
            contours,
            pointCount: pointCount,
            fillRule: node.fillRule,
          );
          if (shape.isEmpty) continue;

          layers.add(
            _MorphLayer(
              id: nodeId,
              classes: node.classes,
              semanticRole: node.semanticRole,
              layerRank: currentRank,
              shape: shape,
              fill: fill,
              fillOpacity: hasFill ? node.fillOpacity : 0.0,
              fillRule: node.fillRule,
              stroke: stroke,
              strokeOpacity: hasStroke ? node.strokeOpacity : 0.0,
              strokeWidth: scaledStrokeWidth,
              nonScalingStroke: node.nonScalingStroke,
              strokeCap: node.strokeCap,
              strokeJoin: node.strokeJoin,
              strokeMiterLimit: node.strokeMiterLimit,
              paintOrder: node.paintOrder,
              blendMode: effectiveBlend,
              opacity: nodeOpacity,
              orderIndex: layers.length,
              defaultCurrentColor: defaultColor,
            ),
          );
        case SvgImageNode():
          // Raster image nodes do not participate in vector path morphing.
          break;
      }
    }
  }

  walk(scene.children, normRootXf, 1.0, null, BlendMode2D.srcOver);
  return (normW, normH, layers);
}

_MorphPaint _resolveScenePaint(
  FastSvgScene scene,
  SvgPaintSource source,
  Affine2D localCtm,
) {
  return switch (source) {
    SvgNoPaint() => _MorphPaint.none,
    SvgSolidPaint(:final color) => _MorphPaint(color: color),
    SvgCurrentColorPaint(:final localColor) =>
      localColor != null
          ? _MorphPaint(color: localColor)
          : const _MorphPaint(usesCurrentColor: true),
    SvgTokenPaint(:final tokenName, :final fallback) => () {
      final fb = _resolveScenePaint(scene, fallback, localCtm);
      final defaultToken = scene.defaultTokens[tokenName];
      return _MorphPaint(
        tokenName: tokenName,
        usesCurrentColor: defaultToken == null && fb.usesCurrentColor,
        fallbackColor: defaultToken ?? fb.representativeColor,
        color: defaultToken ?? fb.color,
        gradient: defaultToken == null ? fb.gradient : null,
      );
    }(),
    SvgGradientPaint(:final gradientIndex) => () {
      if (gradientIndex < 0 || gradientIndex >= scene.gradients.length) {
        return _MorphPaint.none;
      }
      final grad = scene.gradients[gradientIndex];
      if (grad.stops.isEmpty) return _MorphPaint.none;
      final stops = <_MorphGradientStop>[
        for (final stop in grad.stops)
          _MorphGradientStop(
            offset: stop.offset.clamp(0.0, 1.0),
            paint: stop.tokenName != null
                ? _MorphPaint(
                    tokenName: stop.tokenName,
                    usesCurrentColor: stop.isCurrentColor,
                    fallbackColor:
                        scene.defaultTokens[stop.tokenName!] ?? stop.color,
                    color: scene.defaultTokens[stop.tokenName!] ?? stop.color,
                  )
                : stop.isCurrentColor
                ? const _MorphPaint(usesCurrentColor: true)
                : _MorphPaint(color: stop.color),
            opacity: stop.opacity.clamp(0.0, 1.0),
          ),
      ];
      final Affine2D gradXf;
      if (grad.units == SvgUnits.userSpaceOnUse) {
        gradXf = grad.transform != null ? localCtm * grad.transform! : localCtm;
      } else {
        gradXf = grad.transform ?? Affine2D.identity;
      }
      final double x1, y1, x2, y2, cx, cy, r, fx, fy, fr;
      if (grad.units == SvgUnits.userSpaceOnUse) {
        final p1 = gradXf.transformPoint(Offset2D(grad.x1, grad.y1));
        final p2 = gradXf.transformPoint(Offset2D(grad.x2, grad.y2));
        final pc = gradXf.transformPoint(Offset2D(grad.cx, grad.cy));
        final pf = gradXf.transformPoint(
          Offset2D(grad.fx ?? grad.cx, grad.fy ?? grad.cy),
        );
        final scale = _averageAffineScale(gradXf);
        x1 = p1.dx;
        y1 = p1.dy;
        x2 = p2.dx;
        y2 = p2.dy;
        cx = pc.dx;
        cy = pc.dy;
        r = grad.r * scale;
        fx = pf.dx;
        fy = pf.dy;
        fr = grad.fr * scale;
      } else {
        x1 = grad.x1;
        y1 = grad.y1;
        x2 = grad.x2;
        y2 = grad.y2;
        cx = grad.cx;
        cy = grad.cy;
        r = grad.r;
        fx = grad.fx ?? grad.cx;
        fy = grad.fy ?? grad.cy;
        fr = grad.fr;
      }
      final morphGrad = _MorphGradient(
        isRadial: grad.isRadial,
        units: grad.units,
        tileMode: grad.tileMode,
        stops: stops,
        x1: x1,
        y1: y1,
        x2: x2,
        y2: y2,
        cx: cx,
        cy: cy,
        r: r,
        fx: fx,
        fy: fy,
        fr: fr,
        transform: grad.units == SvgUnits.objectBoundingBox
            ? grad.transform
            : null,
      );
      return _MorphPaint(
        color: _averageGradientColor(grad),
        gradient: morphGrad,
      );
    }(),
    SvgPatternPaint() => _MorphPaint.none,
    SvgContextPaint() => const _MorphPaint(usesCurrentColor: true),
  };
}

Color32 _averageGradientColor(SvgGradientDef grad) {
  var aSum = 0.0, rSum = 0.0, gSum = 0.0, bSum = 0.0, weightSum = 0.0;
  for (final stop in grad.stops) {
    final argb = stop.color.argb;
    final sa = (((argb >>> 24) & 0xFF) / 255.0) * stop.opacity;
    aSum += sa;
    rSum += ((argb >>> 16) & 0xFF) * sa;
    gSum += ((argb >>> 8) & 0xFF) * sa;
    bSum += (argb & 0xFF) * sa;
    weightSum += sa;
  }
  final n = grad.stops.length;
  final avgA = ((aSum / n) * 255.0).round().clamp(0, 255);
  if (weightSum <= 1e-9) return Color32.fromARGB(avgA, 0, 0, 0);
  return Color32.fromARGB(
    avgA,
    (rSum / weightSum).round().clamp(0, 255),
    (gSum / weightSum).round().clamp(0, 255),
    (bSum / weightSum).round().clamp(0, 255),
  );
}

(List<_MorphLayerPair>, double) _buildLayerPairs(
  List<_MorphLayer> fromLayers,
  List<_MorphLayer> toLayers,
) {
  if (fromLayers.isEmpty && toLayers.isEmpty) {
    return (const <_MorphLayerPair>[], 0.0);
  }

  final matched = <(int?, int?)>[];
  final usedFrom = List<bool>.filled(fromLayers.length, false);
  final usedTo = List<bool>.filled(toLayers.length, false);

  // Pass 1: exact unique `#id` pairing.
  final toById = <String, List<int>>{};
  for (var j = 0; j < toLayers.length; j++) {
    final id = toLayers[j].id;
    if (id != null) {
      (toById[id] ??= <int>[]).add(j);
    }
  }
  final fromById = <String, List<int>>{};
  for (var i = 0; i < fromLayers.length; i++) {
    final id = fromLayers[i].id;
    if (id != null) {
      (fromById[id] ??= <int>[]).add(i);
    }
  }
  for (final entry in fromById.entries) {
    final fromIndices = entry.value;
    final toIndices = toById[entry.key];
    if (toIndices != null && fromIndices.length == 1 && toIndices.length == 1) {
      final fi = fromIndices.single;
      final ti = toIndices.single;
      usedFrom[fi] = true;
      usedTo[ti] = true;
      matched.add((fi, ti));
    }
  }

  // Pass 2: optimal Hungarian assignment over remaining layers.
  final remFrom = <int>[
    for (var i = 0; i < fromLayers.length; i++)
      if (!usedFrom[i]) i,
  ];
  final remTo = <int>[
    for (var j = 0; j < toLayers.length; j++)
      if (!usedTo[j]) j,
  ];

  // Retain exact ID matches and use paint order above the dense solver budget.
  if (remFrom.length * remTo.length > 65536) {
    for (var i = 0; i < math.max(remFrom.length, remTo.length); i++) {
      matched.add((
        i < remFrom.length ? remFrom[i] : null,
        i < remTo.length ? remTo[i] : null,
      ));
    }
  } else if (remFrom.isNotEmpty && remTo.isNotEmpty) {
    final fromCount = math.max(1, fromLayers.length - 1);
    final toCount = math.max(1, toLayers.length - 1);
    final costs = <Float64List>[
      for (final fi in remFrom)
        Float64List.fromList(<double>[
          for (final ti in remTo)
            _layerPairCost(fromLayers[fi], toLayers[ti], fromCount, toCount),
        ]),
    ];
    double cost(int r, int c) => costs[r][c];

    if (remFrom.length <= remTo.length) {
      final assignment = solveMinCostAssignment(
        remFrom.length,
        remTo.length,
        cost,
      );
      final assignedTo = assignment.toSet();
      for (var r = 0; r < remFrom.length; r++) {
        final fi = remFrom[r];
        final ti = remTo[assignment[r]];
        if (_shouldRejectPair(fromLayers[fi], toLayers[ti])) {
          matched
            ..add((fi, null))
            ..add((null, ti));
        } else {
          matched.add((fi, ti));
        }
      }
      for (var c = 0; c < remTo.length; c++) {
        if (!assignedTo.contains(c)) {
          matched.add((null, remTo[c]));
        }
      }
    } else {
      final assignment = solveMinCostAssignment(
        remTo.length,
        remFrom.length,
        (c, r) => cost(r, c),
      );
      final toByFrom = <int, int>{
        for (var c = 0; c < remTo.length; c++) assignment[c]: c,
      };
      for (var r = 0; r < remFrom.length; r++) {
        final c = toByFrom[r];
        if (c == null) {
          matched.add((remFrom[r], null));
        } else {
          final fi = remFrom[r];
          final ti = remTo[c];
          if (_shouldRejectPair(fromLayers[fi], toLayers[ti])) {
            matched
              ..add((fi, null))
              ..add((null, ti));
          } else {
            matched.add((fi, ti));
          }
        }
      }
    }
  } else {
    for (final fi in remFrom) {
      matched.add((fi, null));
    }
    for (final ti in remTo) {
      matched.add((null, ti));
    }
  }

  // Sort pairs in target paint order (with departing source-only layers kept
  // in their relative source order).
  matched.sort((a, b) {
    final orderA = a.$2 != null
        ? toLayers[a.$2!].orderIndex
        : fromLayers[a.$1!].orderIndex;
    final orderB = b.$2 != null
        ? toLayers[b.$2!].orderIndex
        : fromLayers[b.$1!].orderIndex;
    return orderA.compareTo(orderB);
  });

  final pairs = <_MorphLayerPair>[];
  final matchedRigidItems = <MorphPathPlanItem>[];
  final velocityPairs = <(_MorphLayer, MorphPathPlan)>[];

  for (final (fi, ti) in matched) {
    if (fi != null && ti != null) {
      final src = fromLayers[fi];
      final dst = toLayers[ti];
      final plan = buildMorphPathPlan(src.shape, dst.shape);
      if (plan.isOneToOne) {
        matchedRigidItems.addAll(plan.items);
      }
      if (src.contourVelocities != null) {
        velocityPairs.add((src, plan));
      }
      pairs.add(
        _MorphLayerPair(
          pathPlan: plan,
          fromFill: src.fill,
          toFill: dst.fill,
          fromFillOpacity: src.fillOpacity,
          toFillOpacity: dst.fillOpacity,
          fromStroke: src.stroke,
          toStroke: dst.stroke,
          fromStrokeOpacity: src.strokeOpacity,
          toStrokeOpacity: dst.strokeOpacity,
          fromStrokeWidth: src.strokeWidth,
          toStrokeWidth: dst.strokeWidth,
          fromNonScalingStroke: src.nonScalingStroke,
          toNonScalingStroke: dst.nonScalingStroke,
          fromOpacity: src.opacity,
          toOpacity: dst.opacity,
          fillRule: dst.fillRule,
          strokeCap: _chooseStrokeCap(src, dst),
          strokeJoin: _chooseStrokeJoin(src, dst),
          strokeMiterLimit: dst.hasStroke
              ? dst.strokeMiterLimit
              : src.strokeMiterLimit,
          paintOrder: dst.hasStroke || dst.hasFill
              ? dst.paintOrder
              : src.paintOrder,
          blendMode: dst.blendMode != BlendMode2D.srcOver
              ? dst.blendMode
              : src.blendMode,
          fromDefaultColor: src.defaultCurrentColor,
          toDefaultColor: dst.defaultCurrentColor,
          fromId: src.id,
          toId: dst.id,
          fromClasses: src.classes,
          toClasses: dst.classes,
          fromRole: src.semanticRole,
          toRole: dst.semanticRole,
          fromRank: src.layerRank,
          toRank: dst.layerRank,
          id: dst.id ?? src.id,
          isMatched: true,
          isDeparting: false,
        ),
      );
    } else if (fi != null) {
      final src = fromLayers[fi];
      final collapseTarget = _nearestLayerCentroid(src.centroid, toLayers);
      final collapsedShape = _collapsedShapeFrom(src.shape, collapseTarget);
      final plan = buildMorphPathPlan(src.shape, collapsedShape);
      if (src.contourVelocities != null) {
        velocityPairs.add((src, plan));
      }
      pairs.add(
        _MorphLayerPair(
          pathPlan: plan,
          fromFill: src.fill,
          toFill: src.fill,
          fromFillOpacity: src.fillOpacity,
          toFillOpacity: src.fillOpacity,
          fromStroke: src.stroke,
          toStroke: src.stroke,
          fromStrokeOpacity: src.strokeOpacity,
          toStrokeOpacity: src.strokeOpacity,
          fromStrokeWidth: src.strokeWidth,
          toStrokeWidth: 0.0,
          fromNonScalingStroke: src.nonScalingStroke,
          toNonScalingStroke: src.nonScalingStroke,
          fromOpacity: src.opacity,
          toOpacity: 0.0,
          fillRule: src.fillRule,
          strokeCap: src.strokeCap,
          strokeJoin: src.strokeJoin,
          strokeMiterLimit: src.strokeMiterLimit,
          paintOrder: src.paintOrder,
          blendMode: src.blendMode,
          fromDefaultColor: src.defaultCurrentColor,
          toDefaultColor: src.defaultCurrentColor,
          fromId: src.id,
          toId: src.id,
          fromClasses: src.classes,
          toClasses: src.classes,
          fromRole: src.semanticRole,
          toRole: src.semanticRole,
          fromRank: src.layerRank,
          toRank: src.layerRank,
          id: src.id,
          isMatched: false,
          isDeparting: true,
        ),
      );
    } else if (ti != null) {
      final dst = toLayers[ti];
      final emergeOrigin = _nearestLayerCentroid(dst.centroid, fromLayers);
      final collapsedShape = _collapsedShapeFrom(dst.shape, emergeOrigin);
      pairs.add(
        _MorphLayerPair(
          pathPlan: buildMorphPathPlan(collapsedShape, dst.shape),
          fromFill: dst.fill,
          toFill: dst.fill,
          fromFillOpacity: dst.fillOpacity,
          toFillOpacity: dst.fillOpacity,
          fromStroke: dst.stroke,
          toStroke: dst.stroke,
          fromStrokeOpacity: dst.strokeOpacity,
          toStrokeOpacity: dst.strokeOpacity,
          fromStrokeWidth: 0.0,
          toStrokeWidth: dst.strokeWidth,
          fromNonScalingStroke: dst.nonScalingStroke,
          toNonScalingStroke: dst.nonScalingStroke,
          fromOpacity: 0.0,
          toOpacity: dst.opacity,
          fillRule: dst.fillRule,
          strokeCap: dst.strokeCap,
          strokeJoin: dst.strokeJoin,
          strokeMiterLimit: dst.strokeMiterLimit,
          paintOrder: dst.paintOrder,
          blendMode: dst.blendMode,
          fromDefaultColor: dst.defaultCurrentColor,
          toDefaultColor: dst.defaultCurrentColor,
          fromId: dst.id,
          toId: dst.id,
          fromClasses: dst.classes,
          toClasses: dst.classes,
          fromRole: dst.semanticRole,
          toRole: dst.semanticRole,
          fromRank: dst.layerRank,
          toRank: dst.layerRank,
          id: dst.id,
          isMatched: false,
          isDeparting: false,
        ),
      );
    }
  }

  // Scene-level rigid-block alignment: when multiple matched layers move as
  // one rigid similarity transform (e.g. rotating a multi-layer arrow or pause
  // icon), lock their trajectories together so pieces never detach mid-turn.
  if (matchedRigidItems.length > 1) {
    applyMorphGlobalAlignment(matchedRigidItems);
  }

  final projectedVelocity = velocityPairs.isEmpty
      ? 0.0
      : _computeProjectedVelocity(velocityPairs);

  return (pairs, projectedVelocity);
}

List<Float64List> _sampleContourVelocities(
  MorphPathPlan plan,
  double t,
  double scalarVelocity,
) {
  const dt = 1e-3;
  final tMinus = (t - dt).clamp(-0.25, 1.25).toDouble();
  final tPlus = (t + dt).clamp(-0.25, 1.25).toDouble();
  final span = tPlus - tMinus;
  if (span <= 1e-9) {
    return <Float64List>[
      for (final item in plan.items) Float64List(item.source.length),
    ];
  }
  final p0 = plan.interpolatedCopy(tMinus);
  final p1 = plan.interpolatedCopy(tPlus);
  final factor = scalarVelocity / span;
  return <Float64List>[
    for (var i = 0; i < p0.length; i++)
      () {
        final a = p0[i];
        final b = p1[i];
        final v = Float64List(a.length);
        for (var k = 0; k < a.length; k++) {
          v[k] = (b[k] - a[k]) * factor;
        }
        return v;
      }(),
  ];
}

double _computeProjectedVelocity(
  List<(_MorphLayer, MorphPathPlan)> velocityPairs,
) {
  const dt = 1e-3;
  var dot = 0.0;
  var normSq = 0.0;
  for (final (srcLayer, nextPlan) in velocityPairs) {
    final velocities = srcLayer.contourVelocities;
    if (velocities == null) continue;
    final p0 = nextPlan.interpolatedCopy(0.0);
    final p1 = nextPlan.interpolatedCopy(dt);
    final count = math.min(velocities.length, p0.length);
    for (var c = 0; c < count; c++) {
      final v = velocities[c];
      final a = p0[c];
      final b = p1[c];
      if (v.length != a.length) continue;
      final weight = 1.0 / (a.length ~/ 2);
      for (var k = 0; k < a.length; k++) {
        final d = (b[k] - a[k]) / dt;
        dot += weight * v[k] * d;
        normSq += weight * d * d;
      }
    }
  }
  if (normSq <= 1e-9) return 0.0;
  final projected = dot / normSq;
  return projected.isFinite ? projected : 0.0;
}

double _layerPairCost(
  _MorphLayer src,
  _MorphLayer dst,
  int fromOrderNorm,
  int toOrderNorm,
) {
  final dx = src.centroid.$1 - dst.centroid.$1;
  final dy = src.centroid.$2 - dst.centroid.$2;
  final centroidDist = math.sqrt(dx * dx + dy * dy);

  final srcDiag = math.sqrt(
    src.bounds.width * src.bounds.width + src.bounds.height * src.bounds.height,
  );
  final dstDiag = math.sqrt(
    dst.bounds.width * dst.bounds.width + dst.bounds.height * dst.bounds.height,
  );
  final sizeDiff = (srcDiag - dstDiag).abs();

  var rolePenalty = 0.0;
  if (src.hasFill != dst.hasFill) rolePenalty += 0.45;
  if (src.hasStroke != dst.hasStroke) rolePenalty += 0.45;
  if (src.isAllClosed != dst.isAllClosed) rolePenalty += 0.6;

  final perimRatio = _perimeterRatio(src, dst);
  final perimPenalty = 0.25 * math.log(perimRatio);

  final srcColor = src.hasFill
      ? src.fill.representativeColor
      : src.stroke.representativeColor;
  final dstColor = dst.hasFill
      ? dst.fill.representativeColor
      : dst.stroke.representativeColor;
  final colorDist = (srcColor != null && dstColor != null)
      ? _normalizedColorDistance(srcColor, dstColor)
      : 0.0;

  // Penalize pairing faint ghost layers from interrupted transitions onto
  // full-opacity target layers when strong visible source layers are available.
  final opacityDiff = (src.opacity - dst.opacity).abs();

  final orderDiff =
      (src.orderIndex / fromOrderNorm - dst.orderIndex / toOrderNorm).abs();

  return centroidDist +
      0.45 * sizeDiff +
      rolePenalty +
      perimPenalty +
      0.25 * colorDist +
      0.6 * opacityDiff +
      0.1 * orderDiff;
}

double _perimeterRatio(_MorphLayer a, _MorphLayer b) {
  final pa = math.max(1e-4, a.perimeter);
  final pb = math.max(1e-4, b.perimeter);
  return pa >= pb ? pa / pb : pb / pa;
}

/// Rejects visually unnatural automatic pairings (such as stretching a tiny
/// open sun ray 20x into a giant closed shield outline) so each side instead
/// shrinks/expands cleanly. Explicit `#id` pairings bypass this check.
bool _shouldRejectPair(_MorphLayer src, _MorphLayer dst) {
  final ratio = _perimeterRatio(src, dst);
  // Open <-> closed mismatch with a large size jump produces pinched blobs.
  if (src.isAllClosed != dst.isAllClosed && ratio > 3.5) {
    return true;
  }
  // Extreme scale jump between unrelated fragments (e.g. tiny accent -> main
  // shape) looks much cleaner as dissolve + emerge than 8x stretching.
  if (ratio > 6.5) {
    return true;
  }
  return false;
}

StrokeCap2D _chooseStrokeCap(_MorphLayer src, _MorphLayer dst) {
  if (!dst.hasStroke) return src.strokeCap;
  if (!src.hasStroke) return dst.strokeCap;
  // Closed loops have no open caps, so keep the open side's cap style to avoid
  // abruptly chopping round ends into flat butt caps at t > 0.
  if (dst.isAllClosed && !src.isAllClosed) return src.strokeCap;
  if (src.isAllClosed && !dst.isAllClosed) return dst.strokeCap;
  if (src.strokeCap == StrokeCap2D.round ||
      dst.strokeCap == StrokeCap2D.round) {
    return StrokeCap2D.round;
  }
  return dst.strokeCap;
}

StrokeJoin2D _chooseStrokeJoin(_MorphLayer src, _MorphLayer dst) {
  if (!dst.hasStroke) return src.strokeJoin;
  if (!src.hasStroke) return dst.strokeJoin;
  if (src.strokeJoin == StrokeJoin2D.round ||
      dst.strokeJoin == StrokeJoin2D.round) {
    return StrokeJoin2D.round;
  }
  return dst.strokeJoin;
}

(double, double) _nearestLayerCentroid(
  (double, double) origin,
  List<_MorphLayer> candidates,
) {
  if (candidates.isEmpty) return origin;
  var best = candidates.first.centroid;
  var bestDistSq = double.infinity;
  for (final candidate in candidates) {
    final dx = candidate.centroid.$1 - origin.$1;
    final dy = candidate.centroid.$2 - origin.$2;
    final dSq = dx * dx + dy * dy;
    if (dSq < bestDistSq) {
      bestDistSq = dSq;
      best = candidate.centroid;
    }
  }
  return best;
}

MorphShape _collapsedShapeFrom(MorphShape template, (double, double) point) {
  final contours = <MorphSampledContour>[];
  for (final c in template.contours) {
    final pts = Float64List(c.points.length);
    for (var i = 0; i < pts.length; i += 2) {
      pts[i] = point.$1;
      pts[i + 1] = point.$2;
    }
    contours.add(
      MorphSampledContour(
        pts,
        isClosed: c.isClosed,
        signedArea: 0.0,
        depth: c.depth,
        parent: c.parent,
        isHole: c.isHole,
      ),
    );
  }
  return MorphShape(contours, fillRule: template.fillRule);
}

FastSvgNodeOverride? _resolveLayerOverride(
  String? id,
  List<String> classes,
  FastSvgDrawContext context,
) {
  if (context.idOverrides.isEmpty && context.classOverrides.isEmpty) {
    return null;
  }
  FastSvgNodeOverride? merged;
  if (context.classOverrides.isNotEmpty && classes.isNotEmpty) {
    for (final cls in classes) {
      final ov = context.classOverrides[cls];
      if (ov != null) {
        merged = merged == null ? ov : merged.merge(ov);
      }
    }
  }
  if (context.idOverrides.isNotEmpty && id != null) {
    final ov = context.idOverrides[id];
    if (ov != null) {
      merged = merged == null ? ov : merged.merge(ov);
    }
  }
  return merged;
}

double _effectiveLayerOpacity(double base, FastSvgNodeOverride? ov) {
  if (ov == null) return base;
  if (ov.visible == false) return 0.0;
  if (ov.opacity case final op?) return (base * op).clamp(0.0, 1.0);
  return base;
}

double _effectiveStrokeWidth(
  double base,
  FastSvgNodeOverride? ov, {
  required double scale,
}) {
  var width = base * scale;
  if (ov != null) {
    if (ov.strokeWidth case final explicit?) {
      width = explicit * scale;
    }
    if (ov.strokeWidthScale case final factor?) {
      width *= factor;
    }
  }
  return width;
}

_MorphPaint _snapshotPaint(
  FastSvgDrawContext context,
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  Color32? fromOverride,
  Color32? toOverride,
  SvgSemanticRole? fromRole,
  SvgSemanticRole? toRole,
  int fromRank,
  int toRank,
  double t,
) {
  if (fromOverride == null && toOverride == null && context.palette == null) {
    if (from.gradient != null || to.gradient != null) {
      final snapGrad = _snapshotGradient(
        from,
        to,
        fromDefault,
        toDefault,
        t,
        context,
      );
      if (snapGrad != null) {
        return _MorphPaint(
          color: _resolveInterpolatedColor(
            from,
            to,
            fromDefault,
            toDefault,
            t,
            context,
          ),
          gradient: snapGrad,
        );
      }
    }
    if (from.tokenName != null &&
        from.tokenName == to.tokenName &&
        from.fallbackColor == to.fallbackColor &&
        from.usesCurrentColor == to.usesCurrentColor) {
      return from;
    }
    if (from.usesCurrentColor &&
        to.usesCurrentColor &&
        from.tokenName == null &&
        to.tokenName == null) {
      return const _MorphPaint(usesCurrentColor: true);
    }
  }
  return _MorphPaint(
    color: _resolveInterpolatedLayerColor(
      from,
      to,
      fromDefault,
      toDefault,
      fromOverride,
      toOverride,
      fromRole,
      toRole,
      fromRank,
      toRank,
      t,
      context,
    ),
  );
}

Color32? _resolveSingleLayerColor(
  _MorphPaint paint,
  Color32 defaultColor,
  Color32? overrideColor,
  SvgSemanticRole? role,
  int rank,
  FastSvgDrawContext context,
) {
  if (overrideColor != null) return overrideColor;
  if (!paint.isVisible) return null;
  if (context.palette case final pal?) {
    final resolved = paint.resolve(context, defaultColor);
    final baseAlpha = resolved != null ? ((resolved.argb >>> 24) & 0xFF) : 255;
    return pal.resolve(role, rank, baseAlpha);
  }
  return paint.resolve(context, defaultColor);
}

Color32? _resolveInterpolatedLayerColor(
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  Color32? fromOverride,
  Color32? toOverride,
  SvgSemanticRole? fromRole,
  SvgSemanticRole? toRole,
  int fromRank,
  int toRank,
  double t,
  FastSvgDrawContext context,
) {
  final c0 = _resolveSingleLayerColor(
    from,
    fromDefault,
    fromOverride,
    fromRole,
    fromRank,
    context,
  );
  final c1 = _resolveSingleLayerColor(
    to,
    toDefault,
    toOverride,
    toRole,
    toRank,
    context,
  );
  if (c0 == null && c1 == null) return null;
  if (c0 == null) return c1;
  if (c1 == null) return c0;
  if (c0 == c1) return c0;
  return _lerpColor32(c0, c1, t);
}

Color32? _resolveInterpolatedColor(
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  double t,
  FastSvgDrawContext context,
) {
  final c0 = from.resolve(context, fromDefault);
  final c1 = to.resolve(context, toDefault);
  if (c0 == null && c1 == null) return null;
  if (c0 == null) return c1;
  if (c1 == null) return c0;
  if (c0 == c1) return c0;
  return _lerpColor32(c0, c1, t);
}

List<double> _mergeStopOffsets(
  List<_MorphGradientStop> a,
  List<_MorphGradientStop> b,
) {
  final merged = <double>[
    for (final s in a) s.offset,
    for (final s in b) s.offset,
  ]..sort();
  final unique = <double>[];
  for (final offset in merged) {
    if (unique.isEmpty || (offset - unique.last).abs() > 1e-4) {
      unique.add(offset.clamp(0.0, 1.0));
    }
  }
  if (unique.isEmpty) return const <double>[0.0, 1.0];
  if (unique.length == 1) {
    return <double>[0.0, 1.0];
  }
  return unique;
}

_MorphGradient? _snapshotGradient(
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  double t,
  FastSvgDrawContext context,
) {
  final g0 = from.gradient;
  final g1 = to.gradient;
  if (g0 == null && g1 == null) return null;
  if (g0 != null && g1 != null && g0.isRadial != g1.isRadial) {
    return t < 0.5 ? g0 : g1;
  }
  final ref = g1 ?? g0!;
  final offsets = (g0 != null && g1 != null)
      ? _mergeStopOffsets(g0.stops, g1.stops)
      : _mergeStopOffsets(ref.stops, const <_MorphGradientStop>[]);

  final solid0 = g0 == null ? from.resolve(context, fromDefault) : null;
  final solid1 = g1 == null ? to.resolve(context, toDefault) : null;

  final stops = <_MorphGradientStop>[];
  for (final off in offsets) {
    final c0 = g0 != null
        ? g0.evaluateAt(off, context, fromDefault)
        : (solid0 ?? g1!.evaluateAt(off, context, toDefault));
    final c1 = g1 != null
        ? g1.evaluateAt(off, context, toDefault)
        : (solid1 ?? g0!.evaluateAt(off, context, fromDefault));
    stops.add(
      _MorphGradientStop(
        offset: off,
        paint: _MorphPaint(color: _lerpColor32(c0, c1, t)),
        opacity: 1.0,
      ),
    );
  }
  final a = g0 ?? g1!;
  final b = g1 ?? g0!;
  return _MorphGradient(
    isRadial: ref.isRadial,
    units: a.units == b.units ? a.units : (t < 0.5 ? a.units : b.units),
    tileMode: t < 0.5 ? a.tileMode : b.tileMode,
    stops: stops,
    x1: _lerp(a.x1, b.x1, t),
    y1: _lerp(a.y1, b.y1, t),
    x2: _lerp(a.x2, b.x2, t),
    y2: _lerp(a.y2, b.y2, t),
    cx: _lerp(a.cx, b.cx, t),
    cy: _lerp(a.cy, b.cy, t),
    r: math.max(1e-6, _lerp(a.r, b.r, t)),
    fx: _lerp(a.fx, b.fx, t),
    fy: _lerp(a.fy, b.fy, t),
    fr: math.max(0.0, _lerp(a.fr, b.fr, t)),
    transform: t < 0.5 ? a.transform : b.transform,
  );
}

VectorGradient? _resolveInterpolatedGradient(
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  double t,
  double opacity,
  FastSvgDrawContext context,
  VectorPath path,
  Affine2D boxXf,
) {
  final g0 = from.gradient;
  final g1 = to.gradient;
  if (g0 == null && g1 == null) return null;

  // Map both endpoints' gradient coordinates into destination canvas space so
  // even mixed objectBoundingBox <-> userSpaceOnUse gradients morph smoothly.
  Rect2D? cachedBounds;
  Rect2D bounds() => cachedBounds ??= path.getBounds();

  ({
    Offset2D start,
    Offset2D end,
    Offset2D center,
    double radius,
    Offset2D focal,
    double focalRadius,
  })
  resolveGeom(_MorphGradient g) {
    if (g.units == SvgUnits.objectBoundingBox) {
      final b = bounds();
      final bw = b.width > 1e-9 ? b.width : 1.0;
      final bh = b.height > 1e-9 ? b.height : 1.0;
      var xf = Affine2D(bw, 0, 0, bh, b.left, b.top);
      if (g.transform case final gt?) {
        xf = xf * gt;
      }
      final s = xf.transformPoint(Offset2D(g.x1, g.y1));
      final e = xf.transformPoint(Offset2D(g.x2, g.y2));
      final c = xf.transformPoint(Offset2D(g.cx, g.cy));
      final f = xf.transformPoint(Offset2D(g.fx, g.fy));
      final sc = _averageAffineScale(xf);
      return (
        start: s,
        end: e,
        center: c,
        radius: math.max(1e-4, g.r * sc),
        focal: f,
        focalRadius: math.max(0.0, g.fr * sc),
      );
    }
    final s = boxXf.transformPoint(Offset2D(g.x1, g.y1));
    final e = boxXf.transformPoint(Offset2D(g.x2, g.y2));
    final c = boxXf.transformPoint(Offset2D(g.cx, g.cy));
    final f = boxXf.transformPoint(Offset2D(g.fx, g.fy));
    final sc = _averageAffineScale(boxXf);
    return (
      start: s,
      end: e,
      center: c,
      radius: math.max(1e-4, g.r * sc),
      focal: f,
      focalRadius: math.max(0.0, g.fr * sc),
    );
  }

  final ref = g1 ?? g0!;
  final useRadial = (g0 != null && g1 != null && g0.isRadial != g1.isRadial)
      ? (t < 0.5 ? g0.isRadial : g1.isRadial)
      : ref.isRadial;
  final tileMode = (g0 != null && g1 != null)
      ? (t < 0.5 ? g0.tileMode : g1.tileMode)
      : ref.tileMode;

  final offsets = (g0 != null && g1 != null)
      ? _mergeStopOffsets(g0.stops, g1.stops)
      : _mergeStopOffsets(ref.stops, const <_MorphGradientStop>[]);
  final solid0 = g0 == null ? from.resolve(context, fromDefault) : null;
  final solid1 = g1 == null ? to.resolve(context, toDefault) : null;

  final colors = <Color32>[];
  var anyVisible = false;
  for (final off in offsets) {
    final c0 = g0 != null
        ? g0.evaluateAt(off, context, fromDefault)
        : (solid0 ?? g1!.evaluateAt(off, context, toDefault));
    final c1 = g1 != null
        ? g1.evaluateAt(off, context, toDefault)
        : (solid1 ?? g0!.evaluateAt(off, context, fromDefault));
    final col = _multiplyAlpha(_lerpColor32(c0, c1, t), opacity);
    if ((col.argb >>> 24) > 0) anyVisible = true;
    colors.add(col);
  }
  if (!anyVisible) return null;

  final geom0 = resolveGeom(g0 ?? g1!);
  final geom1 = resolveGeom(g1 ?? g0!);

  if (useRadial) {
    final cx = _lerp(geom0.center.dx, geom1.center.dx, t);
    final cy = _lerp(geom0.center.dy, geom1.center.dy, t);
    final r = math.max(1e-4, _lerp(geom0.radius, geom1.radius, t));
    final fx = _lerp(geom0.focal.dx, geom1.focal.dx, t);
    final fy = _lerp(geom0.focal.dy, geom1.focal.dy, t);
    final fr = math.max(0.0, _lerp(geom0.focalRadius, geom1.focalRadius, t));
    final hasFocal = (fx - cx).abs() > 1e-6 || (fy - cy).abs() > 1e-6 || fr > 0;
    return VectorGradient.radial(
      Offset2D(cx, cy),
      r,
      colors,
      offsets,
      tileMode: tileMode,
      focal: hasFocal ? Offset2D(fx, fy) : null,
      focalRadius: hasFocal ? fr : 0.0,
    );
  }

  final sx = _lerp(geom0.start.dx, geom1.start.dx, t);
  final sy = _lerp(geom0.start.dy, geom1.start.dy, t);
  final ex = _lerp(geom0.end.dx, geom1.end.dx, t);
  final ey = _lerp(geom0.end.dy, geom1.end.dy, t);
  if ((ex - sx).abs() <= 1e-9 && (ey - sy).abs() <= 1e-9) {
    return null;
  }
  return VectorGradient.linear(
    Offset2D(sx, sy),
    Offset2D(ex, ey),
    colors,
    offsets,
    tileMode: tileMode,
  );
}

// Precomputed 8-bit sRGB -> linear light LUT (avoids pow() on every channel).
final Float64List _srgbToLinearLut = () {
  final lut = Float64List(256);
  for (var i = 0; i < 256; i++) {
    final s = i / 255.0;
    lut[i] = s <= 0.04045
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }
  return lut;
}();

// Precomputed 4096-entry linear -> 8-bit sRGB LUT (exact 8-bit rounding with
// zero per-frame pow() calls).
final Uint8List _linearToSrgbLut = () {
  final lut = Uint8List(4097);
  for (var i = 0; i <= 4096; i++) {
    final c = i / 4096.0;
    final s = c <= 0.0031308
        ? 12.92 * c
        : 1.055 * math.pow(c, 1.0 / 2.4) - 0.055;
    lut[i] = (s * 255.0).round().clamp(0, 255);
  }
  return lut;
}();

// Precomputed 256-entry cube-root seed LUT on [0, 1] refined by one
// Halley/Newton step for ~10-digit accuracy with zero pow() calls.
final Float64List _cbrtSeedLut = () {
  final lut = Float64List(257);
  for (var i = 0; i <= 256; i++) {
    lut[i] = math.pow(i / 256.0, 1.0 / 3.0).toDouble();
  }
  return lut;
}();

@pragma('vm:prefer-inline')
int _linearToSrgb8(double c) {
  if (c <= 0.0) return 0;
  if (c >= 1.0) return 255;
  return _linearToSrgbLut[(c * 4096.0 + 0.5).toInt()];
}

@pragma('vm:prefer-inline')
double _cbrtUnit(double x) {
  if (x <= 0.0) return 0.0;
  if (x >= 1.0) return 1.0;
  var y = _cbrtSeedLut[(x * 256.0 + 0.5).toInt()];
  if (y == 0.0) y = 0.05;
  y = (2.0 * y + x / (y * y)) * (1.0 / 3.0);
  return (2.0 * y + x / (y * y)) * (1.0 / 3.0);
}

(double, double, double) _rgbToOklab(int r8, int g8, int b8) {
  final r = _srgbToLinearLut[r8];
  final g = _srgbToLinearLut[g8];
  final b = _srgbToLinearLut[b8];
  final l = _cbrtUnit(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrtUnit(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrtUnit(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

/// Perceptual premultiplied-alpha Oklab color interpolation.
///
/// Produces vivid, muddy-free midtones between saturated colors and prevents
/// dark fringes when fading to or from transparent (`0x00000000`).
Color32 _lerpColor32(Color32 a, Color32 b, double t) {
  if (t <= 0.0 || a == b) return a;
  if (t >= 1.0) return b;
  final aa = (a.argb >>> 24) & 0xFF;
  final ba = (b.argb >>> 24) & 0xFF;
  if (aa == 0 && ba == 0) return const Color32(0x00000000);

  // When one endpoint is completely transparent, fade alpha cleanly without
  // pulling chromaticity toward black.
  if (aa == 0) {
    final alpha = (ba * t).round().clamp(0, 255);
    return Color32((alpha << 24) | (b.argb & 0x00FFFFFF));
  }
  if (ba == 0) {
    final alpha = (aa * (1.0 - t)).round().clamp(0, 255);
    return Color32((alpha << 24) | (a.argb & 0x00FFFFFF));
  }

  final (la, oa, ob) = _rgbToOklab(
    (a.argb >>> 16) & 0xFF,
    (a.argb >>> 8) & 0xFF,
    a.argb & 0xFF,
  );
  final (lb, pa, pb) = _rgbToOklab(
    (b.argb >>> 16) & 0xFF,
    (b.argb >>> 8) & 0xFF,
    b.argb & 0xFF,
  );

  final alphaA = aa / 255.0;
  final alphaB = ba / 255.0;
  final alpha = alphaA + (alphaB - alphaA) * t;
  final double labL, labA, labB;
  if (aa == ba) {
    labL = la + (lb - la) * t;
    labA = oa + (pa - oa) * t;
    labB = ob + (pb - ob) * t;
  } else {
    final invAlpha = 1.0 / alpha;
    final wa = alphaA * (1.0 - t) * invAlpha;
    final wb = alphaB * t * invAlpha;
    labL = la * wa + lb * wb;
    labA = oa * wa + pa * wb;
    labB = ob * wa + pb * wb;
  }

  final l_ = labL + 0.3963377774 * labA + 0.2158037573 * labB;
  final m_ = labL - 0.1055613458 * labA - 0.0638541728 * labB;
  final s_ = labL - 0.0894841775 * labA - 1.2914855480 * labB;
  final l = l_ * l_ * l_;
  final m = m_ * m_ * m_;
  final s = s_ * s_ * s_;

  final r = 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s;
  final g = -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s;
  final bl = -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s;

  return Color32.fromARGB(
    (alpha * 255.0).round().clamp(0, 255),
    _linearToSrgb8(r),
    _linearToSrgb8(g),
    _linearToSrgb8(bl),
  );
}

Color32 _multiplyAlpha(Color32 color, double opacity) {
  if (opacity >= 1.0) return color;
  final a = (((color.argb >>> 24) & 0xFF) * opacity).round().clamp(0, 255);
  return Color32((a << 24) | (color.argb & 0x00FFFFFF));
}

double _normalizedColorDistance(Color32 a, Color32 b) {
  final dr = (((a.argb >>> 16) & 0xFF) - ((b.argb >>> 16) & 0xFF)) / 255.0;
  final dg = (((a.argb >>> 8) & 0xFF) - ((b.argb >>> 8) & 0xFF)) / 255.0;
  final db = ((a.argb & 0xFF) - (b.argb & 0xFF)) / 255.0;
  return math.sqrt((dr * dr + dg * dg + db * db) / 3.0);
}

double _averageAffineScale(Affine2D xf) {
  final sx = math.sqrt(xf.a * xf.a + xf.b * xf.b);
  final sy = math.sqrt(xf.c * xf.c + xf.d * xf.d);
  return 0.5 * (sx + sy);
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

(double, double) _shapeCentroid(MorphShape shape) {
  var x = 0.0;
  var y = 0.0;
  var count = 0;
  for (final c in shape.contours) {
    final pts = c.points;
    for (var i = 0; i < pts.length; i += 2) {
      x += pts[i];
      y += pts[i + 1];
      count++;
    }
  }
  return count == 0 ? (0.0, 0.0) : (x / count, y / count);
}

double _shapeArea(MorphShape shape) {
  var total = 0.0;
  for (final c in shape.contours) {
    total += c.signedArea.abs();
  }
  return total;
}

double _shapePerimeter(MorphShape shape) {
  var total = 0.0;
  for (final c in shape.contours) {
    final pts = c.points;
    final n = pts.length ~/ 2;
    final limit = c.isClosed ? n : n - 1;
    for (var i = 0; i < limit; i++) {
      final next = i + 1 == n ? 0 : i + 1;
      final dx = pts[2 * next] - pts[2 * i];
      final dy = pts[2 * next + 1] - pts[2 * i + 1];
      total += math.sqrt(dx * dx + dy * dy);
    }
  }
  return total;
}
