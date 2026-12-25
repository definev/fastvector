import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import '../compiler.dart';
import '../diagnostics.dart';
import '../scene.dart';
import 'morph_contour.dart';
import 'morph_plan.dart';
import 'morph_resample.dart';

/// Resolved solid/token/`currentColor` paint descriptor for a morph layer.
final class _MorphPaint {
  const _MorphPaint({
    this.color,
    this.usesCurrentColor = false,
    this.tokenName,
    this.fallbackColor,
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

  bool get isVisible =>
      color != null ||
      usesCurrentColor ||
      tokenName != null ||
      fallbackColor != null;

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
    required this.shape,
    required this.fill,
    required this.fillOpacity,
    required this.fillRule,
    required this.stroke,
    required this.strokeOpacity,
    required this.strokeWidth,
    required this.strokeCap,
    required this.strokeJoin,
    required this.strokeMiterLimit,
    required this.opacity,
    required this.orderIndex,
    required this.defaultCurrentColor,
  }) : bounds = shape.bounds,
       centroid = _shapeCentroid(shape),
       area = _shapeArea(shape),
       perimeter = _shapePerimeter(shape);

  final String? id;
  final MorphShape shape;
  final _MorphPaint fill;
  final double fillOpacity;
  final FillRule2D fillRule;
  final _MorphPaint stroke;
  final double strokeOpacity;
  final double strokeWidth;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final double opacity;
  final int orderIndex;
  final Color32 defaultCurrentColor;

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
  FastSvgMorphScratch._(this._plan, this._buffers);

  final FastSvgMorphPlan _plan;
  final List<List<Float64List>> _buffers;
  final VectorPaint _fill = VectorPaint();
  final VectorPaint _stroke = VectorPaint()..style = VectorStyle.stroke;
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
    required this.fromOpacity,
    required this.toOpacity,
    required this.fillRule,
    required this.strokeCap,
    required this.strokeJoin,
    required this.strokeMiterLimit,
    required this.fromDefaultColor,
    required this.toDefaultColor,
    required this.id,
  });

  // Retain the complete correspondence for snapshots. Only the draw plan
  // can omit points which are redundant throughout the entire transition.
  late final MorphPathPlan drawPlan = _compactLinearRuns(pathPlan);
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
  final double fromOpacity;
  final double toOpacity;
  final FillRule2D fillRule;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final Color32 fromDefaultColor;
  final Color32 toDefaultColor;
  final String? id;
}

// An evenly sampled open line stays straight throughout interpolation
// when both aligned endpoints have the same uniform parameterization.
bool _uniformLine(Float64List p) {
  final end = p.length - 2;
  final dx = p[end] - p[0], dy = p[end + 1] - p[1];
  for (var i = 2; i < end; i += 2) {
    final t = i / end;
    if ((p[i] - p[0] - t * dx).abs() > 1e-12 ||
        (p[i + 1] - p[1] - t * dy).abs() > 1e-12) {
      return false;
    }
  }
  return true;
}

MorphPathPlan _compactLinearRuns(MorphPathPlan plan) {
  if (plan.items.length != 1) return plan;
  final item = plan.items.single;
  if (item.sourceClosed ||
      item.isClosed ||
      item.source.length <= 4 ||
      !_uniformLine(item.sourceCentered) ||
      !_uniformLine(item.targetInSourceFrame)) {
    return plan;
  }
  Float64List ends(Float64List p) =>
      Float64List.fromList([p[0], p[1], p[p.length - 2], p.last]);
  return MorphPathPlan([
    MorphPathPlanItem(
      source: ends(item.source),
      sourceCentered: ends(item.sourceCentered),
      targetInSourceFrame: ends(item.targetInSourceFrame),
      orientedTarget: ends(item.orientedTarget),
      sourceCentroid: item.sourceCentroid,
      targetCentroid: item.targetCentroid,
      theta: item.theta,
      logScale: item.logScale,
      residual: item.residual,
      isClosed: false,
      sourceClosed: false,
      sourceCollapsed: item.sourceCollapsed,
      targetCollapsed: item.targetCollapsed,
    ),
  ], fillRule: plan.fillRule);
}

/// Reusable, immutable morph plan between two compiled [FastSvgScene]s (or from
/// an interrupted [FastSvgMorphSnapshot] to a new [FastSvgScene]).
///
/// Supports:
/// - Filled and stroked SVGs (both closed loops and open paths)
/// - Multi-layer SVGs with exact `#id` pairing + optimal Hungarian matching
/// - Color, opacity, stroke width, and viewport aspect-ratio interpolation
/// - Exact resting endpoints (`t == 0` and `t == 1` render the original scenes)
/// - Mid-flight interruption via [snapshot] and [FastSvgMorphPlan.fromSnapshot]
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
    final pairs = _buildLayerPairs(fromLayers, toLayers);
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
      usesCurrentColor: from.usesCurrentColor || to.usesCurrentColor,
      pairs: pairs,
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
    final pairs = _buildLayerPairs(snapshot._layers, toLayers);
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
      usesCurrentColor: snapshot.usesCurrentColor || to.usesCurrentColor,
      pairs: pairs,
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
    required this.usesCurrentColor,
    required List<_MorphLayerPair> pairs,
  }) : _fromNormWidth = fromNormWidth,
       _fromNormHeight = fromNormHeight,
       _toNormWidth = toNormWidth,
       _toNormHeight = toNormHeight,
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
  final List<_MorphLayerPair> _pairs;

  /// Whether either endpoint references `currentColor`.
  final bool usesCurrentColor;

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
  FastSvgMorphScratch createScratch() =>
      FastSvgMorphScratch._(this, <List<Float64List>>[
        for (final pair in _pairs) pair.drawPlan.allocateOutput(),
      ]);

  /// Freezes the interpolated visual state at [t] so a running animation can
  /// be interrupted and retargeted via [FastSvgMorphPlan.fromSnapshot].
  /// Pass the same [context] used for drawing to capture runtime colors.
  FastSvgMorphSnapshot snapshot(
    double t, {
    FastSvgDrawContext context = const FastSvgDrawContext(),
  }) {
    if (!t.isFinite) {
      throw ArgumentError.value(t, 't', 'Must be finite');
    }
    final clampedStyleT = t.clamp(0.0, 1.0).toDouble();
    final layers = <_MorphLayer>[];
    var snapshotUsesCurrent = false;

    for (var i = 0; i < _pairs.length; i++) {
      final pair = _pairs[i];
      final opacity = _lerp(pair.fromOpacity, pair.toOpacity, clampedStyleT);
      if (opacity <= 1e-4) continue;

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
      final strokeWidth = _lerp(
        pair.fromStrokeWidth,
        pair.toStrokeWidth,
        clampedStyleT,
      );

      final fillPaint = _snapshotPaint(
        context,
        pair.fromFill,
        pair.toFill,
        pair.fromDefaultColor,
        pair.toDefaultColor,
        clampedStyleT,
      );
      final strokePaint = _snapshotPaint(
        context,
        pair.fromStroke,
        pair.toStroke,
        pair.fromDefaultColor,
        pair.toDefaultColor,
        clampedStyleT,
      );
      if (fillPaint.usesCurrentColor || strokePaint.usesCurrentColor) {
        snapshotUsesCurrent = true;
      }

      layers.add(
        _MorphLayer(
          id: pair.id,
          shape: pair.pathPlan.snapshot(t),
          fill: fillPaint,
          fillOpacity: fillOpacity,
          fillRule: pair.fillRule,
          stroke: strokePaint,
          strokeOpacity: strokeOpacity,
          strokeWidth: strokeWidth,
          strokeCap: pair.strokeCap,
          strokeJoin: pair.strokeJoin,
          strokeMiterLimit: pair.strokeMiterLimit,
          opacity: opacity,
          orderIndex: i,
          defaultCurrentColor: _lerpColor32(
            pair.fromDefaultColor,
            pair.toDefaultColor,
            clampedStyleT,
          ),
        ),
      );
    }

    return FastSvgMorphSnapshot._(
      width: widthAt(t),
      height: heightAt(t),
      normWidth: _normWidthAt(t),
      normHeight: _normHeightAt(t),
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
      canvas.saveLayer(
        target,
        VectorPaint()
          ..colorFilter = VectorColorFilter.mode(
            context.tint!,
            BlendMode2D.srcIn,
          ),
      );
    }

    final boxXf = toScene.preserveAspectRatio.computeTransform(
      Rect2D.fromLTWH(0, 0, normW, normH),
      target,
    );
    final viewportScale = _averageAffineScale(boxXf);
    final path = activeScratch._obtainPath(canvas.paths);
    final strokeScale = context.strokeWidthScale * viewportScale;

    try {
      for (var i = 0; i < _pairs.length; i++) {
        final pair = _pairs[i];
        final layerOpacity = _lerp(pair.fromOpacity, pair.toOpacity, styleT);
        if (layerOpacity <= 1e-4) continue;

        final fillOpacity =
            _lerp(pair.fromFillOpacity, pair.toFillOpacity, styleT) *
            layerOpacity;
        final strokeOpacity =
            _lerp(pair.fromStrokeOpacity, pair.toStrokeOpacity, styleT) *
            layerOpacity;
        final strokeWidth =
            _lerp(pair.fromStrokeWidth, pair.toStrokeWidth, styleT) *
            strokeScale;
        final drawFill = fillOpacity > 1e-4;
        final drawStroke = strokeOpacity > 1e-4 && strokeWidth >= 0.25;
        if (!drawFill && !drawStroke) continue;

        final buffers = activeScratch._buffers[i];
        final drawPlan = pair.drawPlan;
        final line =
            !drawFill &&
            canvas is VectorLineCanvas &&
            buffers.length == 1 &&
            buffers.single.length == 4 &&
            !drawPlan.items.single.isClosed;
        if (line) {
          drawPlan.interpolate(t, buffers, transform: boxXf);
          final pts = buffers.single;
          final dx = pts[2] - pts[0], dy = pts[3] - pts[1];
          final lengthSq = dx * dx + dy * dy;
          final item = drawPlan.items.single;
          if (lengthSq <= 1e-12 ||
              ((item.sourceCollapsed || item.targetCollapsed) &&
                  lengthSq < .75 * .75)) {
            continue;
          }
        } else {
          final hasGeometry = pair.drawPlan.writeToPath(
            t,
            path,
            scratch: buffers,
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
            minTotalLength: drawFill ? 0.0 : 0.75,
            skipCollapsedDegenerate: !drawFill,
          );
          if (!hasGeometry) continue;
        }

        // Fill pass.
        if (drawFill) {
          final fillColor = _resolveInterpolatedColor(
            pair.fromFill,
            pair.toFill,
            pair.fromDefaultColor,
            pair.toDefaultColor,
            styleT,
            context,
          );
          if (fillColor != null) {
            final finalColor = _multiplyAlpha(fillColor, fillOpacity);
            if ((finalColor.argb >>> 24) > 0) {
              activeScratch._fill.color = finalColor;
              canvas.drawBezierPath(path, activeScratch._fill);
            }
          }
        }

        // Stroke pass.
        if (drawStroke) {
          final strokeColor = _resolveInterpolatedColor(
            pair.fromStroke,
            pair.toStroke,
            pair.fromDefaultColor,
            pair.toDefaultColor,
            styleT,
            context,
          );
          if (strokeColor != null) {
            final finalColor = _multiplyAlpha(strokeColor, strokeOpacity);
            if ((finalColor.argb >>> 24) > 0) {
              activeScratch._stroke
                ..color = finalColor
                ..strokeWidth = strokeWidth
                ..strokeCap = pair.strokeCap
                ..strokeJoin = pair.strokeJoin
                ..strokeMiterLimit = pair.strokeMiterLimit;
              if (line) {
                final pts = buffers.single;
                (canvas as VectorLineCanvas).drawStrokeLine(
                  pts[0],
                  pts[1],
                  pts[2],
                  pts[3],
                  activeScratch._stroke,
                );
              } else {
                canvas.drawBezierPath(path, activeScratch._stroke);
              }
            }
          }
        }
      }
    } finally {
      if (hasTint) canvas.restore();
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

  void walk(List<SvgNode> nodes, Affine2D ctm, double opacity) {
    for (final node in nodes) {
      final nodeOpacity = opacity * node.opacity;
      if (nodeOpacity <= 0) continue;
      final localCtm = node.transform != null ? ctm * node.transform! : ctm;

      switch (node) {
        case SvgGroupNode():
          walk(node.children, localCtm, nodeOpacity);
        case SvgShapeNode():
          if (!node.visible) continue;
          if (node.geometryIndex < 0 ||
              node.geometryIndex >= scene.geometries.length) {
            continue;
          }
          final geom = scene.geometries[node.geometryIndex];
          final fill = _resolveScenePaint(scene, node.fill);
          final stroke = _resolveScenePaint(scene, node.stroke);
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

          final contours = extractMorphContours(
            geom,
            transform: localCtm,
            forceClosed: hasFill && !hasStroke,
          );
          if (contours.isEmpty) continue;

          final avgScale = _averageAffineScale(localCtm);
          final scaledStrokeWidth = hasStroke
              ? node.strokeWidth * avgScale
              : 0.0;
          final nodeId = (node.id != null && node.id!.isNotEmpty)
              ? node.id
              : null;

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
                  shape: shape,
                  fill: _MorphPaint.none,
                  fillOpacity: 0.0,
                  fillRule: node.fillRule,
                  stroke: stroke,
                  strokeOpacity: node.strokeOpacity,
                  strokeWidth: scaledStrokeWidth,
                  strokeCap: node.strokeCap,
                  strokeJoin: node.strokeJoin,
                  strokeMiterLimit: node.strokeMiterLimit,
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
              shape: shape,
              fill: fill,
              fillOpacity: hasFill ? node.fillOpacity : 0.0,
              fillRule: node.fillRule,
              stroke: stroke,
              strokeOpacity: hasStroke ? node.strokeOpacity : 0.0,
              strokeWidth: scaledStrokeWidth,
              strokeCap: node.strokeCap,
              strokeJoin: node.strokeJoin,
              strokeMiterLimit: node.strokeMiterLimit,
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

  walk(scene.children, normRootXf, 1.0);
  return (normW, normH, layers);
}

_MorphPaint _resolveScenePaint(FastSvgScene scene, SvgPaintSource source) {
  return switch (source) {
    SvgNoPaint() => _MorphPaint.none,
    SvgSolidPaint(:final color) => _MorphPaint(color: color),
    SvgCurrentColorPaint(:final localColor) =>
      localColor != null
          ? _MorphPaint(color: localColor)
          : const _MorphPaint(usesCurrentColor: true),
    SvgTokenPaint(:final tokenName, :final fallback) => () {
      final fb = _resolveScenePaint(scene, fallback);
      final defaultToken = scene.defaultTokens[tokenName];
      return _MorphPaint(
        tokenName: tokenName,
        usesCurrentColor: defaultToken == null && fb.usesCurrentColor,
        fallbackColor: defaultToken ?? fb.representativeColor,
        color: defaultToken ?? fb.color,
      );
    }(),
    SvgGradientPaint(:final gradientIndex) => () {
      if (gradientIndex < 0 || gradientIndex >= scene.gradients.length) {
        return _MorphPaint.none;
      }
      final grad = scene.gradients[gradientIndex];
      if (grad.stops.isEmpty) return _MorphPaint.none;
      return _MorphPaint(color: _averageGradientColor(grad));
    }(),
    SvgPatternPaint() => _MorphPaint.none,
    SvgContextPaint() => const _MorphPaint(usesCurrentColor: true),
  };
}

Color32 _averageGradientColor(SvgGradientDef grad) {
  var a = 0.0, r = 0.0, g = 0.0, b = 0.0;
  for (final stop in grad.stops) {
    final argb = stop.color.argb;
    final sa = ((argb >>> 24) & 0xFF) * stop.opacity;
    a += sa;
    r += (argb >>> 16) & 0xFF;
    g += (argb >>> 8) & 0xFF;
    b += argb & 0xFF;
  }
  final n = grad.stops.length;
  return Color32.fromARGB(
    (a / n).round().clamp(0, 255),
    (r / n).round().clamp(0, 255),
    (g / n).round().clamp(0, 255),
    (b / n).round().clamp(0, 255),
  );
}

List<_MorphLayerPair> _buildLayerPairs(
  List<_MorphLayer> fromLayers,
  List<_MorphLayer> toLayers,
) {
  if (fromLayers.isEmpty && toLayers.isEmpty) return const <_MorphLayerPair>[];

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
  for (final (fi, ti) in matched) {
    if (fi != null && ti != null) {
      final src = fromLayers[fi];
      final dst = toLayers[ti];
      pairs.add(
        _MorphLayerPair(
          pathPlan: buildMorphPathPlan(src.shape, dst.shape),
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
          fromOpacity: src.opacity,
          toOpacity: dst.opacity,
          fillRule: dst.fillRule,
          strokeCap: _chooseStrokeCap(src, dst),
          strokeJoin: _chooseStrokeJoin(src, dst),
          strokeMiterLimit: dst.hasStroke
              ? dst.strokeMiterLimit
              : src.strokeMiterLimit,
          fromDefaultColor: src.defaultCurrentColor,
          toDefaultColor: dst.defaultCurrentColor,
          id: dst.id ?? src.id,
        ),
      );
    } else if (fi != null) {
      final src = fromLayers[fi];
      final collapseTarget = _nearestLayerCentroid(src.centroid, toLayers);
      final collapsedShape = _collapsedShapeFrom(src.shape, collapseTarget);
      pairs.add(
        _MorphLayerPair(
          pathPlan: buildMorphPathPlan(src.shape, collapsedShape),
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
          fromOpacity: src.opacity,
          toOpacity: 0.0,
          fillRule: src.fillRule,
          strokeCap: src.strokeCap,
          strokeJoin: src.strokeJoin,
          strokeMiterLimit: src.strokeMiterLimit,
          fromDefaultColor: src.defaultCurrentColor,
          toDefaultColor: src.defaultCurrentColor,
          id: src.id,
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
          fromOpacity: 0.0,
          toOpacity: dst.opacity,
          fillRule: dst.fillRule,
          strokeCap: dst.strokeCap,
          strokeJoin: dst.strokeJoin,
          strokeMiterLimit: dst.strokeMiterLimit,
          fromDefaultColor: dst.defaultCurrentColor,
          toDefaultColor: dst.defaultCurrentColor,
          id: dst.id,
        ),
      );
    }
  }
  return pairs;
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

  final orderDiff =
      (src.orderIndex / fromOrderNorm - dst.orderIndex / toOrderNorm).abs();

  return centroidDist +
      0.45 * sizeDiff +
      rolePenalty +
      perimPenalty +
      0.25 * colorDist +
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

_MorphPaint _snapshotPaint(
  FastSvgDrawContext context,
  _MorphPaint from,
  _MorphPaint to,
  Color32 fromDefault,
  Color32 toDefault,
  double t,
) {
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
  return _MorphPaint(
    color: _resolveInterpolatedColor(
      from,
      to,
      fromDefault,
      toDefault,
      t,
      context,
    ),
  );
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

Color32 _lerpColor32(Color32 a, Color32 b, double t) {
  final aa = (a.argb >>> 24) & 0xFF;
  final ar = (a.argb >>> 16) & 0xFF;
  final ag = (a.argb >>> 8) & 0xFF;
  final ab = a.argb & 0xFF;
  final ba = (b.argb >>> 24) & 0xFF;
  final br = (b.argb >>> 16) & 0xFF;
  final bg = (b.argb >>> 8) & 0xFF;
  final bb = b.argb & 0xFF;
  return Color32.fromARGB(
    (aa + (ba - aa) * t).round().clamp(0, 255),
    (ar + (br - ar) * t).round().clamp(0, 255),
    (ag + (bg - ag) * t).round().clamp(0, 255),
    (ab + (bb - ab) * t).round().clamp(0, 255),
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
