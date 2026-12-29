import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import 'css_animation.dart';
import 'diagnostics.dart';
import 'effects.dart';
import 'runtime_style.dart';
import 'value_parsers.dart';

/// Per-draw runtime context supporting zero-reparse `currentColor`, post-tint,
/// CSS `var(--token)` overrides, `#id`/`.class` node overrides, SF-Symbols-style
/// [FastSvgPalette] modes, and global [strokeWidthScale].
final class FastSvgDrawContext {
  const FastSvgDrawContext({
    this.currentColor,
    this.tint,
    this.tokens = const {},
    this.idOverrides = const {},
    this.classOverrides = const {},
    this.palette,
    this.strokeWidthScale = 1.0,
    this.resolvedImages = const {},
    this.animationTime,
    this.triggerActive = false,
    this.reducedMotion = false,
    this.hostAttributes,
    this.hostClasses,
  });

  /// Overrides the root `color` inherited by `currentColor` paints.
  final Color32? currentColor;

  /// Optional post-compositing tint (`BlendMode2D.srcIn`).
  final Color32? tint;

  /// Runtime overrides for CSS custom properties referenced via `var(--token)`.
  final Map<String, Color32> tokens;

  /// Per-element overrides keyed by SVG element `id` (without `#`).
  final Map<String, FastSvgNodeOverride> idOverrides;

  /// Per-class overrides keyed by CSS class name (without `.`).
  final Map<String, FastSvgNodeOverride> classOverrides;

  /// Optional SF-Symbols-style monochrome / hierarchical / palette tinting.
  final FastSvgPalette? palette;

  /// Global multiplier applied to every stroke width (`1.0` = unchanged).
  final double strokeWidthScale;

  /// Pre-decoded images keyed by index into [FastSvgScene.images] (e.g.
  /// `FlutterVectorImage` for GPU vector mode or `PixelVectorImage` for CPU).
  final Map<int, VectorImage> resolvedImages;

  /// Optional elapsed time for CSS `@keyframes` animations.
  ///
  /// When `null`, CSS animations are not evaluated and static rendering fast
  /// paths are used.
  final Duration? animationTime;

  /// Activates CSS animation rules gated on an external host selector (such as
  /// `[data-gesture="play"]`) when [hostAttributes]/[hostClasses] are omitted.
  final bool triggerActive;

  /// Respects `@media (prefers-reduced-motion: reduce)` by disabling CSS
  /// animations when `true`.
  final bool reducedMotion;

  /// Optional explicit external host attributes matched against
  /// [CssHostCondition.attributes].
  final Map<String, String>? hostAttributes;

  /// Optional explicit external host CSS classes matched against
  /// [CssHostCondition.classes].
  final Set<String>? hostClasses;

  /// Fast check allowing the renderer to stay on the zero-allocation cached
  /// paint path whenever no runtime style overrides are active.
  bool get hasOverrides =>
      tokens.isNotEmpty ||
      idOverrides.isNotEmpty ||
      classOverrides.isNotEmpty ||
      palette != null ||
      strokeWidthScale != 1.0;
}

/// Result returned by [FastSvgScene.hitTest] and [FastSvgScene.hitTestAll].
final class FastSvgHitResult {
  const FastSvgHitResult({
    required this.node,
    required this.localPoint,
    required this.ancestorIds,
  });

  /// The hit shape or image.
  final SvgNode node;

  /// Hit coordinates mapped into [node]'s local SVG coordinate space.
  final Offset2D localPoint;

  /// Non-null `id`s of ancestor groups from outermost to immediate parent.
  final List<String> ancestorIds;

  /// Direct `id` of [node], if any.
  String? get nodeId => node.id;

  /// CSS classes attached to [node].
  List<String> get classes => node.classes;

  /// Nearest non-null `id` on [node] or its closest ancestor group.
  String? get nearestId =>
      node.id ?? (ancestorIds.isNotEmpty ? ancestorIds.last : null);
}

/// Paint source stored in a compiled [FastSvgScene].
sealed class SvgPaintSource {
  const SvgPaintSource();
}

/// Paint inherited from the shape hosting a marker.
final class SvgContextPaint extends SvgPaintSource {
  const SvgContextPaint(this.stroke);
  final bool stroke;
}

final class SvgNoPaint extends SvgPaintSource {
  const SvgNoPaint();
}

final class SvgSolidPaint extends SvgPaintSource {
  const SvgSolidPaint(this.color);
  final Color32 color;
}

final class SvgCurrentColorPaint extends SvgPaintSource {
  const SvgCurrentColorPaint({this.localColor});

  /// Explicit `color` override set on a descendant element inside `<svg>`.
  /// When `null`, resolves to `context.currentColor ?? scene.rootColor ?? black`.
  final Color32? localColor;
}

final class SvgGradientPaint extends SvgPaintSource {
  const SvgGradientPaint(this.gradientIndex);
  final int gradientIndex;
}

final class SvgPatternPaint extends SvgPaintSource {
  const SvgPatternPaint(this.patternIndex);
  final int patternIndex;
}

/// Embedded or external `<image>` asset referenced by [SvgImageNode].
final class SvgImageAsset {
  const SvgImageAsset({
    required this.href,
    required this.isExternal,
    this.mimeType,
    this.encodedBytes,
    this.embeddedScene,
  });

  /// Original `href` / `xlink:href` string.
  final String href;

  /// `true` when [href] is a non-`data:` URI requiring an external resolver.
  final bool isExternal;

  /// MIME type extracted from a `data:` URI (e.g. `image/png`, `image/jpeg`).
  final String? mimeType;

  /// Raw encoded raster bytes (PNG/JPEG/WebP/GIF/BMP) for embedded `data:` URIs.
  final Uint8List? encodedBytes;

  /// Pre-compiled child scene when [href] is an embedded `data:image/svg+xml`.
  final FastSvgScene? embeddedScene;
}

/// Compiled `<pattern>` paint server definition.
final class SvgPatternDef {
  const SvgPatternDef({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.units,
    required this.contentUnits,
    required this.preserveAspectRatio,
    required this.children,
    this.viewBox,
    this.transform,
    this.directImage,
    this.directImageTransform,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final SvgUnits units;
  final SvgUnits contentUnits;
  final Rect2D? viewBox;
  final SvgPreserveAspectRatio preserveAspectRatio;
  final Affine2D? transform;
  final List<SvgNode> children;

  /// Single raster `<image>` (or `<use href="#image">`) fast path for Figma
  /// image fills, avoiding intermediate tile rasterization.
  final SvgImageNode? directImage;
  final Affine2D? directImageTransform;
}

/// Paint backed by a CSS custom property `var(--token, fallback)` that can be
/// overridden in O(1) at draw time via [FastSvgDrawContext.tokens].
final class SvgTokenPaint extends SvgPaintSource {
  const SvgTokenPaint(this.tokenName, {this.fallback = const SvgNoPaint()});

  final String tokenName;
  final SvgPaintSource fallback;
}

enum SvgUnits { objectBoundingBox, userSpaceOnUse }

final class SvgGradientStop {
  const SvgGradientStop({
    required this.offset,
    required this.color,
    required this.opacity,
    this.isCurrentColor = false,
    this.tokenName,
  });

  final double offset;
  final Color32 color;
  final double opacity;
  final bool isCurrentColor;
  final String? tokenName;
}

final class SvgGradientDef {
  const SvgGradientDef({
    required this.isRadial,
    required this.units,
    required this.tileMode,
    required this.stops,
    this.x1 = 0,
    this.y1 = 0,
    this.x2 = 1,
    this.y2 = 0,
    this.cx = 0.5,
    this.cy = 0.5,
    this.r = 0.5,
    this.fx,
    this.fy,
    this.fr = 0.0,
    this.transform,
  });

  final bool isRadial;
  bool get isDegenerate => isRadial ? r <= 0 : x1 == x2 && y1 == y2;
  final SvgUnits units;
  final TileMode2D tileMode;
  final List<SvgGradientStop> stops;
  final double x1, y1, x2, y2;
  final double cx, cy, r;
  final double? fx, fy;
  final double fr;
  final Affine2D? transform;
}

final class SvgClipChild {
  const SvgClipChild({
    required this.geometryIndex,
    required this.fillRule,
    this.transform,
  });

  final int geometryIndex;
  final FillRule2D fillRule;
  final Affine2D? transform;
}

final class SvgClipDef {
  const SvgClipDef({
    required this.units,
    required this.children,
    this.parentClipIndex,
  });

  final SvgUnits units;
  final List<SvgClipChild> children;
  final int? parentClipIndex;
}

sealed class SvgNode {
  const SvgNode({
    this.id,
    this.classes = const [],
    this.semanticRole,
    this.transform,
    this.opacity = 1.0,
    this.blendMode = BlendMode2D.srcOver,
    this.isolate = false,
    this.clipIndex,
    this.maskIndex,
    this.filterIndex,
    this.animationIndex,
  });

  final String? id;
  final List<String> classes;
  final SvgSemanticRole? semanticRole;
  final Affine2D? transform;
  final double opacity;
  final BlendMode2D blendMode;
  final bool isolate;
  final int? clipIndex;
  final int? maskIndex;
  final int? filterIndex;
  final int? animationIndex;
}

final class SvgGroupNode extends SvgNode {
  const SvgGroupNode({
    required this.children,
    super.id,
    super.classes,
    super.semanticRole,
    super.transform,
    super.opacity,
    super.blendMode,
    super.isolate,
    super.clipIndex,
    super.maskIndex,
    super.filterIndex,
    super.animationIndex,
    this.viewportClip,
  });

  final List<SvgNode> children;

  /// Optional clip rect (e.g. nested `<svg>` overflow clip).
  final Rect2D? viewportClip;
}

/// Analytical primitive descriptor preserved from `<rect>` / `<circle>` tags
/// so GPU backends (Impeller) can dispatch native analytical SDF shaders
/// (`drawRect` / `drawRoundedRect` / `drawCircle`) instead of CPU Bézier
/// path tessellation.
sealed class SvgPrimitive {
  const SvgPrimitive();
}

final class SvgRectPrimitive extends SvgPrimitive {
  const SvgRectPrimitive(this.rect);
  final Rect2D rect;
}

final class SvgRRectPrimitive extends SvgPrimitive {
  const SvgRRectPrimitive(this.rect, this.rx, this.ry);
  final Rect2D rect;
  final double rx;
  final double ry;
}

final class SvgCirclePrimitive extends SvgPrimitive {
  const SvgCirclePrimitive(this.cx, this.cy, this.r);
  final double cx;
  final double cy;
  final double r;
}

final class SvgShapeNode extends SvgNode {
  const SvgShapeNode({
    required this.geometryIndex,
    this.primitive,
    required this.fill,
    required this.fillOpacity,
    required this.fillRule,
    required this.stroke,
    required this.strokeOpacity,
    required this.strokeWidth,
    required this.strokeCap,
    required this.strokeJoin,
    required this.strokeMiterLimit,
    required this.visible,
    this.pointerEnabled = true,
    this.strokeDashArray,
    this.strokeDashOffset = 0.0,
    this.nonScalingStroke = false,
    this.antiAlias = true,
    this.paintOrder = defaultPaintOrder,
    this.markerStartIndex,
    this.markerMidIndex,
    this.markerEndIndex,
    super.id,
    super.classes,
    super.semanticRole,
    super.transform,
    super.opacity,
    super.blendMode,
    super.isolate,
    super.clipIndex,
    super.maskIndex,
    super.filterIndex,
    super.animationIndex,
  });

  final int geometryIndex;
  final SvgPrimitive? primitive;
  final SvgPaintSource fill;
  final double fillOpacity;
  final FillRule2D fillRule;
  final SvgPaintSource stroke;
  final double strokeOpacity;
  final double strokeWidth;
  final StrokeCap2D strokeCap;
  final StrokeJoin2D strokeJoin;
  final double strokeMiterLimit;
  final Float64List? strokeDashArray;
  final double strokeDashOffset;
  final bool nonScalingStroke;
  final bool antiAlias;
  final List<SvgPaintStep> paintOrder;
  final int? markerStartIndex;
  final int? markerMidIndex;
  final int? markerEndIndex;
  final bool visible;
  final bool pointerEnabled;
}

final class SvgImageNode extends SvgNode {
  const SvgImageNode({
    required this.imageIndex,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.preserveAspectRatio,
    required this.filterQuality,
    required this.visible,
    this.pointerEnabled = true,
    super.id,
    super.classes,
    super.semanticRole,
    super.transform,
    super.opacity,
    super.blendMode,
    super.isolate,
    super.clipIndex,
    super.maskIndex,
    super.filterIndex,
    super.animationIndex,
  });

  final int imageIndex;
  final double x;
  final double y;
  final double? width;
  final double? height;
  final SvgPreserveAspectRatio preserveAspectRatio;
  final FilterQuality2D filterQuality;
  final bool visible;
  final bool pointerEnabled;
}

/// Immutable compiled SVG scene backed by indexed geometry/resource tables.
///
/// Safe to share across widgets, draws, and isolates (zero `dart:ui` state).
final class FastSvgScene {
  FastSvgScene({
    required this.width,
    required this.height,
    required this.viewBox,
    required this.preserveAspectRatio,
    required this.rootColor,
    this.rootTransform,
    this.semanticsLabel,
    this.limits = const SvgLimits(),
    required List<DartVectorPath> geometries,
    required List<SvgGradientDef> gradients,
    required List<SvgClipDef> clips,
    List<SvgMaskDef> masks = const [],
    List<SvgFilterDef> filters = const [],
    List<SvgMarkerDef> markers = const [],
    List<SvgImageAsset> images = const [],
    List<SvgPatternDef> patterns = const [],
    List<SvgAnimatedNodeBinding> animations = const [],
    this.disablesAnimationsOnReducedMotion = false,
    Map<String, Color32> defaultTokens = const {},
    required List<SvgNode> children,
    required List<SvgDiagnostic> diagnostics,
  }) : geometries = List.unmodifiable(geometries),
       gradients = List.unmodifiable(gradients),
       clips = List.unmodifiable(clips),
       masks = List.unmodifiable(masks),
       filters = List.unmodifiable(filters),
       markers = List.unmodifiable(markers),
       images = List.unmodifiable(images),
       patterns = List.unmodifiable(patterns),
       animations = List.unmodifiable(animations),
       defaultTokens = Map.unmodifiable(defaultTokens),
       children = List.unmodifiable(children),
       diagnostics = List.unmodifiable(diagnostics);

  final double width;
  final double height;
  final Rect2D? viewBox;
  final SvgPreserveAspectRatio preserveAspectRatio;
  final Color32? rootColor;
  final String? semanticsLabel;
  final Affine2D? rootTransform;
  final SvgLimits limits;

  Affine2D _viewportTransform(Rect2D target) {
    final vb = viewBox ?? Rect2D.fromLTWH(0, 0, width, height);
    final xf = rootTransform;
    if (xf == null) return preserveAspectRatio.computeTransform(vb, target);
    // Root transforms are outside the viewBox but relative to the viewport.
    return Affine2D(1, 0, 0, 1, target.left, target.top) *
        xf *
        preserveAspectRatio.computeTransform(
          vb,
          Rect2D.fromLTWH(0, 0, target.width, target.height),
        );
  }

  /// Indexed shared geometry and resource tables.
  final List<DartVectorPath> geometries;
  final List<SvgGradientDef> gradients;
  final List<SvgClipDef> clips;
  final List<SvgMaskDef> masks;
  final List<SvgFilterDef> filters;
  final List<SvgMarkerDef> markers;
  final List<SvgImageAsset> images;
  final List<SvgPatternDef> patterns;
  final List<SvgAnimatedNodeBinding> animations;
  final bool disablesAnimationsOnReducedMotion;

  /// Whether this scene contains any compiled CSS `@keyframes` animations.
  bool get hasAnimations => animations.isNotEmpty;

  /// Whether this scene has CSS animations that play without an external host
  /// trigger.
  bool get hasAutoplayAnimations => animations.any((b) => b.hasAutoplay);

  /// Whether this scene has CSS animations gated by an external host trigger
  /// selector (such as `[data-gesture="play"]`).
  bool get hasTriggeredAnimations => animations.any((b) => b.hasTriggered);

  /// Returns whether any active CSS animation track repeats infinitely.
  bool hasInfiniteAnimations({
    bool triggerActive = true,
    Map<String, String>? hostAttributes,
    Set<String>? hostClasses,
  }) {
    for (final binding in animations) {
      for (final track in binding.tracks) {
        final cond = track.hostCondition;
        if (cond != null &&
            !cond.matches(
              triggerActive: triggerActive,
              hostAttributes: hostAttributes,
              hostClasses: hostClasses,
            )) {
          continue;
        }
        if (track.isInfinite) return true;
      }
    }
    return false;
  }

  /// Maximum finite end duration (`delay + duration * iterations`) across
  /// matching tracks, or `null` if no matching tracks exist or any track is
  /// infinite.
  Duration? animationDuration({
    bool triggerActive = true,
    Map<String, String>? hostAttributes,
    Set<String>? hostClasses,
  }) {
    var maxMs = 0.0;
    var any = false;
    for (final binding in animations) {
      for (final track in binding.tracks) {
        final cond = track.hostCondition;
        if (cond != null &&
            !cond.matches(
              triggerActive: triggerActive,
              hostAttributes: hostAttributes,
              hostClasses: hostClasses,
            )) {
          continue;
        }
        any = true;
        final endMs = track.finiteEndMs;
        if (endMs == null) return null;
        if (endMs > maxMs) maxMs = endMs;
      }
    }
    if (!any) return null;
    return Duration(microseconds: (maxMs * 1000.0).round());
  }

  /// Whether this scene references any raster `<image>` assets (embedded or external).
  bool get hasRasterImages =>
      images.any((a) => a.encodedBytes != null || a.isExternal);

  /// Whether this scene contains external (non-`data:`) `<image>` references.
  bool get hasExternalImages => images.any((a) => a.isExternal);

  /// Decodes all embedded raster `<image>` assets in this scene using [decoder]
  /// (defaults to `fastvector`'s bundled C11 `NativeVectorImageDecoder`).
  Future<Map<int, VectorImage>> decodeImages({
    VectorImageDecoder decoder = const NativeVectorImageDecoder(),
  }) async {
    if (images.isEmpty) return const {};
    final opts = ImageDecodeOptions(
      maxDimension: limits.maxImageDimension,
      maxPixels: limits.maxImagePixels,
    );
    final result = <int, VectorImage>{};
    for (var i = 0; i < images.length; i++) {
      final bytes = images[i].encodedBytes;
      if (bytes == null) continue;
      final decoded = await decoder.decode(bytes, options: opts);
      if (decoded != null) result[i] = decoded;
    }
    return result;
  }

  /// CSS custom property color defaults declared in `<style>` or root `style`.
  final Map<String, Color32> defaultTokens;
  final List<SvgNode> children;
  final List<SvgDiagnostic> diagnostics;

  bool? _usesCurrentColor;
  bool? _hasNonScalingStroke;
  bool? _rootFitsInViewport;

  /// Whether any shape in this scene uses `vector-effect="non-scaling-stroke"`.
  bool get hasNonScalingStroke => _hasNonScalingStroke ??=
      _scanNonScalingStroke(children) ||
      images.any((i) => i.embeddedScene?.hasNonScalingStroke ?? false);

  static bool _scanNonScalingStroke(List<SvgNode> nodes) {
    for (final node in nodes) {
      if (node is SvgShapeNode) {
        if (node.nonScalingStroke &&
            node.stroke is! SvgNoPaint &&
            node.strokeWidth > 0) {
          return true;
        }
      } else if (node is SvgGroupNode) {
        if (_scanNonScalingStroke(node.children)) return true;
      }
    }
    return false;
  }

  bool get _fitsInViewport => _rootFitsInViewport ??= _computeFitsInViewport();

  bool _computeFitsInViewport() {
    if (rootTransform != null || preserveAspectRatio.slice) return false;
    final logical = viewBox ?? Rect2D.fromLTWH(0, 0, width, height);
    if (logical.isEmpty) return false;
    for (final child in children) {
      final raw = _computePaintBounds(child);
      if (raw == null) return false;
      if (raw.isEmpty) continue;
      final cb = child.transform != null
          ? _transformRectBounds(raw, child.transform!)
          : raw;
      if (cb.left < logical.left + 0.5 ||
          cb.top < logical.top + 0.5 ||
          cb.right > logical.right - 0.5 ||
          cb.bottom > logical.bottom - 0.5) {
        return false;
      }
    }
    return true;
  }

  bool _nodeNeedsFilterIsolation(SvgNode node) {
    final cached = _filterIsolationCache[node];
    if (cached != null) return cached;
    return _filterIsolationCache[node] = _scanNonSrcOverBlend(node);
  }

  static bool _scanNonSrcOverBlend(SvgNode node) {
    if (node.blendMode != BlendMode2D.srcOver) return true;
    if (node is SvgGroupNode) {
      for (final child in node.children) {
        if (_scanNonSrcOverBlend(child)) return true;
      }
    }
    return false;
  }

  /// Whether any shape in this scene references `currentColor`.
  ///
  /// Computed lazily once and cached so widgets can skip `IconTheme`
  /// subscriptions and share cached textures/pictures across color changes.
  bool get usesCurrentColor => _usesCurrentColor ??=
      _scanCurrentColor(children) ||
      gradients.any((g) => g.stops.any((s) => s.isCurrentColor)) ||
      masks.any((m) => _scanCurrentColor(m.children)) ||
      markers.any((m) => _scanCurrentColor(m.children)) ||
      patterns.any((p) => _scanCurrentColor(p.children)) ||
      images.any((i) => i.embeddedScene?.usesCurrentColor ?? false) ||
      filters.any(
        (f) => f.primitives.any(
          (p) => switch (p) {
            FeFlood(:final isCurrentColor) ||
            FeDropShadow(:final isCurrentColor) => isCurrentColor,
            _ => false,
          },
        ),
      );

  static bool _scanCurrentColor(List<SvgNode> nodes) {
    for (final node in nodes) {
      if (node is SvgShapeNode) {
        if (node.fill is SvgCurrentColorPaint ||
            node.stroke is SvgCurrentColorPaint) {
          return true;
        }
      } else if (node is SvgGroupNode) {
        if (_scanCurrentColor(node.children)) return true;
      }
    }
    return false;
  }

  static final _flutterPathsNonZero =
      Expando<({Type factoryType, VectorPath path})>();
  static final _flutterPathsEvenOdd =
      Expando<({Type factoryType, VectorPath path})>();
  static final _shapeFillPaints = Expando<VectorPaint>();
  static final _shapeStrokePaints = Expando<VectorPaint>();
  static final _shapeFillCurrentColor = Expando<int>();
  static final _shapeStrokeCurrentColor = Expando<int>();
  static final _nodeBoundsCache = Expando<Rect2D>();
  static final _paintBoundsCache = Expando<Rect2D>();
  static final _flatPlans = Expando<_FlatPlanSlot>();
  static final _autoDecodedImages = Expando<Map<int, PixelVectorImage?>>();
  static final _filterIsolationCache = Expando<bool>();

  /// Draws this compiled scene onto [canvas] (CPU or Flutter) within [viewport].
  void draw(
    VectorCanvas canvas, {
    Rect2D? viewport,
    FastSvgDrawContext context = const FastSvgDrawContext(),
  }) {
    final target = viewport ?? Rect2D.fromLTWH(0, 0, width, height);
    if (target.isEmpty) return;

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

    final isAnimatedDraw =
        context.animationTime != null &&
        hasAnimations &&
        !(context.reducedMotion && disablesAnimationsOnReducedMotion);
    final rootXf = _viewportTransform(target);
    final needClip = context.hasOverrides || isAnimatedDraw || !_fitsInViewport;
    final needRootXf = !identical(rootXf, Affine2D.identity);
    final needSave = needClip || needRootXf;

    if (needSave) canvas.save();
    try {
      if (needClip) canvas.clipRect(target);
      if (needRootXf) {
        canvas.transform(rootXf);
      }
      final effectiveColor =
          context.currentColor ?? rootColor ?? const Color32(0xFF000000);
      if (!context.hasOverrides && !isAnimatedDraw) {
        final plan = _obtainFlatPlan(canvas.paths);
        plan.execute(this, canvas, effectiveColor, rootXf, context);
      } else {
        final scratch = _DrawScratch(
          this,
          canvas,
          effectiveColor,
          rootXf,
          context,
          hasActiveAnimation: isAnimatedDraw,
        );
        for (final node in children) {
          scratch.drawNode(node);
        }
      }
    } finally {
      if (needSave) canvas.restore();
      if (hasTint) canvas.restore();
    }
  }

  _FlatDrawPlan _obtainFlatPlan(VectorPathFactory factory) {
    final slot = _flatPlans[this] ??= _FlatPlanSlot();
    if (factory is DartVectorPathFactory) {
      return slot.cpuPlan ??= _FlatDrawPlan.build(this, factory);
    }
    final type = factory.runtimeType;
    final existing = slot.gpuPlan;
    if (existing != null && identical(existing.factoryType, type)) {
      return existing;
    }
    return slot.gpuPlan = _FlatDrawPlan.build(this, factory);
  }

  /// Returns the topmost visible painted shape or image at [point] (in [viewport]
  /// coordinates), honoring transforms, clips, fill rules, strokes, and active
  /// runtime [context] overrides.
  FastSvgHitResult? hitTest(
    Offset2D point, {
    Rect2D? viewport,
    FastSvgDrawContext context = const FastSvgDrawContext(),
  }) {
    final hits = _runHitTest(
      point,
      viewport: viewport,
      context: context,
      firstOnly: true,
    );
    return hits.isEmpty ? null : hits.first;
  }

  /// Returns all visible painted shapes and images containing [point] ordered from
  /// topmost (last painted) to bottommost.
  List<FastSvgHitResult> hitTestAll(
    Offset2D point, {
    Rect2D? viewport,
    FastSvgDrawContext context = const FastSvgDrawContext(),
  }) => _runHitTest(
    point,
    viewport: viewport,
    context: context,
    firstOnly: false,
  );

  List<FastSvgHitResult> _runHitTest(
    Offset2D point, {
    Rect2D? viewport,
    required FastSvgDrawContext context,
    required bool firstOnly,
  }) {
    final target = viewport ?? Rect2D.fromLTWH(0, 0, width, height);
    if (target.isEmpty ||
        point.dx < target.left ||
        point.dx > target.right ||
        point.dy < target.top ||
        point.dy > target.bottom) {
      return const [];
    }
    final rootXf = _viewportTransform(target);
    final results = <FastSvgHitResult>[];
    final ancestorIds = <String>[];
    _hitTestList(
      children,
      point,
      rootXf,
      context,
      ancestorIds,
      results,
      firstOnly,
    );
    return results;
  }

  bool _hitTestList(
    List<SvgNode> list,
    Offset2D point,
    Affine2D ctm,
    FastSvgDrawContext context,
    List<String> ancestorIds,
    List<FastSvgHitResult> out,
    bool firstOnly,
  ) {
    for (var i = list.length - 1; i >= 0; i--) {
      if (_hitTestNode(
        list[i],
        point,
        ctm,
        context,
        ancestorIds,
        out,
        firstOnly,
      )) {
        if (firstOnly) return true;
      }
    }
    return false;
  }

  bool _hitTestNode(
    SvgNode node,
    Offset2D point,
    Affine2D ctm,
    FastSvgDrawContext context,
    List<String> ancestorIds,
    List<FastSvgHitResult> out,
    bool firstOnly,
  ) {
    final ov = _resolveNodeOverride(node, context);
    if (ov?.visible == false) return false;
    final effectiveOpacity = node.opacity * (ov?.opacity ?? 1.0);
    if (effectiveOpacity <= 0.0) return false;

    if (node is SvgGroupNode && node.viewportClip != null) {
      final inv = ctm.inverse;
      if (inv == null) return false;
      final p = inv.transformPoint(point);
      final vp = node.viewportClip!;
      if (p.dx < vp.left ||
          p.dx > vp.right ||
          p.dy < vp.top ||
          p.dy > vp.bottom) {
        return false;
      }
    }

    var localCtm = ctm;
    if (node.transform case final xf?) localCtm = localCtm * xf;
    if (ov?.transform case final xf?) localCtm = localCtm * xf;

    if (node.clipIndex case final clipIdx?) {
      if (!_pointInClip(
        clipIdx,
        point,
        localCtm,
        () => _computeNodeBounds(node),
      )) {
        return false;
      }
    }

    switch (node) {
      case SvgGroupNode():
        if (node.children.isEmpty) return false;
        final pushed = node.id != null && node.id!.isNotEmpty;
        if (pushed) ancestorIds.add(node.id!);
        try {
          return _hitTestList(
            node.children,
            point,
            localCtm,
            context,
            ancestorIds,
            out,
            firstOnly,
          );
        } finally {
          if (pushed) ancestorIds.removeLast();
        }

      case SvgShapeNode():
        final visible = ov?.visible ?? node.visible;
        if (!visible || !node.pointerEnabled) return false;
        final hasFill = ov?.fill != null
            ? (ov!.fill!.argb >>> 24) > 0
            : (node.fill is! SvgNoPaint && node.fillOpacity > 0.0);
        final effectiveStrokeWidth =
            (ov?.strokeWidth ?? node.strokeWidth) *
            (ov?.strokeWidthScale ?? 1.0) *
            context.strokeWidthScale;
        final hasStroke =
            (ov?.stroke != null
                ? (ov!.stroke!.argb >>> 24) > 0
                : (node.stroke is! SvgNoPaint && node.strokeOpacity > 0.0)) &&
            effectiveStrokeWidth > 0.0;
        if (!hasFill && !hasStroke) return false;

        final inv = localCtm.inverse;
        if (inv == null) return false;
        final localPt = inv.transformPoint(point);
        final geom = geometries[node.geometryIndex];
        var hit =
            hasFill &&
            geom.contains(
              localPt,
              rule: node.fillRule,
              tolerance: _pathTolerance(localCtm),
            );
        if (!hit && hasStroke) {
          hit = _hitTestStroke(
            geom,
            node,
            node.nonScalingStroke ? point : localPt,
            effectiveStrokeWidth * 0.5,
            localCtm,
          );
        }
        if (!hit) return false;
        out.add(
          FastSvgHitResult(
            node: node,
            localPoint: localPt,
            ancestorIds: List<String>.unmodifiable(ancestorIds),
          ),
        );
        return true;

      case SvgImageNode():
        if (!node.pointerEnabled || !(ov?.visible ?? node.visible)) {
          return false;
        }
        final inv = localCtm.inverse;
        if (inv == null) return false;
        final pt = inv.transformPoint(point);
        final image = context.resolvedImages[node.imageIndex];
        final embedded = images[node.imageIndex].embeddedScene;
        final w = node.width ?? embedded?.width ?? image?.width.toDouble() ?? 0;
        final h =
            node.height ?? embedded?.height ?? image?.height.toDouble() ?? 0;
        if (pt.dx < node.x ||
            pt.dy < node.y ||
            pt.dx >= node.x + w ||
            pt.dy >= node.y + h) {
          return false;
        }
        out.add(
          FastSvgHitResult(
            node: node,
            localPoint: pt,
            ancestorIds: List.unmodifiable(ancestorIds),
          ),
        );
        return true;
    }
  }

  bool _pointInClip(
    int clipIndex,
    Offset2D point,
    Affine2D ctm,
    Rect2D Function() getBBox,
  ) {
    final clip = clips[clipIndex];
    if (clip.parentClipIndex case final parentIdx?) {
      if (!_pointInClip(parentIdx, point, ctm, getBBox)) return false;
    }
    if (clip.children.isEmpty) return false;
    var baseCtm = ctm;
    if (clip.units == SvgUnits.objectBoundingBox) {
      final b = getBBox();
      if (b.width <= 0 || b.height <= 0) return false;
      baseCtm = baseCtm * Affine2D(b.width, 0, 0, b.height, b.left, b.top);
    }
    for (final child in clip.children) {
      final childCtm = child.transform == null
          ? baseCtm
          : baseCtm * child.transform!;
      final inv = childCtm.inverse;
      if (inv == null) continue;
      final pt = inv.transformPoint(point);
      final geom = geometries[child.geometryIndex];
      if (geom.contains(
        pt,
        rule: child.fillRule,
        tolerance: _pathTolerance(childCtm),
      )) {
        return true;
      }
    }
    return false;
  }

  static double _pathTolerance(Affine2D m) {
    // Frobenius norm bounds stretch even for a shear.
    final scale = math.sqrt(m.a * m.a + m.b * m.b + m.c * m.c + m.d * m.d);
    return .1 / math.max(1.0, scale);
  }

  Never _dashLimitExceeded() => throw SvgParseException(
    SvgDiagnostic(
      code: SvgDiagnosticCode.resourceLimitExceeded,
      message: 'Dash expansion exceeds interval limit (${limits.maxSegments})',
      attribute: 'stroke-dasharray',
      severity: SvgDiagnosticSeverity.error,
    ),
  );

  bool _hitTestStroke(
    DartVectorPath geom,
    SvgShapeNode node,
    Offset2D pt,
    double halfWidth,
    Affine2D ctm,
  ) {
    // Reuse the actual stroke outline. Distance to a segment would give
    // every stroke round caps and would fill in gaps between dashes.
    final tolerance = node.nonScalingStroke ? .1 : _pathTolerance(ctm);
    var flat = geom.flatten(
      transform: node.nonScalingStroke ? ctm : Affine2D.identity,
      tolerance: tolerance,
    );
    final tangents =
        node.strokeCap == StrokeCap2D.square && node.strokeDashArray != null
        ? <int, (double, double)>{}
        : null;
    if (node.strokeDashArray case final dash?) {
      final dashed = PolyPath();
      dashPolyPath(
        flat,
        dash,
        dash.reduce((a, b) => a + b),
        node.strokeDashOffset,
        dashed,
        Float64Scratch(),
        emitZeroLengthDots: true,
        dotTangents: tangents,
        maxIntervals: limits.maxSegments,
        onLimitExceeded: _dashLimitExceeded,
      );
      flat = dashed;
    }
    final outline = PolyPath();
    expandStroke(
      flat,
      halfWidth,
      node.strokeCap.index + 1,
      node.strokeJoin.index + 1,
      node.strokeMiterLimit,
      tolerance,
      outline,
      StrokeScratch(),
      dotTangents: tangents,
    );
    return (DartVectorPath()..appendPolyPath(outline)).contains(pt);
  }

  /// Convenience headless helper rendering directly to a premultiplied BGRA8888
  /// [PixelBufferSurface]. Caller owns and must dispose the returned surface.
  PixelBufferSurface renderToSurface(
    SoftwareVectorBackend backend,
    int pixelWidth,
    int pixelHeight, {
    FastSvgDrawContext context = const FastSvgDrawContext(),
  }) {
    final surface = PixelBufferSurface(pixelWidth, pixelHeight);
    final canvas = backend.openCanvas(surface);
    try {
      draw(
        canvas,
        viewport: Rect2D.fromLTWH(
          0,
          0,
          pixelWidth.toDouble(),
          pixelHeight.toDouble(),
        ),
        context: context,
      );
      return surface;
    } catch (_) {
      surface.dispose();
      rethrow;
    } finally {
      canvas.dispose();
    }
  }

  VectorPath _resolvePath(
    VectorCanvas canvas,
    int geomIndex,
    FillRule2D fillRule,
  ) {
    final source = geometries[geomIndex];
    if (canvas.paths is DartVectorPathFactory) {
      if (source.fillType == fillRule) return source;
      final copy = DartVectorPath()
        ..fillType = fillRule
        ..addPath(source, Offset2D.zero);
      return copy;
    }
    final cache = fillRule == FillRule2D.evenOdd
        ? _flutterPathsEvenOdd
        : _flutterPathsNonZero;
    final factoryType = canvas.paths.runtimeType;
    final cached = cache[source];
    if (cached != null && identical(cached.factoryType, factoryType)) {
      return cached.path;
    }
    final native = canvas.paths.create()..fillType = fillRule;
    source.appendTo(native);
    cache[source] = (factoryType: factoryType, path: native);
    return native;
  }

  /// Computes local objectBoundingBox for a group or shape node (cached).
  Rect2D _computeNodeBounds(SvgNode node) =>
      objectBounds(node, geometries, images);
  static Rect2D objectBounds(
    SvgNode node,
    List<DartVectorPath> geometries,
    List<SvgImageAsset> images,
  ) {
    if (_nodeBoundsCache[node] case final cached?) return cached;
    final Rect2D result;
    switch (node) {
      case SvgShapeNode():
        result = geometries[node.geometryIndex].getBounds();
      case SvgImageNode():
        final w =
            node.width ?? images[node.imageIndex].embeddedScene?.width ?? 0.0;
        final h =
            node.height ?? images[node.imageIndex].embeddedScene?.height ?? 0.0;
        result = w > 0 && h > 0
            ? Rect2D.fromLTWH(node.x, node.y, w, h)
            : Rect2D.zero;
      case SvgGroupNode():
        var minX = double.infinity;
        var minY = double.infinity;
        var maxX = double.negativeInfinity;
        var maxY = double.negativeInfinity;
        for (final child in node.children) {
          final cb = objectBounds(child, geometries, images);
          if (cb.isEmpty) continue;
          final xf = child.transform;
          if (xf == null) {
            if (cb.left < minX) minX = cb.left;
            if (cb.top < minY) minY = cb.top;
            if (cb.right > maxX) maxX = cb.right;
            if (cb.bottom > maxY) maxY = cb.bottom;
          } else {
            final l = cb.left, t = cb.top, r = cb.right, b = cb.bottom;
            final x0 = xf.a * l + xf.c * t + xf.tx;
            final y0 = xf.b * l + xf.d * t + xf.ty;
            final x1 = xf.a * r + xf.c * t + xf.tx;
            final y1 = xf.b * r + xf.d * t + xf.ty;
            final x2 = xf.a * l + xf.c * b + xf.tx;
            final y2 = xf.b * l + xf.d * b + xf.ty;
            final x3 = xf.a * r + xf.c * b + xf.tx;
            final y3 = xf.b * r + xf.d * b + xf.ty;
            if (x0 < minX) minX = x0;
            if (x0 > maxX) maxX = x0;
            if (y0 < minY) minY = y0;
            if (y0 > maxY) maxY = y0;
            if (x1 < minX) minX = x1;
            if (x1 > maxX) maxX = x1;
            if (y1 < minY) minY = y1;
            if (y1 > maxY) maxY = y1;
            if (x2 < minX) minX = x2;
            if (x2 > maxX) maxX = x2;
            if (y2 < minY) minY = y2;
            if (y2 > maxY) maxY = y2;
            if (x3 < minX) minX = x3;
            if (x3 > maxX) maxX = x3;
            if (y3 < minY) minY = y3;
            if (y3 > maxY) maxY = y3;
          }
        }
        result = (!minX.isFinite || !minY.isFinite)
            ? Rect2D.zero
            : Rect2D.fromLTRB(minX, minY, maxX, maxY);
    }
    return _nodeBoundsCache[node] = result;
  }

  /// Computes conservative local painted bounds (including stroke overhang and
  /// filter regions) so offscreen `saveLayer`s allocate tight buffers instead
  /// of full-canvas surfaces. Returns `null` if bounds are unbounded (markers).
  Rect2D? _computePaintBounds(SvgNode node) {
    if (_paintBoundsCache[node] case final cached?) {
      return cached.left.isNaN ? null : cached;
    }
    Rect2D? result;
    switch (node) {
      case SvgShapeNode():
        if (node.markerStartIndex != null ||
            node.markerMidIndex != null ||
            node.markerEndIndex != null) {
          result = null;
        } else {
          var b = geometries[node.geometryIndex].getBounds();
          if (node.stroke is! SvgNoPaint && node.strokeWidth > 0) {
            final pad = node.nonScalingStroke
                ? node.strokeWidth * 4.0 + 4.0
                : node.strokeWidth *
                          math.max(1.0, node.strokeMiterLimit) *
                          0.5 +
                      1.0;
            b = b.inflate(pad);
          }
          if (node.filterIndex case final fi?) {
            final f = filters[fi];
            final r = f.resolveRegion(_computeNodeBounds(node));
            b = Rect2D.fromLTRB(
              math.min(b.left, r.left),
              math.min(b.top, r.top),
              math.max(b.right, r.right),
              math.max(b.bottom, r.bottom),
            );
          }
          result = b;
        }
      case SvgImageNode():
        final w = node.width ?? images[node.imageIndex].embeddedScene?.width;
        final h = node.height ?? images[node.imageIndex].embeddedScene?.height;
        if (w == null || h == null || w <= 0 || h <= 0) {
          result = null;
        } else {
          var b = Rect2D.fromLTWH(node.x, node.y, w, h);
          if (node.filterIndex case final fi?) {
            final f = filters[fi];
            final r = f.resolveRegion(b);
            b = Rect2D.fromLTRB(
              math.min(b.left, r.left),
              math.min(b.top, r.top),
              math.max(b.right, r.right),
              math.max(b.bottom, r.bottom),
            );
          }
          result = b;
        }
      case SvgGroupNode():
        var minX = double.infinity;
        var minY = double.infinity;
        var maxX = double.negativeInfinity;
        var maxY = double.negativeInfinity;
        var unbounded = false;
        for (final child in node.children) {
          final cb = _computePaintBounds(child);
          if (cb == null) {
            unbounded = true;
            break;
          }
          if (cb.isEmpty) continue;
          final xf = child.transform;
          if (xf == null) {
            if (cb.left < minX) minX = cb.left;
            if (cb.top < minY) minY = cb.top;
            if (cb.right > maxX) maxX = cb.right;
            if (cb.bottom > maxY) maxY = cb.bottom;
          } else {
            final l = cb.left, t = cb.top, r = cb.right, b = cb.bottom;
            final x0 = xf.a * l + xf.c * t + xf.tx;
            final y0 = xf.b * l + xf.d * t + xf.ty;
            final x1 = xf.a * r + xf.c * t + xf.tx;
            final y1 = xf.b * r + xf.d * t + xf.ty;
            final x2 = xf.a * l + xf.c * b + xf.tx;
            final y2 = xf.b * l + xf.d * b + xf.ty;
            final x3 = xf.a * r + xf.c * b + xf.tx;
            final y3 = xf.b * r + xf.d * b + xf.ty;
            if (x0 < minX) minX = x0;
            if (x0 > maxX) maxX = x0;
            if (y0 < minY) minY = y0;
            if (y0 > maxY) maxY = y0;
            if (x1 < minX) minX = x1;
            if (x1 > maxX) maxX = x1;
            if (y1 < minY) minY = y1;
            if (y1 > maxY) maxY = y1;
            if (x2 < minX) minX = x2;
            if (x2 > maxX) maxX = x2;
            if (y2 < minY) minY = y2;
            if (y2 > maxY) maxY = y2;
            if (x3 < minX) minX = x3;
            if (x3 > maxX) maxX = x3;
            if (y3 < minY) minY = y3;
            if (y3 > maxY) maxY = y3;
          }
        }
        if (unbounded) {
          result = null;
        } else if (!minX.isFinite || !minY.isFinite) {
          result = Rect2D.zero;
        } else {
          var b = Rect2D.fromLTRB(minX, minY, maxX, maxY);
          if (node.filterIndex case final fi?) {
            final f = filters[fi];
            final r = f.resolveRegion(_computeNodeBounds(node));
            b = Rect2D.fromLTRB(
              math.min(b.left, r.left),
              math.min(b.top, r.top),
              math.max(b.right, r.right),
              math.max(b.bottom, r.bottom),
            );
          }
          result = b;
        }
    }
    _paintBoundsCache[node] =
        result ?? const Rect2D.fromLTRB(double.nan, 0, 0, 0);
    return result;
  }
}

FastSvgNodeOverride? _resolveNodeOverride(
  SvgNode node,
  FastSvgDrawContext context,
) {
  if (context.idOverrides.isEmpty && context.classOverrides.isEmpty) {
    return null;
  }
  FastSvgNodeOverride? merged;
  if (context.classOverrides.isNotEmpty && node.classes.isNotEmpty) {
    for (final cls in node.classes) {
      final ov = context.classOverrides[cls];
      if (ov != null) {
        merged = merged == null ? ov : merged.merge(ov);
      }
    }
  }
  if (context.idOverrides.isNotEmpty && node.id != null) {
    final ov = context.idOverrides[node.id!];
    if (ov != null) {
      merged = merged == null ? ov : merged.merge(ov);
    }
  }
  return merged;
}

final class _DrawScratch {
  _DrawScratch(
    this.scene,
    this.canvas,
    this.currentColor,
    this._ctm,
    this.context, {
    SvgNode? skipEffectCacheNode,
    bool hasActiveAnimation = false,
  }) : _hasOverrides = context.hasOverrides,
       _hasActiveAnimation = hasActiveAnimation,
       _animationTimeMs = hasActiveAnimation
           ? context.animationTime!.inMicroseconds / 1000.0
           : 0.0,
       _skipEffectCacheNode = skipEffectCacheNode;

  final FastSvgScene scene;
  VectorCanvas canvas;
  final Color32 currentColor;
  final FastSvgDrawContext context;
  final bool _hasOverrides;
  final bool _hasActiveAnimation;
  final double _animationTimeMs;
  final SvgNode? _skipEffectCacheNode;
  Affine2D _ctm;
  double? _inheritedStrokeDashOffset;
  final List<SvgAnimationSample> _samplePool = <SvgAnimationSample>[];
  int _sampleDepth = 0;

  SvgAnimationSample _acquireSample() {
    final depth = _sampleDepth++;
    if (depth < _samplePool.length) return _samplePool[depth];
    final created = SvgAnimationSample();
    _samplePool.add(created);
    return created;
  }

  void _releaseSample() {
    _sampleDepth--;
  }

  void _withOffscreenCanvas(
    VectorCanvas target,
    Affine2D targetCtm,
    void Function() fn,
  ) {
    final savedCanvas = canvas;
    final savedCtm = _ctm;
    canvas = target;
    _ctm = targetCtm;
    try {
      fn();
    } finally {
      canvas = savedCanvas;
      _ctm = savedCtm;
    }
  }

  Float64Scratch? _dashScratch;
  int _shapeLayerRank = 0;
  int? _resolvedImagesHash;

  int get _resolvedImagesKey {
    final cached = _resolvedImagesHash;
    if (cached != null) return cached;
    final imgs = context.resolvedImages;
    if (imgs.isEmpty) return _resolvedImagesHash = 0;
    var h = imgs.length;
    for (final entry in imgs.entries) {
      h ^= Object.hash(entry.key, identityHashCode(entry.value));
    }
    return _resolvedImagesHash = h;
  }

  @pragma('vm:prefer-inline')
  Float64Scratch get _dashBuf => _dashScratch ??= Float64Scratch();

  @pragma('vm:prefer-inline')
  void _pushTransform(Affine2D xf) {
    canvas.transform(xf);
    _ctm = _ctm * xf;
  }

  void drawNode(SvgNode node) {
    if (!_hasOverrides && !_hasActiveAnimation) {
      if (node.opacity <= 0.0) return;
      switch (node) {
        case SvgGroupNode():
          _drawGroup(node, null, null);
        case SvgShapeNode():
          _drawShape(node, null, null);
        case SvgImageNode():
          _drawImage(node, null, null);
      }
      return;
    }

    final ov = _hasOverrides ? _resolveNodeOverride(node, context) : null;
    if (ov?.visible == false) return;

    SvgAnimationSample? anim;
    var acquired = false;
    if (_hasActiveAnimation && node.animationIndex != null) {
      final candidate = _acquireSample();
      acquired = true;
      if (scene.animations[node.animationIndex!].evaluateInto(
        _animationTimeMs,
        candidate,
        triggerActive: context.triggerActive,
        hostAttributes: context.hostAttributes,
        hostClasses: context.hostClasses,
      )) {
        anim = candidate;
      }
    }

    try {
      final baseOpacity = anim?.opacity ?? node.opacity;
      final effectiveOpacity = (baseOpacity * (ov?.opacity ?? 1.0)).clamp(
        0.0,
        1.0,
      );
      if (effectiveOpacity <= 0.0) return;

      switch (node) {
        case SvgGroupNode():
          _drawGroup(node, ov, anim);
        case SvgShapeNode():
          _drawShape(node, ov, anim);
        case SvgImageNode():
          _drawImage(node, ov, anim);
      }
    } finally {
      if (acquired) _releaseSample();
    }
  }

  void _drawWithEffects(
    SvgNode node,
    FastSvgNodeOverride? ov,
    SvgAnimationSample? anim,
    double effectiveOpacity,
    Rect2D Function() getBBox,
    bool isolateLayer,
    void Function() drawBody,
  ) {
    final hasClip = node.clipIndex != null;
    final hasInsetClip = anim?.clipInset != null;
    final hasMask = node.maskIndex != null;
    final hasFilter = node.filterIndex != null;
    final baseTransform = (anim != null && anim.replacesBaseTransform)
        ? anim.transform
        : node.transform;
    final hasTransform = baseTransform != null || ov?.transform != null;
    final hasViewportClip = node is SvgGroupNode && node.viewportClip != null;
    final needSave = hasClip || hasInsetClip || hasTransform || hasViewportClip;

    final savedCtm = _ctm;
    if (needSave) canvas.save();
    try {
      if (node is SvgGroupNode && node.viewportClip != null) {
        canvas.clipRect(node.viewportClip!);
      }
      if (baseTransform case final xf?) {
        _pushTransform(xf);
      }
      if (ov?.transform case final extraXf?) {
        _pushTransform(extraXf);
      }
      if (hasInsetClip) {
        final insetRect = anim!.clipInset!.resolveRect(getBBox());
        if (insetRect.isEmpty) return;
        canvas.clipRect(insetRect);
      }
      if (node.clipIndex case final clipIdx?) {
        if (!_applyClip(clipIdx, getBBox)) return;
      }

      void emitFiltered() {
        if (hasFilter) {
          final filter = scene.filters[node.filterIndex!];
          final bbox =
              filter.units == SvgUnits.objectBoundingBox ||
                  filter.primitiveUnits == SvgUnits.objectBoundingBox
              ? getBBox()
              : null;
          final region = filter.resolveRegion(bbox);
          final devScale = math.max(
            math.sqrt(_ctm.a * _ctm.a + _ctm.b * _ctm.b),
            math.sqrt(_ctm.c * _ctm.c + _ctm.d * _ctm.d),
          );
          executeSvgFilter(
            canvas,
            filter,
            region,
            bbox,
            currentColor,
            drawBody,
            drawSourceGraphicOn: (target, targetCtm) =>
                _withOffscreenCanvas(target, targetCtm, drawBody),
            deviceScale: devScale,
            tokens: context.tokens,
            defaultTokens: scene.defaultTokens,
            needsSourceIsolation: scene._nodeNeedsFilterIsolation(node),
          );
        } else {
          drawBody();
        }
      }

      void emitMasked() {
        if (!hasMask) {
          emitFiltered();
          return;
        }
        final mask = scene.masks[node.maskIndex!];
        final needsBBox =
            mask.units == SvgUnits.objectBoundingBox ||
            mask.contentUnits == SvgUnits.objectBoundingBox;
        final bbox = needsBBox ? getBBox() : null;
        final maskBounds = mask.resolveBounds(bbox);
        if (maskBounds.isEmpty) return;

        final matteMode = mask.maskType == SvgMaskType.alpha
            ? MatteMode2D.alpha
            : MatteMode2D.svgLuminance;
        canvas.compositeMatte(
          maskBounds,
          mode: matteMode,
          isolateMatte: true,
          content: (_) => emitFiltered(),
          matte: (_) {
            final savedMaskCtm = _ctm;
            final applyBBox =
                mask.contentUnits == SvgUnits.objectBoundingBox &&
                bbox != null &&
                !bbox.isEmpty;
            if (applyBBox) {
              canvas.save();
              _pushTransform(
                Affine2D(bbox.width, 0, 0, bbox.height, bbox.left, bbox.top),
              );
            }
            try {
              for (final child in mask.children) {
                drawNode(child);
              }
            } finally {
              if (applyBBox) canvas.restore();
              _ctm = savedMaskCtm;
            }
          },
        );
      }

      // GPU offscreen subtree cache for <filter> and <mask> nodes:
      // Impeller/Skia already rasterizes every filter and mask into transient
      // offscreen MSAA render targets on every frame. Caching the composited
      // GPU texture once at 2x supersampling in FlutterVectorImageCache turns
      // dozens of nested per-frame saveLayers and Gaussian blurs into a single
      // drawImageRect quad while staying crisp under zoom.
      if (canvas is! SoftwareVectorCanvas &&
          !_hasOverrides &&
          !_hasActiveAnimation &&
          _contextFill is SvgNoPaint &&
          _contextStroke is SvgNoPaint &&
          (hasFilter || hasMask) &&
          !identical(node, _skipEffectCacheNode)) {
        final effectBounds = _resolveGpuEffectBounds(node, getBBox);
        if (effectBounds != null) {
          if (effectBounds.isEmpty) return;
          final alpha = isolateLayer
              ? (effectiveOpacity * 255.0).round().clamp(0, 255)
              : 255;
          if (alpha == 0) return;
          final sx = math.sqrt(_ctm.a * _ctm.a + _ctm.b * _ctm.b);
          final sy = math.sqrt(_ctm.c * _ctm.c + _ctm.d * _ctm.d);
          final baseSx = sx > 0 ? sx : 1.0;
          final baseSy = sy > 0 ? sy : 1.0;
          final superScale = (baseSx < 1.5 && baseSy < 1.5) ? 2.0 : 1.0;
          final texW = (effectBounds.width * baseSx * superScale).ceil().clamp(
            1,
            1024,
          );
          final texH = (effectBounds.height * baseSy * superScale).ceil().clamp(
            1,
            1024,
          );
          final cacheKey = (
            'svg_effect',
            node,
            texW,
            texH,
            currentColor.argb,
            _resolvedImagesKey,
            effectBounds.left,
            effectBounds.top,
            effectBounds.right,
            effectBounds.bottom,
          );
          final scaleX = texW / effectBounds.width;
          final scaleY = texH / effectBounds.height;
          final mapToTex = Affine2D(
            scaleX,
            0,
            0,
            scaleY,
            -effectBounds.left * scaleX,
            -effectBounds.top * scaleY,
          );
          final cachedImg = canvas.renderOffscreenImage(texW, texH, (
            offCanvas,
          ) {
            offCanvas.transform(mapToTex);
            final offScratch = _DrawScratch(
              scene,
              offCanvas,
              currentColor,
              mapToTex,
              context,
              skipEffectCacheNode: node,
            );
            offScratch._drawNodeWithoutTransformClipOrIsolation(node, getBBox);
          }, cacheKey: cacheKey);
          if (cachedImg != null) {
            final paint = VectorPaint()
              ..color = Color32.fromARGB(alpha, 255, 255, 255)
              ..blendMode = isolateLayer ? node.blendMode : BlendMode2D.srcOver
              ..filterQuality = FilterQuality2D.medium;
            canvas.drawImageRect(
              cachedImg,
              Rect2D.fromLTWH(
                0,
                0,
                cachedImg.width.toDouble(),
                cachedImg.height.toDouble(),
              ),
              effectBounds,
              paint,
            );
            return;
          }
        }
      }

      if (isolateLayer) {
        final alpha = (effectiveOpacity * 255.0).round().clamp(0, 255);
        final layerPaint = VectorPaint()
          ..color = Color32.fromARGB(alpha, 0, 0, 0)
          ..blendMode = node.blendMode;
        final layerBounds = (!_hasOverrides && !_hasActiveAnimation)
            ? scene._computePaintBounds(node)
            : null;
        canvas.saveLayer(layerBounds, layerPaint);
        try {
          emitMasked();
        } finally {
          canvas.restore();
        }
      } else {
        emitMasked();
      }
    } finally {
      if (needSave) canvas.restore();
      _ctm = savedCtm;
    }
  }

  Rect2D? _resolveGpuEffectBounds(SvgNode node, Rect2D Function() getBBox) {
    Rect2D? bounds;
    if (node.filterIndex case final fi?) {
      final filter = scene.filters[fi];
      final bbox =
          filter.units == SvgUnits.objectBoundingBox ||
              filter.primitiveUnits == SvgUnits.objectBoundingBox
          ? getBBox()
          : null;
      bounds = filter.resolveRegion(bbox);
    }
    if (node.maskIndex case final mi?) {
      final mask = scene.masks[mi];
      final needsBBox =
          mask.units == SvgUnits.objectBoundingBox ||
          mask.contentUnits == SvgUnits.objectBoundingBox;
      final bbox = needsBBox ? getBBox() : null;
      final maskBounds = mask.resolveBounds(bbox);
      if (bounds == null) {
        bounds = maskBounds;
      } else {
        final l = math.max(bounds.left, maskBounds.left);
        final t = math.max(bounds.top, maskBounds.top);
        final r = math.min(bounds.right, maskBounds.right);
        final b = math.min(bounds.bottom, maskBounds.bottom);
        bounds = r <= l || b <= t ? Rect2D.zero : Rect2D.fromLTRB(l, t, r, b);
      }
    }
    if (bounds == null) return null;
    if (!bounds.left.isFinite ||
        !bounds.top.isFinite ||
        !bounds.right.isFinite ||
        !bounds.bottom.isFinite) {
      return null;
    }
    return bounds;
  }

  /// Renders [node]'s filter/mask/body onto `this.canvas` assuming the node's
  /// own transform, viewportClip, clipPath, and outer opacity/blendMode are
  /// already handled by the caller (used by the GPU effect offscreen cache).
  void _drawNodeWithoutTransformClipOrIsolation(
    SvgNode node,
    Rect2D Function() getBBox,
  ) {
    final hasFilter = node.filterIndex != null;
    final hasMask = node.maskIndex != null;

    void drawBody() {
      switch (node) {
        case SvgGroupNode():
          for (final child in node.children) {
            drawNode(child);
          }
        case SvgShapeNode():
          _drawShapeBodyDirect(node);
        case SvgImageNode():
          _drawImageBodyDirect(node);
      }
    }

    void emitFiltered() {
      if (hasFilter) {
        final filter = scene.filters[node.filterIndex!];
        final bbox =
            filter.units == SvgUnits.objectBoundingBox ||
                filter.primitiveUnits == SvgUnits.objectBoundingBox
            ? getBBox()
            : null;
        final region = filter.resolveRegion(bbox);
        final devScale = math.max(
          math.sqrt(_ctm.a * _ctm.a + _ctm.b * _ctm.b),
          math.sqrt(_ctm.c * _ctm.c + _ctm.d * _ctm.d),
        );
        executeSvgFilter(
          canvas,
          filter,
          region,
          bbox,
          currentColor,
          drawBody,
          drawSourceGraphicOn: (target, targetCtm) =>
              _withOffscreenCanvas(target, targetCtm, drawBody),
          deviceScale: devScale,
          tokens: context.tokens,
          defaultTokens: scene.defaultTokens,
          needsSourceIsolation: scene._nodeNeedsFilterIsolation(node),
        );
      } else {
        drawBody();
      }
    }

    if (!hasMask) {
      emitFiltered();
      return;
    }
    final mask = scene.masks[node.maskIndex!];
    final needsBBox =
        mask.units == SvgUnits.objectBoundingBox ||
        mask.contentUnits == SvgUnits.objectBoundingBox;
    final bbox = needsBBox ? getBBox() : null;
    final maskBounds = mask.resolveBounds(bbox);
    if (maskBounds.isEmpty) return;

    final matteMode = mask.maskType == SvgMaskType.alpha
        ? MatteMode2D.alpha
        : MatteMode2D.svgLuminance;
    canvas.compositeMatte(
      maskBounds,
      mode: matteMode,
      isolateMatte: true,
      content: (_) => emitFiltered(),
      matte: (_) {
        final savedMaskCtm = _ctm;
        final applyBBox =
            mask.contentUnits == SvgUnits.objectBoundingBox &&
            bbox != null &&
            !bbox.isEmpty;
        if (applyBBox) {
          canvas.save();
          _pushTransform(
            Affine2D(bbox.width, 0, 0, bbox.height, bbox.left, bbox.top),
          );
        }
        try {
          for (final child in mask.children) {
            drawNode(child);
          }
        } finally {
          if (applyBBox) canvas.restore();
          _ctm = savedMaskCtm;
        }
      },
    );
  }

  void _drawShapeBodyDirect(SvgShapeNode shape) {
    final geom = scene.geometries[shape.geometryIndex];
    final hasFill =
        shape.fill is! SvgNoPaint &&
        shape.fillOpacity > 0.0 &&
        geom.canEncloseArea;
    final effectiveStrokeWidth = shape.strokeWidth * context.strokeWidthScale;
    final hasStroke =
        shape.stroke is! SvgNoPaint &&
        shape.strokeOpacity > 0.0 &&
        effectiveStrokeWidth > 0.0;
    final hasMarkers =
        shape.markerStartIndex != null ||
        shape.markerMidIndex != null ||
        shape.markerEndIndex != null;
    final layerRank = _shapeLayerRank++;
    for (final step in shape.paintOrder) {
      switch (step) {
        case SvgPaintStep.fill:
          if (!hasFill) continue;
          final resolvedFill = _resolvePaintSource(shape.fill);
          if (context.palette == null &&
              resolvedFill is SvgPatternPaint &&
              _tryDrawVectorPatternFill(
                shape,
                scene.patterns[resolvedFill.patternIndex],
                geom,
                shape.fillOpacity.clamp(0.0, 1.0),
              )) {
            continue;
          }
          final paint = _obtainFillPaint(shape, null, 1.0, geom, layerRank);
          if (paint != null) {
            final path = scene._resolvePath(
              canvas,
              shape.geometryIndex,
              shape.fillRule,
            );
            canvas.drawBezierPath(path, paint);
          }
        case SvgPaintStep.stroke:
          if (!hasStroke) continue;
          final paint = _obtainStrokePaint(
            shape,
            null,
            1.0,
            effectiveStrokeWidth,
            geom,
            layerRank,
          );
          if (paint != null) {
            if (shape.nonScalingStroke) {
              _drawNonScalingStroke(geom, shape, paint);
            } else if (shape.strokeDashArray case final dash?) {
              _drawDashedStroke(geom, dash, shape.strokeDashOffset, paint);
            } else {
              final path = scene._resolvePath(
                canvas,
                shape.geometryIndex,
                shape.fillRule,
              );
              canvas.drawBezierPath(path, paint);
            }
          }
        case SvgPaintStep.markers:
          if (hasMarkers) _drawMarkers(geom, shape);
      }
    }
  }

  void _drawImageBodyDirect(SvgImageNode node) {
    final asset = scene.images[node.imageIndex];
    final embedded = asset.embeddedScene;
    final VectorImage? raster = embedded == null
        ? _resolveVectorImage(node.imageIndex)
        : null;
    if (embedded == null && raster == null) return;
    final intrinsicW = embedded != null
        ? embedded.width
        : raster!.width.toDouble();
    final intrinsicH = embedded != null
        ? embedded.height
        : raster!.height.toDouble();
    final dstW = node.width ?? intrinsicW;
    final dstH = node.height ?? intrinsicH;
    if (dstW <= 0 || dstH <= 0 || intrinsicW <= 0 || intrinsicH <= 0) return;
    final dstRect = Rect2D.fromLTWH(node.x, node.y, dstW, dstH);
    if (embedded != null) {
      final srcRect = Rect2D.fromLTWH(0, 0, embedded.width, embedded.height);
      final parXf = node.preserveAspectRatio.computeTransform(srcRect, dstRect);
      final mappedDst = Rect2D.fromLTWH(
        parXf.tx,
        parXf.ty,
        embedded.width * parXf.a,
        embedded.height * parXf.d,
      );
      canvas.save();
      try {
        canvas.clipRect(dstRect);
        embedded.draw(
          canvas,
          viewport: mappedDst,
          context: FastSvgDrawContext(
            currentColor: currentColor,
            tokens: context.tokens,
            palette: context.palette,
            strokeWidthScale: context.strokeWidthScale,
          ),
        );
      } finally {
        canvas.restore();
      }
      return;
    }
    final img = raster!;
    final srcRect = Rect2D.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final parXf = node.preserveAspectRatio.computeTransform(srcRect, dstRect);
    final mappedDst = Rect2D.fromLTWH(
      parXf.tx,
      parXf.ty,
      img.width * parXf.a,
      img.height * parXf.d,
    );
    final paint = VectorPaint()..filterQuality = node.filterQuality;
    final needsClip =
        node.preserveAspectRatio.slice ||
        mappedDst.left < dstRect.left - 0.01 ||
        mappedDst.top < dstRect.top - 0.01 ||
        mappedDst.right > dstRect.right + 0.01 ||
        mappedDst.bottom > dstRect.bottom + 0.01;
    if (needsClip) {
      canvas.save();
      try {
        canvas.clipRect(dstRect);
        canvas.drawImageRect(img, srcRect, mappedDst, paint);
      } finally {
        canvas.restore();
      }
    } else {
      canvas.drawImageRect(img, srcRect, mappedDst, paint);
    }
  }

  void _drawGroup(
    SvgGroupNode group,
    FastSvgNodeOverride? ov,
    SvgAnimationSample? anim,
  ) {
    if (group.children.isEmpty) return;
    final baseOpacity = anim?.opacity ?? group.opacity;
    final effectiveOpacity = (baseOpacity * (ov?.opacity ?? 1.0)).clamp(
      0.0,
      1.0,
    );
    final isolate =
        effectiveOpacity < 1.0 ||
        group.blendMode != BlendMode2D.srcOver ||
        group.isolate;
    Rect2D? bbox;
    final prevInheritedDashOffset = _inheritedStrokeDashOffset;
    if (anim?.strokeDashOffset != null) {
      _inheritedStrokeDashOffset = anim!.strokeDashOffset;
    }
    try {
      _drawWithEffects(
        group,
        ov,
        anim,
        effectiveOpacity,
        () => bbox ??= scene._computeNodeBounds(group),
        isolate,
        () {
          for (final child in group.children) {
            drawNode(child);
          }
        },
      );
    } finally {
      _inheritedStrokeDashOffset = prevInheritedDashOffset;
    }
  }

  VectorImage? _resolveVectorImage(int imageIndex) {
    if (imageIndex < 0 || imageIndex >= scene.images.length) return null;
    if (context.resolvedImages[imageIndex] case final explicit?) {
      return explicit;
    }
    final bytes = scene.images[imageIndex].encodedBytes;
    if (bytes == null) return null;
    // Lazy native C11 decode for headless Dart CLI & CPU worker isolates.
    const nativeDecoder = NativeVectorImageDecoder();
    if (!nativeDecoder.isSupported) return null;
    final map = FastSvgScene._autoDecodedImages[scene] ??=
        <int, PixelVectorImage?>{};
    if (map.containsKey(imageIndex)) return map[imageIndex];
    final decoded = nativeDecoder.decode(
      bytes,
      options: ImageDecodeOptions(
        maxDimension: scene.limits.maxImageDimension,
        maxPixels: scene.limits.maxImagePixels,
      ),
    );
    return map[imageIndex] = decoded;
  }

  void _drawImage(
    SvgImageNode node,
    FastSvgNodeOverride? ov,
    SvgAnimationSample? anim,
  ) {
    final visible = ov?.visible ?? node.visible;
    if (!visible) return;
    final baseOpacity = anim?.opacity ?? node.opacity;
    final effectiveOpacity = (baseOpacity * (ov?.opacity ?? 1.0)).clamp(
      0.0,
      1.0,
    );
    if (effectiveOpacity <= 0.0) return;

    final asset = scene.images[node.imageIndex];
    final embedded = asset.embeddedScene;
    final VectorImage? raster = embedded == null
        ? _resolveVectorImage(node.imageIndex)
        : null;
    if (embedded == null && raster == null) return;

    final intrinsicW = embedded != null
        ? embedded.width
        : raster!.width.toDouble();
    final intrinsicH = embedded != null
        ? embedded.height
        : raster!.height.toDouble();
    final dstW = node.width ?? intrinsicW;
    final dstH = node.height ?? intrinsicH;
    if (dstW <= 0 || dstH <= 0 || intrinsicW <= 0 || intrinsicH <= 0) return;

    final dstRect = Rect2D.fromLTWH(node.x, node.y, dstW, dstH);
    final hasFilterOrMask = node.filterIndex != null || node.maskIndex != null;
    final isolateLayer =
        node.blendMode != BlendMode2D.srcOver ||
        node.isolate ||
        (effectiveOpacity < 1.0 && (embedded != null || hasFilterOrMask));
    final foldedOpacity = isolateLayer ? 1.0 : effectiveOpacity;

    _drawWithEffects(
      node,
      ov,
      anim,
      effectiveOpacity,
      () => dstRect,
      isolateLayer,
      () {
        if (embedded != null) {
          final srcRect = Rect2D.fromLTWH(
            0,
            0,
            embedded.width,
            embedded.height,
          );
          final parXf = node.preserveAspectRatio.computeTransform(
            srcRect,
            dstRect,
          );
          final mappedDst = Rect2D.fromLTWH(
            parXf.tx,
            parXf.ty,
            embedded.width * parXf.a,
            embedded.height * parXf.d,
          );
          canvas.save();
          try {
            canvas.clipRect(dstRect);
            embedded.draw(
              canvas,
              viewport: mappedDst,
              context: FastSvgDrawContext(
                currentColor: currentColor,
                tokens: context.tokens,
                palette: context.palette,
                strokeWidthScale: context.strokeWidthScale,
              ),
            );
          } finally {
            canvas.restore();
          }
          return;
        }

        final img = raster!;
        final srcRect = Rect2D.fromLTWH(
          0,
          0,
          img.width.toDouble(),
          img.height.toDouble(),
        );
        final parXf = node.preserveAspectRatio.computeTransform(
          srcRect,
          dstRect,
        );
        final mappedDst = Rect2D.fromLTWH(
          parXf.tx,
          parXf.ty,
          img.width * parXf.a,
          img.height * parXf.d,
        );
        final alpha = (foldedOpacity * 255.0).round().clamp(0, 255);
        if (alpha == 0) return;
        final paint = VectorPaint()
          ..color = Color32.fromARGB(alpha, 255, 255, 255)
          ..filterQuality = node.filterQuality;
        final needsClip =
            node.preserveAspectRatio.slice ||
            mappedDst.left < dstRect.left - 0.01 ||
            mappedDst.top < dstRect.top - 0.01 ||
            mappedDst.right > dstRect.right + 0.01 ||
            mappedDst.bottom > dstRect.bottom + 0.01;
        if (needsClip) {
          canvas.save();
          try {
            canvas.clipRect(dstRect);
            canvas.drawImageRect(img, srcRect, mappedDst, paint);
          } finally {
            canvas.restore();
          }
        } else {
          canvas.drawImageRect(img, srcRect, mappedDst, paint);
        }
      },
    );
  }

  void _drawShape(
    SvgShapeNode shape,
    FastSvgNodeOverride? ov,
    SvgAnimationSample? anim,
  ) {
    final visible = ov?.visible ?? shape.visible;
    if (!visible) return;

    final baseOpacity = anim?.opacity ?? shape.opacity;
    final effectiveOpacity = (baseOpacity * (ov?.opacity ?? 1.0)).clamp(
      0.0,
      1.0,
    );
    final effectiveDashOffset =
        anim?.strokeDashOffset ??
        _inheritedStrokeDashOffset ??
        shape.strokeDashOffset;
    final effectiveOv =
        (anim?.fillColor != null ||
            anim?.strokeColor != null ||
            anim?.strokeWidth != null)
        ? FastSvgNodeOverride(
            fill: ov?.fill ?? anim?.fillColor,
            stroke: ov?.stroke ?? anim?.strokeColor,
            strokeWidth: ov?.strokeWidth ?? anim?.strokeWidth,
            strokeWidthScale: ov?.strokeWidthScale,
            opacity: ov?.opacity,
            visible: ov?.visible,
            transform: ov?.transform,
          )
        : ov;
    final effectiveStrokeWidth =
        (effectiveOv?.strokeWidth ?? shape.strokeWidth) *
        (effectiveOv?.strokeWidthScale ?? 1.0) *
        context.strokeWidthScale;

    final geom = scene.geometries[shape.geometryIndex];
    final hasFill =
        (effectiveOv?.fill != null ||
            (shape.fill is! SvgNoPaint && shape.fillOpacity > 0.0)) &&
        geom.canEncloseArea;
    final hasStroke =
        (effectiveOv?.stroke != null ||
            (shape.stroke is! SvgNoPaint && shape.strokeOpacity > 0.0)) &&
        effectiveStrokeWidth > 0.0;
    final hasMarkers =
        shape.markerStartIndex != null ||
        shape.markerMidIndex != null ||
        shape.markerEndIndex != null;
    if (!hasFill && !hasStroke && !hasMarkers) return;

    final layerRank = _shapeLayerRank++;
    final hasFilterOrMask =
        shape.filterIndex != null || shape.maskIndex != null;
    final isolateLayer =
        shape.blendMode != BlendMode2D.srcOver ||
        shape.isolate ||
        (effectiveOpacity < 1.0 &&
            ((hasFill && hasStroke) || hasMarkers || hasFilterOrMask));
    final foldedOpacity = isolateLayer ? 1.0 : effectiveOpacity;

    // Zero-closure fast path for plain shapes (majority of SVG icons).
    if (!isolateLayer &&
        !hasFilterOrMask &&
        !hasMarkers &&
        shape.transform == null &&
        effectiveOv?.transform == null &&
        anim?.transform == null &&
        anim?.clipInset == null &&
        shape.clipIndex == null &&
        identical(shape.paintOrder, defaultPaintOrder)) {
      if (hasFill) {
        final resolvedFill = _resolvePaintSource(shape.fill);
        if (effectiveOv?.fill == null &&
            context.palette == null &&
            resolvedFill is SvgPatternPaint &&
            _tryDrawVectorPatternFill(
              shape,
              scene.patterns[resolvedFill.patternIndex],
              geom,
              (shape.fillOpacity * foldedOpacity).clamp(0.0, 1.0),
            )) {
          // Drawn via crisp pure-vector tile replay.
        } else {
          final paint = _obtainFillPaint(
            shape,
            effectiveOv,
            foldedOpacity,
            geom,
            layerRank,
          );
          if (paint != null) {
            final path = scene._resolvePath(
              canvas,
              shape.geometryIndex,
              shape.fillRule,
            );
            canvas.drawBezierPath(path, paint);
          }
        }
      }
      if (hasStroke) {
        final paint = _obtainStrokePaint(
          shape,
          effectiveOv,
          foldedOpacity,
          effectiveStrokeWidth,
          geom,
          layerRank,
        );
        if (paint != null) {
          if (shape.nonScalingStroke) {
            _drawNonScalingStroke(
              geom,
              shape,
              paint,
              dashOffset: effectiveDashOffset,
            );
          } else if (shape.strokeDashArray case final dash?) {
            _drawDashedStroke(geom, dash, effectiveDashOffset, paint);
          } else {
            final path = scene._resolvePath(
              canvas,
              shape.geometryIndex,
              shape.fillRule,
            );
            canvas.drawBezierPath(path, paint);
          }
        }
      }
      return;
    }

    Rect2D? bbox;
    Rect2D getBBox() => bbox ??= geom.getBounds();

    _drawWithEffects(
      shape,
      effectiveOv,
      anim,
      effectiveOpacity,
      getBBox,
      isolateLayer,
      () {
        for (final step in shape.paintOrder) {
          switch (step) {
            case SvgPaintStep.fill:
              if (!hasFill) continue;
              final resolvedFill = _resolvePaintSource(shape.fill);
              if (effectiveOv?.fill == null &&
                  context.palette == null &&
                  resolvedFill is SvgPatternPaint &&
                  _tryDrawVectorPatternFill(
                    shape,
                    scene.patterns[resolvedFill.patternIndex],
                    geom,
                    (shape.fillOpacity * foldedOpacity).clamp(0.0, 1.0),
                  )) {
                continue;
              }
              final paint = _obtainFillPaint(
                shape,
                effectiveOv,
                foldedOpacity,
                geom,
                layerRank,
              );
              if (paint != null) {
                final path = scene._resolvePath(
                  canvas,
                  shape.geometryIndex,
                  shape.fillRule,
                );
                canvas.drawBezierPath(path, paint);
              }

            case SvgPaintStep.stroke:
              if (!hasStroke) continue;
              final paint = _obtainStrokePaint(
                shape,
                effectiveOv,
                foldedOpacity,
                effectiveStrokeWidth,
                geom,
                layerRank,
              );
              if (paint != null) {
                if (shape.nonScalingStroke) {
                  _drawNonScalingStroke(
                    geom,
                    shape,
                    paint,
                    dashOffset: effectiveDashOffset,
                  );
                } else if (shape.strokeDashArray case final dash?) {
                  _drawDashedStroke(geom, dash, effectiveDashOffset, paint);
                } else {
                  final path = scene._resolvePath(
                    canvas,
                    shape.geometryIndex,
                    shape.fillRule,
                  );
                  canvas.drawBezierPath(path, paint);
                }
              }

            case SvgPaintStep.markers:
              if (hasMarkers) {
                _drawMarkers(geom, shape);
              }
          }
        }
      },
    );
  }

  /// Resolves a [SvgPaintSource] to its effective paint, applying runtime
  /// [SvgTokenPaint], [FastSvgNodeOverride], and [FastSvgPalette] when active.
  VectorPaint? _obtainFillPaint(
    SvgShapeNode shape,
    FastSvgNodeOverride? ov,
    double foldedOpacity,
    DartVectorPath geom,
    int layerRank,
  ) {
    final opacity = (shape.fillOpacity * foldedOpacity).clamp(0.0, 1.0);
    if (opacity <= 0.0) return null;

    // Fast path when no runtime overrides / tokens / palette are active.
    final source = shape.fill;
    if (!_hasOverrides &&
        source is! SvgTokenPaint &&
        source is! SvgContextPaint) {
      final cached = FastSvgScene._shapeFillPaints[shape];
      if (source is SvgSolidPaint) {
        if (cached != null) return cached;
        final a = (((source.color.argb >>> 24) * opacity).round()).clamp(
          0,
          255,
        );
        if (a == 0) return null;
        final p = VectorPaint()
          ..style = VectorStyle.fill
          ..isAntiAlias = shape.antiAlias
          ..color = Color32((a << 24) | (source.color.argb & 0x00FFFFFF));
        return FastSvgScene._shapeFillPaints[shape] = p;
      }
      if (source is SvgCurrentColorPaint) {
        final base = source.localColor ?? currentColor;
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a == 0) return null;
        final argb = (a << 24) | (base.argb & 0x00FFFFFF);
        if (cached != null) {
          if (FastSvgScene._shapeFillCurrentColor[shape] != argb) {
            cached.color = Color32(argb);
            FastSvgScene._shapeFillCurrentColor[shape] = argb;
          }
          return cached;
        }
        final p = VectorPaint()
          ..style = VectorStyle.fill
          ..isAntiAlias = shape.antiAlias
          ..color = Color32(argb);
        FastSvgScene._shapeFillCurrentColor[shape] = argb;
        return FastSvgScene._shapeFillPaints[shape] = p;
      }
      if (source is SvgGradientPaint) {
        final def = scene.gradients[source.gradientIndex];
        final dynamicStops = def.stops.any(
          (s) => s.isCurrentColor || s.tokenName != null,
        );
        if (!dynamicStops && cached != null) return cached;
        final p = _buildGradientPaint(
          def,
          opacity,
          VectorStyle.fill,
          shape.antiAlias,
          geom.getBounds,
        );
        if (!dynamicStops && p != null) {
          FastSvgScene._shapeFillPaints[shape] = p;
        }
        return p;
      }
      if (source is SvgPatternPaint) {
        return _buildPatternPaint(
          scene.patterns[source.patternIndex],
          opacity,
          VectorStyle.fill,
          shape.antiAlias,
          geom.getBounds,
        );
      }
      return null;
    }

    // Dynamic override / token / palette path.
    if (ov?.fill case final overrideColor?) {
      final a = (((overrideColor.argb >>> 24) * opacity).round()).clamp(0, 255);
      if (a == 0) return null;
      return VectorPaint()
        ..style = VectorStyle.fill
        ..isAntiAlias = shape.antiAlias
        ..color = Color32((a << 24) | (overrideColor.argb & 0x00FFFFFF));
    }

    final resolved = _resolvePaintSource(source);
    if (context.palette case final pal?) {
      if (resolved is SvgNoPaint) return null;
      final baseAlpha = switch (resolved) {
        SvgSolidPaint(:final color) =>
          (((color.argb >>> 24) * opacity).round()).clamp(0, 255),
        SvgCurrentColorPaint(:final localColor) =>
          ((((localColor ?? currentColor).argb >>> 24) * opacity).round())
              .clamp(0, 255),
        _ => (opacity * 255.0).round().clamp(0, 255),
      };
      if (baseAlpha == 0) return null;
      final col = pal.resolve(shape.semanticRole, layerRank, baseAlpha);
      if ((col.argb >>> 24) == 0) return null;
      return VectorPaint()
        ..style = VectorStyle.fill
        ..isAntiAlias = shape.antiAlias
        ..color = col;
    }

    return _buildDynamicPaint(
      resolved,
      opacity,
      VectorStyle.fill,
      shape.antiAlias,
      geom.getBounds,
    );
  }

  VectorPaint? _obtainStrokePaint(
    SvgShapeNode shape,
    FastSvgNodeOverride? ov,
    double foldedOpacity,
    double strokeWidth,
    DartVectorPath geom,
    int layerRank,
  ) {
    final opacity = (shape.strokeOpacity * foldedOpacity).clamp(0.0, 1.0);
    if (opacity <= 0.0 || strokeWidth <= 0.0) return null;

    final source = shape.stroke;
    if (!_hasOverrides &&
        source is! SvgTokenPaint &&
        source is! SvgContextPaint) {
      final cached = FastSvgScene._shapeStrokePaints[shape];
      if (source is SvgSolidPaint) {
        if (cached != null) return cached;
        final a = (((source.color.argb >>> 24) * opacity).round()).clamp(
          0,
          255,
        );
        if (a == 0) return null;
        final p = VectorPaint()
          ..style = VectorStyle.stroke
          ..isAntiAlias = shape.antiAlias
          ..strokeWidth = strokeWidth
          ..strokeCap = shape.strokeCap
          ..strokeJoin = shape.strokeJoin
          ..strokeMiterLimit = shape.strokeMiterLimit
          ..color = Color32((a << 24) | (source.color.argb & 0x00FFFFFF));
        return FastSvgScene._shapeStrokePaints[shape] = p;
      }
      if (source is SvgCurrentColorPaint) {
        final base = source.localColor ?? currentColor;
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a == 0) return null;
        final argb = (a << 24) | (base.argb & 0x00FFFFFF);
        if (cached != null) {
          if (FastSvgScene._shapeStrokeCurrentColor[shape] != argb) {
            cached.color = Color32(argb);
            FastSvgScene._shapeStrokeCurrentColor[shape] = argb;
          }
          return cached;
        }
        final p = VectorPaint()
          ..style = VectorStyle.stroke
          ..isAntiAlias = shape.antiAlias
          ..strokeWidth = strokeWidth
          ..strokeCap = shape.strokeCap
          ..strokeJoin = shape.strokeJoin
          ..strokeMiterLimit = shape.strokeMiterLimit
          ..color = Color32(argb);
        FastSvgScene._shapeStrokeCurrentColor[shape] = argb;
        return FastSvgScene._shapeStrokePaints[shape] = p;
      }
      if (source is SvgGradientPaint) {
        final def = scene.gradients[source.gradientIndex];
        final dynamicStops = def.stops.any(
          (s) => s.isCurrentColor || s.tokenName != null,
        );
        if (!dynamicStops && cached != null) return cached;
        final p = _buildGradientPaint(
          def,
          opacity,
          VectorStyle.stroke,
          shape.antiAlias,
          geom.getBounds,
        );
        if (p != null) {
          p
            ..strokeWidth = strokeWidth
            ..strokeCap = shape.strokeCap
            ..strokeJoin = shape.strokeJoin
            ..strokeMiterLimit = shape.strokeMiterLimit;
          if (!dynamicStops) FastSvgScene._shapeStrokePaints[shape] = p;
        }
        return p;
      }
      if (source is SvgPatternPaint) {
        final p = _buildPatternPaint(
          scene.patterns[source.patternIndex],
          opacity,
          VectorStyle.stroke,
          shape.antiAlias,
          geom.getBounds,
        );
        if (p != null) {
          p
            ..strokeWidth = strokeWidth
            ..strokeCap = shape.strokeCap
            ..strokeJoin = shape.strokeJoin
            ..strokeMiterLimit = shape.strokeMiterLimit;
        }
        return p;
      }
      return null;
    }

    VectorPaint? p;
    if (ov?.stroke case final overrideColor?) {
      final a = (((overrideColor.argb >>> 24) * opacity).round()).clamp(0, 255);
      if (a == 0) return null;
      p = VectorPaint()
        ..style = VectorStyle.stroke
        ..isAntiAlias = shape.antiAlias
        ..color = Color32((a << 24) | (overrideColor.argb & 0x00FFFFFF));
    } else {
      final resolved = _resolvePaintSource(source);
      if (context.palette case final pal?) {
        if (resolved is SvgNoPaint) return null;
        final baseAlpha = switch (resolved) {
          SvgSolidPaint(:final color) =>
            (((color.argb >>> 24) * opacity).round()).clamp(0, 255),
          SvgCurrentColorPaint(:final localColor) =>
            ((((localColor ?? currentColor).argb >>> 24) * opacity).round())
                .clamp(0, 255),
          _ => (opacity * 255.0).round().clamp(0, 255),
        };
        if (baseAlpha == 0) return null;
        final col = pal.resolve(shape.semanticRole, layerRank, baseAlpha);
        if ((col.argb >>> 24) == 0) return null;
        p = VectorPaint()
          ..style = VectorStyle.stroke
          ..isAntiAlias = shape.antiAlias
          ..color = col;
      } else {
        p = _buildDynamicPaint(
          resolved,
          opacity,
          VectorStyle.stroke,
          shape.antiAlias,
          geom.getBounds,
        );
      }
    }
    if (p == null) return null;
    return p
      ..strokeWidth = strokeWidth
      ..strokeCap = shape.strokeCap
      ..strokeJoin = shape.strokeJoin
      ..strokeMiterLimit = shape.strokeMiterLimit;
  }

  SvgPaintSource _contextFill = const SvgNoPaint();
  SvgPaintSource _contextStroke = const SvgNoPaint();
  SvgPaintSource _resolvePaintSource(SvgPaintSource source) {
    var cur = source;
    for (var depth = 0; depth < 8 && cur is SvgTokenPaint; depth++) {
      // The compiler captured the declaration in scope in fallback.
      final tok = context.tokens[cur.tokenName];
      if (tok != null) return SvgSolidPaint(tok);
      cur = cur.fallback;
    }
    if (cur is SvgContextPaint) {
      return cur.stroke ? _contextStroke : _contextFill;
    }
    return cur;
  }

  VectorPaint? _buildDynamicPaint(
    SvgPaintSource source,
    double opacity,
    VectorStyle style,
    bool antiAlias,
    Rect2D Function() getBBox,
  ) {
    switch (source) {
      case SvgNoPaint():
        return null;
      case SvgSolidPaint(:final color):
        final a = (((color.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a == 0) return null;
        return VectorPaint()
          ..style = style
          ..isAntiAlias = antiAlias
          ..color = Color32((a << 24) | (color.argb & 0x00FFFFFF));
      case SvgCurrentColorPaint(:final localColor):
        final base = localColor ?? currentColor;
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a == 0) return null;
        return VectorPaint()
          ..style = style
          ..isAntiAlias = antiAlias
          ..color = Color32((a << 24) | (base.argb & 0x00FFFFFF));
      case SvgGradientPaint(:final gradientIndex):
        return _buildGradientPaint(
          scene.gradients[gradientIndex],
          opacity,
          style,
          antiAlias,
          getBBox,
        );
      case SvgPatternPaint(:final patternIndex):
        return _buildPatternPaint(
          scene.patterns[patternIndex],
          opacity,
          style,
          antiAlias,
          getBBox,
        );
      case SvgTokenPaint() || SvgContextPaint():
        return null;
    }
  }

  /// Resolves tile geometry `(px, py, pw, ph)` and content transform inside
  /// a tile for [pat] applied to [bbox].
  (double px, double py, double pw, double ph, Affine2D contentXf)?
  _resolvePatternGeometry(SvgPatternDef pat, Rect2D bbox) {
    final double px, py, pw, ph;
    if (pat.units == SvgUnits.objectBoundingBox) {
      if (bbox.isEmpty) return null;
      px = bbox.left + pat.x * bbox.width;
      py = bbox.top + pat.y * bbox.height;
      pw = pat.width * bbox.width;
      ph = pat.height * bbox.height;
    } else {
      px = pat.x;
      py = pat.y;
      pw = pat.width;
      ph = pat.height;
    }
    if (pw <= 0 || ph <= 0 || !pw.isFinite || !ph.isFinite) return null;

    final Affine2D contentXf;
    if (pat.viewBox case final vb?) {
      if (vb.width <= 0 || vb.height <= 0) return null;
      contentXf = pat.preserveAspectRatio.computeTransform(
        vb,
        Rect2D.fromLTWH(0, 0, pw, ph),
      );
    } else if (pat.contentUnits == SvgUnits.objectBoundingBox) {
      if (bbox.isEmpty) return null;
      contentXf = Affine2D(bbox.width, 0, 0, bbox.height, 0, 0);
    } else {
      contentXf = Affine2D.identity;
    }
    return (px, py, pw, ph, contentXf);
  }

  /// Zero-copy Figma Image Fill fast path: binds `VectorImageShader` directly
  /// when the pattern is a single `<image>` (or `<use href="#image">`) filling
  /// the entire tile `[0, pw] × [0, ph]`.
  VectorPaint? _tryBuildDirectImagePatternPaint(
    SvgPatternDef pat,
    double px,
    double py,
    double pw,
    double ph,
    Affine2D contentXf,
    double opacity,
    VectorStyle style,
    bool antiAlias,
  ) {
    final imgNode = pat.directImage;
    if (imgNode == null) return null;
    final img = _resolveVectorImage(imgNode.imageIndex);
    if (img == null || img.width <= 0 || img.height <= 0) return null;

    final dstW = imgNode.width ?? img.width.toDouble();
    final dstH = imgNode.height ?? img.height.toDouble();
    if (dstW <= 0 || dstH <= 0) return null;

    final srcRect = Rect2D.fromLTWH(
      0,
      0,
      img.width.toDouble(),
      img.height.toDouble(),
    );
    final imgDstRect = Rect2D.fromLTWH(imgNode.x, imgNode.y, dstW, dstH);
    final parXf = imgNode.preserveAspectRatio.computeTransform(
      srcRect,
      imgDstRect,
    );
    var imgToTile = contentXf;
    if (pat.directImageTransform case final extra?) {
      imgToTile = imgToTile * extra;
    }
    imgToTile = imgToTile * parXf;

    // Only use zero-copy direct shader when the image maps axis-aligned onto
    // the exact tile bounds [0, pw] x [0, ph] (otherwise tile clipping/margins
    // are required and handled by the general pattern path).
    if (imgToTile.b.abs() > 1e-4 || imgToTile.c.abs() > 1e-4) return null;
    final mappedW = img.width * imgToTile.a;
    final mappedH = img.height * imgToTile.d;
    const tol = 0.25;
    if (imgToTile.tx.abs() > tol ||
        imgToTile.ty.abs() > tol ||
        (mappedW - pw).abs() > tol ||
        (mappedH - ph).abs() > tol) {
      return null;
    }

    final alpha = (opacity * 255.0).round().clamp(0, 255);
    if (alpha == 0) return null;
    final patMatrix = pat.transform ?? Affine2D.identity;
    final shaderXf = patMatrix * Affine2D(1, 0, 0, 1, px, py) * imgToTile;
    return VectorPaint()
      ..style = style
      ..isAntiAlias = antiAlias
      ..color = Color32.fromARGB(alpha, 255, 255, 255)
      ..shader = VectorImageShader(
        img,
        tileX: TileMode2D.repeat,
        tileY: TileMode2D.repeat,
        filterQuality: imgNode.filterQuality,
        transform: shaderXf,
      );
  }

  /// Pure-vector pattern fill on GPU canvases (`FlutterVectorCanvas`): clips to
  /// the shape and draws visible tiles synchronously with infinite zoom clarity.
  bool _tryDrawVectorPatternFill(
    SvgShapeNode shape,
    SvgPatternDef pat,
    DartVectorPath geom,
    double opacity,
  ) {
    if (canvas is SoftwareVectorCanvas) return false;
    if (opacity <= 0.0 || pat.children.isEmpty) return true;
    final bbox = geom.getBounds();
    if (bbox.isEmpty) return true;
    final resolved = _resolvePatternGeometry(pat, bbox);
    if (resolved == null) return true;
    final (px, py, pw, ph, contentXf) = resolved;

    // Prefer direct GPU ImageShader for Figma-style single-image fills.
    if (pat.directImage != null) {
      final direct = _tryBuildDirectImagePatternPaint(
        pat,
        px,
        py,
        pw,
        ph,
        contentXf,
        opacity,
        VectorStyle.fill,
        shape.antiAlias,
      );
      if (direct != null) {
        final path = scene._resolvePath(
          canvas,
          shape.geometryIndex,
          shape.fillRule,
        );
        canvas.drawBezierPath(path, direct);
        return true;
      }
    }

    final patMatrix = pat.transform ?? Affine2D.identity;
    // Rotated or skewed tiles develop anti-aliasing seams along shared clipped
    // edges on GPU canvases; route them through seamless GPU tile shaders.
    if (patMatrix.b.abs() > 1e-6 || patMatrix.c.abs() > 1e-6) return false;
    final invPat = patMatrix.inverse;
    if (invPat == null) return true;
    final patBounds = _transformRectBounds(bbox, invPat);
    final ix0 = ((patBounds.left - px) / pw).floor();
    final ix1 = ((patBounds.right - px) / pw).ceil();
    final iy0 = ((patBounds.top - py) / ph).floor();
    final iy1 = ((patBounds.bottom - py) / ph).ceil();
    final totalTiles = (ix1 - ix0) * (iy1 - iy0);
    if (totalTiles <= 0) return true;
    // On GPU canvases, routing > 4 tiles (or any pattern with embedded images)
    // through a single cached offscreen tile + ui.ImageShader(repeat) avoids
    // dozens of nested GPU stencil clip passes per frame.
    if (totalTiles > 4) return false;

    final path = scene._resolvePath(
      canvas,
      shape.geometryIndex,
      shape.fillRule,
    );
    final savedCtm = _ctm;
    canvas.save();
    try {
      canvas.clipPath(path);
      final needOpacityLayer = opacity < 1.0;
      if (needOpacityLayer) {
        final a = (opacity * 255.0).round().clamp(0, 255);
        canvas.saveLayer(
          bbox,
          VectorPaint()..color = Color32.fromARGB(a, 0, 0, 0),
        );
      }
      try {
        if (pat.transform case final xf?) _pushTransform(xf);
        final tileClip = Rect2D.fromLTWH(0, 0, pw, ph);
        for (var iy = iy0; iy < iy1; iy++) {
          for (var ix = ix0; ix < ix1; ix++) {
            final tx = px + ix * pw;
            final ty = py + iy * ph;
            final tileCtm = _ctm;
            canvas.save();
            try {
              _pushTransform(Affine2D(1, 0, 0, 1, tx, ty));
              canvas.clipRect(tileClip);
              if (!identical(contentXf, Affine2D.identity)) {
                _pushTransform(contentXf);
              }
              for (final child in pat.children) {
                drawNode(child);
              }
            } finally {
              canvas.restore();
              _ctm = tileCtm;
            }
          }
        }
      } finally {
        if (needOpacityLayer) canvas.restore();
      }
    } finally {
      canvas.restore();
      _ctm = savedCtm;
    }
    return true;
  }

  /// Builds a tiled `VectorImageShader` paint for [pat] (Figma direct image
  /// fast path, or rasterized 1-tile `PixelVectorImage` for CPU/stroke/dense tiles).
  VectorPaint? _buildPatternPaint(
    SvgPatternDef pat,
    double opacity,
    VectorStyle style,
    bool antiAlias,
    Rect2D Function() getBBox,
  ) {
    if (opacity <= 0.0 || pat.children.isEmpty) return null;
    final bbox = getBBox();
    final resolved = _resolvePatternGeometry(pat, bbox);
    if (resolved == null) return null;
    final (px, py, pw, ph, contentXf) = resolved;

    if (pat.directImage != null) {
      final direct = _tryBuildDirectImagePatternPaint(
        pat,
        px,
        py,
        pw,
        ph,
        contentXf,
        opacity,
        style,
        antiAlias,
      );
      if (direct != null) return direct;
    }

    final patMatrix = pat.transform ?? Affine2D.identity;
    final devPat = _ctm * patMatrix;
    final sx = math.sqrt(devPat.a * devPat.a + devPat.b * devPat.b);
    final sy = math.sqrt(devPat.c * devPat.c + devPat.d * devPat.d);
    final isRotatedOrSkewed = devPat.b.abs() > 1e-4 || devPat.c.abs() > 1e-4;
    // Supersample small tiles 2× on GPU canvases (and rotated/skewed tiles on
    // CPU) so patterns stay sharp under 2×+ zoom and bilinear resampling.
    final rawW = pw * (sx > 0 ? sx : 1.0);
    final rawH = ph * (sy > 0 ? sy : 1.0);
    final superScale =
        ((isRotatedOrSkewed || canvas is! SoftwareVectorCanvas) &&
            rawW <= 128 &&
            rawH <= 128)
        ? 2.0
        : 1.0;
    final tileW = (rawW * superScale).ceil().clamp(1, 1024);
    final tileH = (rawH * superScale).ceil().clamp(1, 1024);

    // Render one seamless tile natively on the active backend (GPU toImageSync
    // on FlutterVectorCanvas, pooled PixelBufferSurface on SoftwareVectorCanvas).
    final tileScale = Affine2D(tileW / pw, 0, 0, tileH / ph, 0, 0);
    final combined = tileScale * contentXf;
    final cacheKey = !_hasOverrides
        ? (
            pat,
            tileW,
            tileH,
            currentColor.argb,
            combined.a,
            combined.b,
            combined.c,
            combined.d,
            combined.tx,
            combined.ty,
            _resolvedImagesKey,
          )
        : null;
    final tileImg = canvas.renderOffscreenImage(tileW, tileH, (offCanvas) {
      offCanvas.transform(combined);
      final tileDrawer = _DrawScratch(
        scene,
        offCanvas,
        currentColor,
        combined,
        context,
      );
      for (final child in pat.children) {
        tileDrawer.drawNode(child);
      }
    }, cacheKey: cacheKey);
    if (tileImg == null) return null;

    final alpha = (opacity * 255.0).round().clamp(0, 255);
    if (alpha == 0) return null;
    final shaderXf =
        patMatrix *
        Affine2D(1, 0, 0, 1, px, py) *
        Affine2D(pw / tileW, 0, 0, ph / tileH, 0, 0);
    return VectorPaint()
      ..style = style
      ..isAntiAlias = antiAlias
      ..color = Color32.fromARGB(alpha, 255, 255, 255)
      ..shader = VectorImageShader(
        tileImg,
        tileX: TileMode2D.repeat,
        tileY: TileMode2D.repeat,
        filterQuality: superScale > 1.0
            ? FilterQuality2D.medium
            : FilterQuality2D.low,
        transform: shaderXf,
      );
  }

  void _drawNonScalingStroke(
    DartVectorPath geom,
    SvgShapeNode shape,
    VectorPaint paint, {
    double? dashOffset,
  }) {
    final inv = _ctm.inverse;
    if (inv == null) return;
    final devicePath = DartVectorPath();
    geom.appendTo(devicePath, transform: _ctm);
    // Only stroke width is device-relative. Carry the paint server into
    // device space with the path, leaving the cached paint unchanged.
    if (paint.shader case final VectorGradient g) {
      final xf = _ctm * (g.transform ?? Affine2D.identity);
      paint = paint.copy()
        ..shader = g.radius == null
            ? VectorGradient.linear(
                g.start,
                g.end!,
                g.colors,
                g.stops,
                tileMode: g.tileMode,
                transform: xf,
              )
            : VectorGradient.radial(
                g.start,
                g.radius!,
                g.colors,
                g.stops,
                tileMode: g.tileMode,
                transform: xf,
                focal: g.focal,
                focalRadius: g.focalRadius,
              );
    } else if (paint.shader case final VectorImageShader imgShader) {
      final xf = _ctm * (imgShader.transform ?? Affine2D.identity);
      paint = paint.copy()
        ..shader = VectorImageShader(
          imgShader.image,
          tileX: imgShader.tileX,
          tileY: imgShader.tileY,
          filterQuality: imgShader.filterQuality,
          transform: xf,
        );
    }

    canvas.save();
    try {
      canvas.transform(inv);
      if (shape.strokeDashArray case final dash?) {
        _drawDashedStroke(
          devicePath,
          dash,
          dashOffset ?? shape.strokeDashOffset,
          paint,
          deviceSpace: true,
        );
      } else if (canvas.paths is DartVectorPathFactory) {
        canvas.drawBezierPath(devicePath, paint);
      } else {
        final native = canvas.paths.create();
        devicePath.appendTo(native);
        canvas.drawBezierPath(native, paint);
      }
    } finally {
      canvas.restore();
    }
  }

  void _drawDashedStroke(
    DartVectorPath geom,
    Float64List dashArray,
    double dashOffset,
    VectorPaint paint, {
    bool deviceSpace = false,
  }) {
    var cycle = 0.0;
    for (var i = 0; i < dashArray.length; i++) {
      cycle += dashArray[i];
    }
    if (cycle <= 0.0) return;

    final tolerance = deviceSpace ? 0.1 : FastSvgScene._pathTolerance(_ctm);
    final flat = geom.flattenCached(tolerance: tolerance);
    final tangents = paint.strokeCap == StrokeCap2D.square
        ? <int, (double, double)>{}
        : null;
    final dashed = PolyPath();
    dashPolyPath(
      flat,
      dashArray,
      cycle,
      dashOffset,
      dashed,
      _dashBuf,
      emitZeroLengthDots: true,
      dotTangents: tangents,
      maxIntervals: scene.limits.maxSegments,
      onLimitExceeded: scene._dashLimitExceeded,
    );
    if (dashed.contourCount == 0) return;

    // A move alone has no native stroke. Expand dot-bearing paths as
    // one fill so overlapping caps share the same opacity and gradient.
    if (paint.strokeCap != StrokeCap2D.butt) {
      for (var k = 0; k < dashed.contourCount; k++) {
        if (dashed.contourEnd[k] - dashed.contourStart[k] != 1) continue;
        final outline = PolyPath();
        expandStroke(
          dashed,
          paint.strokeWidth * .5,
          paint.strokeCap.index + 1,
          paint.strokeJoin.index + 1,
          paint.strokeMiterLimit,
          tolerance,
          outline,
          StrokeScratch(),
          dotTangents: tangents,
        );
        canvas.drawPolyPath(outline, paint.copy()..style = VectorStyle.fill);
        return;
      }
    }
    canvas.drawPolyPath(dashed, paint);
  }

  void _drawMarkers(DartVectorPath geom, SvgShapeNode shape) {
    final vertices = _extractMarkerVertices(geom);
    if (vertices.isEmpty) return;

    void place(int markerIdx, _MarkerVertex v, bool isStart) {
      final marker = scene.markers[markerIdx];
      if (marker.markerWidth <= 0 || marker.markerHeight <= 0) return;

      final angleRad = switch (marker.orientMode) {
        SvgMarkerOrientMode.angle =>
          marker.orientAngleDegrees * (math.pi / 180),
        SvgMarkerOrientMode.auto => v.angleRad,
        SvgMarkerOrientMode.autoStartReverse =>
          isStart ? v.angleRad + math.pi : v.angleRad,
      };
      final scale = marker.units == SvgMarkerUnits.strokeWidth
          ? shape.strokeWidth
          : 1.0;
      if (scale <= 0) return;

      final c = math.cos(angleRad), s = math.sin(angleRad);
      final savedCtm = _ctm;
      canvas.save();
      try {
        _pushTransform(Affine2D(1, 0, 0, 1, v.x, v.y));
        _pushTransform(Affine2D(c, s, -s, c, 0, 0));
        final vpRect = Rect2D.fromLTWH(
          0,
          0,
          marker.markerWidth * scale,
          marker.markerHeight * scale,
        );
        if (marker.viewBox case final vb?) {
          final xf = marker.preserveAspectRatio.computeTransform(vb, vpRect);
          final refMapped = xf.transformPoint(
            Offset2D(marker.refX, marker.refY),
          );
          _pushTransform(Affine2D(1, 0, 0, 1, -refMapped.dx, -refMapped.dy));
          if (!marker.overflowVisible) canvas.clipRect(vpRect);
          _pushTransform(xf);
        } else {
          _pushTransform(Affine2D(scale, 0, 0, scale, 0, 0));
          _pushTransform(Affine2D(1, 0, 0, 1, -marker.refX, -marker.refY));
          if (!marker.overflowVisible) {
            canvas.clipRect(
              Rect2D.fromLTWH(0, 0, marker.markerWidth, marker.markerHeight),
            );
          }
        }
        final oldFill = _contextFill, oldStroke = _contextStroke;
        final ov = _resolveNodeOverride(shape, context);
        final fill = ov?.fill == null
            ? _resolvePaintSource(shape.fill)
            : SvgSolidPaint(ov!.fill!);
        _contextStroke = ov?.stroke == null
            ? _resolvePaintSource(shape.stroke)
            : SvgSolidPaint(ov!.stroke!);
        _contextFill = fill;
        try {
          for (final child in marker.children) {
            drawNode(child);
          }
        } finally {
          _contextFill = oldFill;
          _contextStroke = oldStroke;
        }
      } finally {
        canvas.restore();
        _ctm = savedCtm;
      }
    }

    if (shape.markerStartIndex case final mStart?) {
      place(mStart, vertices.first, true);
    }
    if (shape.markerMidIndex case final mMid? when vertices.length > 2) {
      for (var i = 1; i < vertices.length - 1; i++) {
        place(mMid, vertices[i], false);
      }
    }
    if (shape.markerEndIndex case final mEnd?) {
      place(mEnd, vertices.last, false);
    }
  }

  bool _applyClip(int clipIdx, Rect2D Function()? getBBox) {
    final clip = scene.clips[clipIdx];
    if (clip.parentClipIndex case final parent?) {
      if (!_applyClip(parent, getBBox)) return false;
    }
    if (clip.children.isEmpty) return false;

    Affine2D? unitsXf;
    if (clip.units == SvgUnits.objectBoundingBox) {
      final b = getBBox?.call();
      if (b == null || b.width <= 0 || b.height <= 0) return false;
      unitsXf = Affine2D(b.width, 0, 0, b.height, b.left, b.top);
    }

    VectorPath buildChildPath(SvgClipChild child) {
      final src = scene.geometries[child.geometryIndex];
      final xf = switch ((unitsXf, child.transform)) {
        (null, null) => null,
        (final u?, null) => u,
        (null, final t?) => t,
        (final u?, final t?) => u * t,
      };
      if (xf == null) {
        return scene._resolvePath(canvas, child.geometryIndex, child.fillRule);
      }
      final out = canvas.paths.create()..fillType = child.fillRule;
      src.appendTo(out, transform: xf);
      return out;
    }

    if (clip.children.length == 1) {
      canvas.clipPath(buildChildPath(clip.children[0]));
      return true;
    }

    var combined = buildChildPath(clip.children[0]);
    for (var i = 1; i < clip.children.length; i++) {
      combined = canvas.paths.combine(
        PathOp2D.union,
        combined,
        buildChildPath(clip.children[i]),
      );
    }
    canvas.clipPath(combined);
    return true;
  }

  Color32 _resolveStopColor(SvgGradientStop s) {
    if (s.tokenName case final tok?) {
      final resolved = context.tokens[tok];
      if (resolved != null) return resolved;
    }
    return s.isCurrentColor ? currentColor : s.color;
  }

  VectorPaint? _buildGradientPaint(
    SvgGradientDef def,
    double opacity,
    VectorStyle style,
    bool antiAlias,
    Rect2D Function() getBBox,
  ) {
    if (def.stops.isEmpty) return null;
    if (def.stops.length == 1) {
      final s = def.stops[0];
      final base = _resolveStopColor(s);
      final a = (((base.argb >>> 24) * s.opacity * opacity).round()).clamp(
        0,
        255,
      );
      if (a == 0) return null;
      return VectorPaint()
        ..style = style
        ..isAntiAlias = antiAlias
        ..color = Color32((a << 24) | (base.argb & 0x00FFFFFF));
    }

    Affine2D? xf = def.transform;
    if (def.units == SvgUnits.objectBoundingBox) {
      final b = getBBox();
      if (b.width <= 0 || b.height <= 0) return null;
      final bboxXf = Affine2D(b.width, 0, 0, b.height, b.left, b.top);
      xf = xf == null ? bboxXf : bboxXf * xf;
    }

    final colors = <Color32>[];
    final stops = <double>[];
    var prevOffset = 0.0;
    for (final s in def.stops) {
      final off = math.max(prevOffset, s.offset.clamp(0.0, 1.0));
      prevOffset = off;
      final base = _resolveStopColor(s);
      final a = (((base.argb >>> 24) * s.opacity).round()).clamp(0, 255);
      colors.add(Color32((a << 24) | (base.argb & 0x00FFFFFF)));
      stops.add(off);
    }

    final paintAlpha = (opacity * 255.0).round().clamp(0, 255);
    if (!def.isRadial && !def.isDegenerate) {
      return VectorPaint()
        ..style = style
        ..isAntiAlias = antiAlias
        ..color = Color32.fromARGB(paintAlpha, 0, 0, 0)
        ..shader = VectorGradient.linear(
          Offset2D(def.x1, def.y1),
          Offset2D(def.x2, def.y2),
          colors,
          stops,
          tileMode: def.tileMode,
          transform: xf,
        );
    }

    if (def.isDegenerate) {
      final last = colors.last;
      final a = (((last.argb >>> 24) * opacity).round()).clamp(0, 255);
      return VectorPaint()
        ..style = style
        ..isAntiAlias = antiAlias
        ..color = Color32((a << 24) | (last.argb & 0x00FFFFFF));
    }

    Offset2D? focal;
    if (def.fx != null || def.fy != null) {
      final fx = def.fx ?? def.cx;
      final fy = def.fy ?? def.cy;
      if (fx != def.cx || fy != def.cy) {
        focal = Offset2D(fx, fy);
      }
    }

    return VectorPaint()
      ..style = style
      ..isAntiAlias = antiAlias
      ..color = Color32.fromARGB(paintAlpha, 0, 0, 0)
      ..shader = VectorGradient.radial(
        Offset2D(def.cx, def.cy),
        def.r,
        colors,
        stops,
        tileMode: def.tileMode,
        focal: focal,
        focalRadius: def.fr,
        transform: xf,
      );
  }
}

final class _MarkerVertex {
  const _MarkerVertex(this.x, this.y, this.angleRad);
  final double x, y, angleRad;
}

List<_MarkerVertex> _extractMarkerVertices(DartVectorPath path) {
  final verbs = path.verbsView;
  final coords = path.coordsView;
  if (verbs.isEmpty) return const [];

  final pts = <(double, double)>[];
  final inDirs = <(double, double)?>[];
  final outDirs = <(double, double)?>[];

  var ci = 0;
  var cx = 0.0, cy = 0.0;
  var sx = 0.0, sy = 0.0;

  void addSeg(
    double dx0,
    double dy0,
    double dx1,
    double dy1,
    double ex,
    double ey,
  ) {
    final len0 = math.sqrt(dx0 * dx0 + dy0 * dy0);
    final len1 = math.sqrt(dx1 * dx1 + dy1 * dy1);
    if (outDirs.isNotEmpty && len0 > 1e-9) {
      outDirs[outDirs.length - 1] = (dx0 / len0, dy0 / len0);
    }
    pts.add((ex, ey));
    inDirs.add(len1 > 1e-9 ? (dx1 / len1, dy1 / len1) : null);
    outDirs.add(null);
    cx = ex;
    cy = ey;
  }

  for (var vi = 0; vi < verbs.length; vi++) {
    switch (verbs[vi]) {
      case PathVerb.moveTo:
        cx = sx = coords[ci];
        cy = sy = coords[ci + 1];
        ci += 2;
        pts.add((cx, cy));
        inDirs.add(null);
        outDirs.add(null);
      case PathVerb.lineTo:
        final x = coords[ci], y = coords[ci + 1];
        ci += 2;
        addSeg(x - cx, y - cy, x - cx, y - cy, x, y);
      case PathVerb.quadTo:
        final x1 = coords[ci], y1 = coords[ci + 1];
        final x2 = coords[ci + 2], y2 = coords[ci + 3];
        ci += 4;
        addSeg(x1 - cx, y1 - cy, x2 - x1, y2 - y1, x2, y2);
      case PathVerb.cubicTo:
        final x1 = coords[ci], y1 = coords[ci + 1];
        final x2 = coords[ci + 2], y2 = coords[ci + 3];
        final x3 = coords[ci + 4], y3 = coords[ci + 5];
        ci += 6;
        final d0x = (x1 - cx).abs() + (y1 - cy).abs() > 1e-9
            ? x1 - cx
            : x2 - cx;
        final d0y = (x1 - cx).abs() + (y1 - cy).abs() > 1e-9
            ? y1 - cy
            : y2 - cy;
        final d1x = (x3 - x2).abs() + (y3 - y2).abs() > 1e-9
            ? x3 - x2
            : x3 - x1;
        final d1y = (x3 - x2).abs() + (y3 - y2).abs() > 1e-9
            ? y3 - y2
            : y3 - y1;
        addSeg(d0x, d0y, d1x, d1y, x3, y3);
      case PathVerb.close:
        if ((sx - cx).abs() + (sy - cy).abs() > 1e-9) {
          addSeg(sx - cx, sy - cy, sx - cx, sy - cy, sx, sy);
        }
    }
  }

  final result = <_MarkerVertex>[];
  for (var i = 0; i < pts.length; i++) {
    final ind = inDirs[i];
    final outd = outDirs[i];
    double angle = 0.0;
    if (ind != null && outd != null) {
      final bx = ind.$1 + outd.$1;
      final by = ind.$2 + outd.$2;
      angle = (bx.abs() + by.abs() > 1e-9)
          ? math.atan2(by, bx)
          : math.atan2(outd.$2, outd.$1);
    } else if (outd != null) {
      angle = math.atan2(outd.$2, outd.$1);
    } else if (ind != null) {
      angle = math.atan2(ind.$2, ind.$1);
    }
    result.add(_MarkerVertex(pts[i].$1, pts[i].$2, angle));
  }
  return result;
}

final class _FlatPlanSlot {
  _FlatDrawPlan? cpuPlan;
  _FlatDrawPlan? gpuPlan;
}

const int _opDrawPathRun = 0;
const int _opSave = 1;
const int _opRestore = 2;
const int _opTransform = 3;
const int _opClipRect = 4;
const int _opClipPath = 5;
const int _opSaveLayerBounds = 6;
const int _opSaveLayerNull = 7;
const int _opFallback = 8;
const int _opDrawRect = 9;
const int _opDrawRRect = 10;
const int _opDrawCircle = 11;

/// Flat compiled linear display-list program for a [FastSvgScene] specialized
/// to a single [VectorPathFactory] backend.
///
/// Eliminates AoS tree traversal, per-shape flag checks, per-shape `Expando`
/// weak-table lookups, duplicate `VectorPaint`/`ui.Paint` instances, and
/// redundant `Path.combine` / dashed-path rebuilds.
final class _FlatDrawPlan {
  _FlatDrawPlan({
    required this.factoryType,
    required this.ops,
    required this.runCounts,
    required this.drawPaths,
    required this.drawPaints,
    required this.clipPaths,
    required this.layerPaints,
    required this.transforms,
    required this.rects,
    required this.primPaints,
    required this.primFloats,
    required this.fallbackNodes,
    required this.fallbackCtms,
    required this.curColorPaints,
    required this.curColorOpacity,
    required this.isPureDrawPaths,
  });

  final Type factoryType;
  final Uint8List ops;
  final Int32List runCounts;
  final List<VectorPath> drawPaths;
  final List<VectorPaint> drawPaints;
  final List<VectorPath> clipPaths;
  final List<VectorPaint> layerPaints;
  final List<Affine2D> transforms;
  final List<Rect2D> rects;
  final List<VectorPaint> primPaints;
  final Float64List primFloats;
  final List<SvgNode> fallbackNodes;
  final List<Affine2D> fallbackCtms;
  final List<VectorPaint> curColorPaints;
  final Float64List curColorOpacity;
  final bool isPureDrawPaths;

  int _lastCurrentColor = -1;

  void execute(
    FastSvgScene scene,
    VectorCanvas canvas,
    Color32 currentColor,
    Affine2D rootXf,
    FastSvgDrawContext context,
  ) {
    final ccCount = curColorPaints.length;
    if (ccCount > 0) {
      final argb = currentColor.argb;
      if (argb != _lastCurrentColor) {
        _lastCurrentColor = argb;
        final baseA = argb >>> 24;
        final rgb = argb & 0x00FFFFFF;
        for (var i = 0; i < ccCount; i++) {
          final a = (baseA * curColorOpacity[i]).round().clamp(0, 255);
          curColorPaints[i].color = Color32((a << 24) | rgb);
        }
      }
    }

    if (isPureDrawPaths) {
      final n = drawPaths.length;
      if (n > 0) {
        canvas.drawBezierPathRun(drawPaths, drawPaints, 0, n);
      }
      return;
    }

    var di = 0;
    var rci = 0;
    var cpi = 0;
    var lpi = 0;
    var ti = 0;
    var ri = 0;
    var ppi = 0;
    var pfi = 0;
    var fi = 0;
    final n = ops.length;
    // A runtime fallback can reject a stroke after the plan opened
    // ancestor layers. Leave the caller's canvas balanced on that path.
    var saves = 0;
    try {
      for (var i = 0; i < n; i++) {
        switch (ops[i]) {
          case _opDrawPathRun:
            final cnt = runCounts[rci++];
            canvas.drawBezierPathRun(drawPaths, drawPaints, di, cnt);
            di += cnt;
          case _opDrawRect:
            canvas.drawRect(rects[ri++], primPaints[ppi++]);
          case _opDrawRRect:
            final rx = primFloats[pfi++];
            final ry = primFloats[pfi++];
            canvas.drawRoundedRect(
              rects[ri++],
              rx,
              primPaints[ppi++],
              radiusY: ry,
            );
          case _opDrawCircle:
            final cx = primFloats[pfi++];
            final cy = primFloats[pfi++];
            final r = primFloats[pfi++];
            canvas.drawCircle(Offset2D(cx, cy), r, primPaints[ppi++]);
          case _opSave:
            canvas.save();
            saves++;
          case _opRestore:
            saves--;
            canvas.restore();
          case _opTransform:
            canvas.transform(transforms[ti++]);
          case _opClipRect:
            canvas.clipRect(rects[ri++]);
          case _opClipPath:
            canvas.clipPath(clipPaths[cpi++]);
          case _opSaveLayerBounds:
            canvas.saveLayer(rects[ri++], layerPaints[lpi++]);
            saves++;
          case _opSaveLayerNull:
            canvas.saveLayer(null, layerPaints[lpi++]);
            saves++;
          case _opFallback:
            final node = fallbackNodes[fi];
            final localXf = fallbackCtms[fi++];
            final ctm = identical(localXf, Affine2D.identity)
                ? rootXf
                : rootXf * localXf;
            _DrawScratch(
              scene,
              canvas,
              currentColor,
              ctm,
              context,
            ).drawNode(node);
        }
      }
    } finally {
      while (saves > 0) {
        saves--;
        canvas.restore();
      }
    }
  }

  static _FlatDrawPlan build(FastSvgScene scene, VectorPathFactory factory) {
    final ops = <int>[];
    final runCounts = <int>[];
    final drawPaths = <VectorPath>[];
    final drawPaints = <VectorPaint>[];
    final clipPaths = <VectorPath>[];
    final layerPaints = <VectorPaint>[];
    final transforms = <Affine2D>[];
    final rects = <Rect2D>[];
    final primPaints = <VectorPaint>[];
    final primFloats = <double>[];
    final fallbackNodes = <SvgNode>[];
    final fallbackCtms = <Affine2D>[];
    final curColorPaints = <VectorPaint>[];
    final curColorOp = <double>[];

    // Intern identical solid and currentColor paints so repeated shapes share
    // one VectorPaint (and one Flutter ui.Paint) and theme switches mutate only
    // the distinct currentColor paint buckets.
    final solidFillPool = <(int, bool), VectorPaint>{};
    final solidStrokePool = <Object, VectorPaint>{};
    final curColorFillPool = <int, VectorPaint>{};
    final curColorStrokePool = <Object, VectorPaint>{};
    final curColorStrokeOpacity = Map<VectorPaint, double>.identity();

    void emitDraw(VectorPath path, VectorPaint paint) {
      drawPaths.add(path);
      drawPaints.add(paint);
      if (ops.isNotEmpty && ops.last == _opDrawPathRun) {
        runCounts[runCounts.length - 1]++;
      } else {
        ops.add(_opDrawPathRun);
        runCounts.add(1);
      }
    }

    bool tryEmitPrimitive(SvgPrimitive prim, Affine2D xf, VectorPaint paint) {
      if (xf.b != 0.0 || xf.c != 0.0 || xf.a <= 0.0 || xf.d <= 0.0) {
        return false;
      }
      switch (prim) {
        case SvgRectPrimitive(:final rect):
          final l = rect.left * xf.a + xf.tx;
          final t = rect.top * xf.d + xf.ty;
          final r = rect.right * xf.a + xf.tx;
          final b = rect.bottom * xf.d + xf.ty;
          ops.add(_opDrawRect);
          rects.add(Rect2D.fromLTRB(l, t, r, b));
          primPaints.add(paint);
          return true;
        case SvgRRectPrimitive(:final rect, :final rx, :final ry):
          final l = rect.left * xf.a + xf.tx;
          final t = rect.top * xf.d + xf.ty;
          final r = rect.right * xf.a + xf.tx;
          final b = rect.bottom * xf.d + xf.ty;
          ops.add(_opDrawRRect);
          rects.add(Rect2D.fromLTRB(l, t, r, b));
          primFloats.add(rx * xf.a);
          primFloats.add(ry * xf.d);
          primPaints.add(paint);
          return true;
        case SvgCirclePrimitive(:final cx, :final cy, :final r):
          if ((xf.a - xf.d).abs() > 1e-4 * math.max(1.0, xf.a)) return false;
          ops.add(_opDrawCircle);
          primFloats.add(cx * xf.a + xf.tx);
          primFloats.add(cy * xf.d + xf.ty);
          primFloats.add(r * xf.a);
          primPaints.add(paint);
          return true;
      }
    }

    VectorPaint internSolidFill(int argb, bool aa) {
      final key = (argb, aa);
      return solidFillPool[key] ??= (VectorPaint()
        ..style = VectorStyle.fill
        ..isAntiAlias = aa
        ..color = Color32(argb));
    }

    VectorPaint internCurrentColorFill(double op, bool aa) {
      final opBits = (op * 10000.0).round();
      final key = (opBits << 1) | (aa ? 1 : 0);
      final existing = curColorFillPool[key];
      if (existing != null) return existing;
      final p = VectorPaint()
        ..style = VectorStyle.fill
        ..isAntiAlias = aa;
      curColorFillPool[key] = p;
      curColorPaints.add(p);
      curColorOp.add(op);
      return p;
    }

    VectorPaint internSolidStroke(
      int argb,
      bool aa,
      double width,
      StrokeCap2D cap,
      StrokeJoin2D join,
      double miter,
    ) {
      final key = (argb, aa, width, cap.index, join.index, miter);
      return solidStrokePool[key] ??= (VectorPaint()
        ..style = VectorStyle.stroke
        ..isAntiAlias = aa
        ..color = Color32(argb)
        ..strokeWidth = width
        ..strokeCap = cap
        ..strokeJoin = join
        ..strokeMiterLimit = miter);
    }

    VectorPaint internCurrentColorStroke(
      double op,
      bool aa,
      double width,
      StrokeCap2D cap,
      StrokeJoin2D join,
      double miter,
    ) {
      final key = (
        (op * 10000.0).round(),
        aa,
        width,
        cap.index,
        join.index,
        miter,
      );
      final existing = curColorStrokePool[key];
      if (existing != null) return existing;
      final p = VectorPaint()
        ..style = VectorStyle.stroke
        ..isAntiAlias = aa
        ..strokeWidth = width
        ..strokeCap = cap
        ..strokeJoin = join
        ..strokeMiterLimit = miter;
      curColorStrokePool[key] = p;
      curColorStrokeOpacity[p] = op;
      curColorPaints.add(p);
      curColorOp.add(op);
      return p;
    }

    final isDart = factory is DartVectorPathFactory;
    final geomCount = scene.geometries.length;
    final resolvedNonZero = List<VectorPath?>.filled(geomCount, null);
    final resolvedEvenOdd = List<VectorPath?>.filled(geomCount, null);
    Float64Scratch? dashScratch;

    VectorPath resolveGeom(int geomIndex, FillRule2D rule) {
      final cache = rule == FillRule2D.evenOdd
          ? resolvedEvenOdd
          : resolvedNonZero;
      final hit = cache[geomIndex];
      if (hit != null) return hit;
      final src = scene.geometries[geomIndex];
      if (isDart) {
        if (src.fillType == rule) return cache[geomIndex] = src;
        final copy = DartVectorPath()
          ..fillType = rule
          ..addPath(src, Offset2D.zero);
        return cache[geomIndex] = copy;
      }
      final native = factory.create()..fillType = rule;
      src.appendTo(native);
      return cache[geomIndex] = native;
    }

    bool emitClip(int clipIdx, Rect2D Function() getBBox) {
      final clip = scene.clips[clipIdx];
      if (clip.parentClipIndex case final parent?) {
        if (!emitClip(parent, getBBox)) return false;
      }
      if (clip.children.isEmpty) return false;

      Affine2D? unitsXf;
      if (clip.units == SvgUnits.objectBoundingBox) {
        final b = getBBox();
        if (b.width <= 0 || b.height <= 0) return false;
        unitsXf = Affine2D(b.width, 0, 0, b.height, b.left, b.top);
      }

      VectorPath buildChild(SvgClipChild child) {
        final src = scene.geometries[child.geometryIndex];
        final xf = switch ((unitsXf, child.transform)) {
          (null, null) => null,
          (final u?, null) => u,
          (null, final t?) => t,
          (final u?, final t?) => u * t,
        };
        if (xf == null) return resolveGeom(child.geometryIndex, child.fillRule);
        final out = factory.create()..fillType = child.fillRule;
        src.appendTo(out, transform: xf);
        return out;
      }

      var combined = buildChild(clip.children[0]);
      for (var i = 1; i < clip.children.length; i++) {
        combined = factory.combine(
          PathOp2D.union,
          combined,
          buildChild(clip.children[i]),
        );
      }
      ops.add(_opClipPath);
      clipPaths.add(combined);
      return true;
    }

    VectorPaint? buildStaticGradient(
      SvgGradientDef def,
      double opacity,
      VectorStyle style,
      bool antiAlias,
      Rect2D Function() getBBox,
    ) {
      if (def.stops.isEmpty) return null;
      if (def.stops.length == 1) {
        final s = def.stops[0];
        final a = (((s.color.argb >>> 24) * s.opacity * opacity).round()).clamp(
          0,
          255,
        );
        if (a == 0) return null;
        return VectorPaint()
          ..style = style
          ..isAntiAlias = antiAlias
          ..color = Color32((a << 24) | (s.color.argb & 0x00FFFFFF));
      }
      Affine2D? xf = def.transform;
      if (def.units == SvgUnits.objectBoundingBox) {
        final b = getBBox();
        if (b.width <= 0 || b.height <= 0) return null;
        final bboxXf = Affine2D(b.width, 0, 0, b.height, b.left, b.top);
        xf = xf == null ? bboxXf : bboxXf * xf;
      }
      final colors = <Color32>[];
      final stops = <double>[];
      var prevOff = 0.0;
      for (final s in def.stops) {
        final off = math.max(prevOff, s.offset.clamp(0.0, 1.0));
        prevOff = off;
        final a = (((s.color.argb >>> 24) * s.opacity).round()).clamp(0, 255);
        colors.add(Color32((a << 24) | (s.color.argb & 0x00FFFFFF)));
        stops.add(off);
      }
      final paintAlpha = (opacity * 255.0).round().clamp(0, 255);
      if (!def.isRadial && !def.isDegenerate) {
        return VectorPaint()
          ..style = style
          ..isAntiAlias = antiAlias
          ..color = Color32.fromARGB(paintAlpha, 0, 0, 0)
          ..shader = VectorGradient.linear(
            Offset2D(def.x1, def.y1),
            Offset2D(def.x2, def.y2),
            colors,
            stops,
            tileMode: def.tileMode,
            transform: xf,
          );
      }
      if (def.isDegenerate) {
        final last = colors.last;
        final a = (((last.argb >>> 24) * opacity).round()).clamp(0, 255);
        return VectorPaint()
          ..style = style
          ..isAntiAlias = antiAlias
          ..color = Color32((a << 24) | (last.argb & 0x00FFFFFF));
      }
      Offset2D? focal;
      if (def.fx != null || def.fy != null) {
        final fx = def.fx ?? def.cx;
        final fy = def.fy ?? def.cy;
        if (fx != def.cx || fy != def.cy) focal = Offset2D(fx, fy);
      }
      return VectorPaint()
        ..style = style
        ..isAntiAlias = antiAlias
        ..color = Color32.fromARGB(paintAlpha, 0, 0, 0)
        ..shader = VectorGradient.radial(
          Offset2D(def.cx, def.cy),
          def.r,
          colors,
          stops,
          tileMode: def.tileMode,
          focal: focal,
          focalRadius: def.fr,
          transform: xf,
        );
    }

    bool hasDynamicGradient(SvgPaintSource src) {
      if (src is! SvgGradientPaint) return false;
      final def = scene.gradients[src.gradientIndex];
      for (final s in def.stops) {
        if (s.isCurrentColor || s.tokenName != null) return true;
      }
      return false;
    }

    final _GpuPathCoalescer? coalescer = factory is DartVectorPathFactory
        ? null
        : _GpuPathCoalescer(
            factory: factory,
            bounds:
                scene.viewBox ??
                Rect2D.fromLTWH(0, 0, scene.width, scene.height),
            onEmit: emitDraw,
            onEmitPrimitive: tryEmitPrimitive,
          );

    void withEmittedScope(Affine2D scopeXf, void Function() body) {
      coalescer?.flush();
      if (!identical(scopeXf, Affine2D.identity)) {
        ops.add(_opSave);
        ops.add(_opTransform);
        transforms.add(scopeXf);
        body();
        coalescer?.flush();
        ops.add(_opRestore);
      } else {
        body();
        coalescer?.flush();
      }
    }

    void emitNode(SvgNode node, Affine2D ctm, Affine2D scopeXf) {
      if (node.opacity <= 0.0) return;

      // Delegate masks and filters to the full runtime executor.
      if (node.maskIndex != null || node.filterIndex != null) {
        withEmittedScope(scopeXf, () {
          ops.add(_opFallback);
          fallbackNodes.add(node);
          fallbackCtms.add(ctm);
        });
        return;
      }

      switch (node) {
        case SvgGroupNode():
          if (node.children.isEmpty) return;
          final isolate =
              node.opacity < 1.0 ||
              node.blendMode != BlendMode2D.srcOver ||
              node.isolate;
          final hasClip = node.clipIndex != null;
          final hasXf = node.transform != null;
          final hasVpClip = node.viewportClip != null;
          final childCtm = hasXf ? (ctm * node.transform!) : ctm;

          // On GPU plans, propagate plain group transforms into the coalescer
          // so translated/rotated <use> instances bake into merged paths with
          // zero save/transform/restore overhead.
          if (coalescer != null && !isolate && !hasClip && !hasVpClip) {
            final nextScopeXf = hasXf
                ? (identical(scopeXf, Affine2D.identity)
                      ? node.transform!
                      : scopeXf * node.transform!)
                : scopeXf;
            final isRotated =
                hasXf && (node.transform!.b != 0.0 || node.transform!.c != 0.0);
            if (isRotated && node.children.length >= 4) {
              var allSimpleShapes = true;
              for (final ch in node.children) {
                if (ch is! SvgShapeNode ||
                    ch.clipIndex != null ||
                    ch.maskIndex != null ||
                    ch.filterIndex != null ||
                    ch.blendMode != BlendMode2D.srcOver ||
                    ch.isolate ||
                    ch.markerStartIndex != null ||
                    ch.markerMidIndex != null ||
                    ch.markerEndIndex != null ||
                    ch.nonScalingStroke ||
                    ch.strokeDashArray != null ||
                    ch.fill is SvgGradientPaint ||
                    ch.stroke is SvgGradientPaint ||
                    ch.fill is SvgPatternPaint ||
                    ch.stroke is SvgPatternPaint ||
                    ch.fill is SvgTokenPaint ||
                    ch.stroke is SvgTokenPaint) {
                  allSimpleShapes = false;
                  break;
                }
              }
              if (allSimpleShapes) {
                final uniformScale = _GpuPathCoalescer.uniformScaleOf(
                  nextScopeXf,
                );
                final localBounds = scene._computeNodeBounds(node);
                final localCoalescer = _GpuPathCoalescer(
                  factory: factory,
                  bounds: localBounds.isEmpty
                      ? (scene.viewBox ??
                            Rect2D.fromLTWH(0, 0, scene.width, scene.height))
                      : localBounds,
                  onEmit: (path, paint) {},
                  onEmitRich: (mergedPath, paint, fillRule, unionBounds) {
                    if (paint.style == VectorStyle.stroke) {
                      if (uniformScale != null &&
                          coalescer.tryAdd(
                            mergedPath,
                            nextScopeXf,
                            paint,
                            fillRule,
                            unionBounds,
                            0.0,
                            strokeAlreadyScaled: true,
                          )) {
                        return;
                      }
                      final VectorPaint unscaledPaint;
                      if (uniformScale != null &&
                          uniformScale > 0.0 &&
                          uniformScale != 1.0) {
                        final curOp = curColorStrokeOpacity[paint];
                        unscaledPaint = curOp != null
                            ? internCurrentColorStroke(
                                curOp,
                                paint.isAntiAlias,
                                paint.strokeWidth / uniformScale,
                                paint.strokeCap,
                                paint.strokeJoin,
                                paint.strokeMiterLimit,
                              )
                            : internSolidStroke(
                                paint.color.argb,
                                paint.isAntiAlias,
                                paint.strokeWidth / uniformScale,
                                paint.strokeCap,
                                paint.strokeJoin,
                                paint.strokeMiterLimit,
                              );
                      } else {
                        unscaledPaint = paint;
                      }
                      withEmittedScope(
                        nextScopeXf,
                        () => emitDraw(mergedPath, unscaledPaint),
                      );
                      return;
                    }
                    if (!coalescer.tryAdd(
                      mergedPath,
                      nextScopeXf,
                      paint,
                      fillRule,
                      unionBounds,
                      0.0,
                    )) {
                      withEmittedScope(
                        nextScopeXf,
                        () => emitDraw(mergedPath, paint),
                      );
                    }
                  },
                );
                for (final ch in node.children) {
                  final sh = ch as SvgShapeNode;
                  if (!sh.visible || sh.opacity <= 0.0) continue;
                  final geom = scene.geometries[sh.geometryIndex];
                  final shHasFill =
                      sh.fill is! SvgNoPaint &&
                      sh.fillOpacity > 0.0 &&
                      geom.canEncloseArea;
                  final shHasStroke =
                      sh.stroke is! SvgNoPaint &&
                      sh.strokeOpacity > 0.0 &&
                      sh.strokeWidth > 0.0;
                  if (!shHasFill && !shHasStroke) continue;
                  if (sh.opacity < 1.0 && shHasFill && shHasStroke) {
                    localCoalescer.flush();
                    emitNode(sh, childCtm, nextScopeXf);
                    continue;
                  }
                  final shXf = sh.transform ?? Affine2D.identity;
                  final lb = geom.getBounds();
                  final miterFactor = sh.strokeJoin == StrokeJoin2D.miter
                      ? math.min(math.max(1.0, sh.strokeMiterLimit), 1.5)
                      : 1.0;
                  final strokePad = sh.strokeWidth * miterFactor * 0.5;
                  for (final step in sh.paintOrder) {
                    if (step == SvgPaintStep.fill && shHasFill) {
                      final op = (sh.fillOpacity * sh.opacity).clamp(0.0, 1.0);
                      if (op <= 0.0) continue;
                      VectorPaint? p;
                      switch (sh.fill) {
                        case SvgSolidPaint(:final color):
                          final a = (((color.argb >>> 24) * op).round()).clamp(
                            0,
                            255,
                          );
                          if (a > 0) {
                            p = internSolidFill(
                              (a << 24) | (color.argb & 0x00FFFFFF),
                              sh.antiAlias,
                            );
                          }
                        case SvgCurrentColorPaint(:final localColor):
                          if (localColor != null) {
                            final a = (((localColor.argb >>> 24) * op).round())
                                .clamp(0, 255);
                            if (a > 0) {
                              p = internSolidFill(
                                (a << 24) | (localColor.argb & 0x00FFFFFF),
                                sh.antiAlias,
                              );
                            }
                          } else {
                            p = internCurrentColorFill(op, sh.antiAlias);
                          }
                        default:
                          break;
                      }
                      if (p != null) {
                        final path = resolveGeom(sh.geometryIndex, sh.fillRule);
                        if (!localCoalescer.tryAdd(
                          path,
                          shXf,
                          p,
                          sh.fillRule,
                          lb,
                          0.0,
                        )) {
                          localCoalescer.flush();
                          withEmittedScope(
                            identical(shXf, Affine2D.identity)
                                ? nextScopeXf
                                : nextScopeXf * shXf,
                            () => emitDraw(path, p!),
                          );
                        }
                      }
                    } else if (step == SvgPaintStep.stroke && shHasStroke) {
                      final op = (sh.strokeOpacity * sh.opacity).clamp(
                        0.0,
                        1.0,
                      );
                      if (op <= 0.0) continue;
                      final shScale = _GpuPathCoalescer.uniformScaleOf(shXf);
                      final totalScale =
                          (uniformScale != null && shScale != null)
                          ? uniformScale * shScale
                          : null;
                      final effW = totalScale != null
                          ? sh.strokeWidth * totalScale
                          : sh.strokeWidth;
                      VectorPaint? p;
                      switch (sh.stroke) {
                        case SvgSolidPaint(:final color):
                          final a = (((color.argb >>> 24) * op).round()).clamp(
                            0,
                            255,
                          );
                          if (a > 0) {
                            p = internSolidStroke(
                              (a << 24) | (color.argb & 0x00FFFFFF),
                              sh.antiAlias,
                              effW,
                              sh.strokeCap,
                              sh.strokeJoin,
                              sh.strokeMiterLimit,
                            );
                          }
                        case SvgCurrentColorPaint(:final localColor):
                          if (localColor != null) {
                            final a = (((localColor.argb >>> 24) * op).round())
                                .clamp(0, 255);
                            if (a > 0) {
                              p = internSolidStroke(
                                (a << 24) | (localColor.argb & 0x00FFFFFF),
                                sh.antiAlias,
                                effW,
                                sh.strokeCap,
                                sh.strokeJoin,
                                sh.strokeMiterLimit,
                              );
                            }
                          } else {
                            p = internCurrentColorStroke(
                              op,
                              sh.antiAlias,
                              effW,
                              sh.strokeCap,
                              sh.strokeJoin,
                              sh.strokeMiterLimit,
                            );
                          }
                        default:
                          break;
                      }
                      if (p != null) {
                        final path = resolveGeom(sh.geometryIndex, sh.fillRule);
                        if (totalScale == null ||
                            !localCoalescer.tryAdd(
                              path,
                              shXf,
                              p,
                              sh.fillRule,
                              lb,
                              strokePad,
                              strokeAlreadyScaled: true,
                            )) {
                          localCoalescer.flush();
                          final fallbackPaint =
                              (totalScale != null && totalScale != 1.0)
                              ? switch (sh.stroke) {
                                  SvgSolidPaint(:final color) =>
                                    internSolidStroke(
                                      ((((color.argb >>> 24) * op).round())
                                                  .clamp(0, 255) <<
                                              24) |
                                          (color.argb & 0x00FFFFFF),
                                      sh.antiAlias,
                                      sh.strokeWidth,
                                      sh.strokeCap,
                                      sh.strokeJoin,
                                      sh.strokeMiterLimit,
                                    ),
                                  SvgCurrentColorPaint(:final localColor)
                                      when localColor != null =>
                                    internSolidStroke(
                                      ((((localColor.argb >>> 24) * op).round())
                                                  .clamp(0, 255) <<
                                              24) |
                                          (localColor.argb & 0x00FFFFFF),
                                      sh.antiAlias,
                                      sh.strokeWidth,
                                      sh.strokeCap,
                                      sh.strokeJoin,
                                      sh.strokeMiterLimit,
                                    ),
                                  SvgCurrentColorPaint() =>
                                    internCurrentColorStroke(
                                      op,
                                      sh.antiAlias,
                                      sh.strokeWidth,
                                      sh.strokeCap,
                                      sh.strokeJoin,
                                      sh.strokeMiterLimit,
                                    ),
                                  _ => p,
                                }
                              : p;
                          withEmittedScope(
                            identical(shXf, Affine2D.identity)
                                ? nextScopeXf
                                : nextScopeXf * shXf,
                            () => emitDraw(path, fallbackPaint),
                          );
                        }
                      }
                    }
                  }
                }
                localCoalescer.flush();
                return;
              }
            }
            for (final child in node.children) {
              emitNode(child, childCtm, nextScopeXf);
            }
            return;
          }

          withEmittedScope(scopeXf, () {
            final needSave = hasClip || hasXf || hasVpClip;
            if (needSave) ops.add(_opSave);
            if (hasVpClip) {
              ops.add(_opClipRect);
              rects.add(node.viewportClip!);
            }
            if (hasXf) {
              ops.add(_opTransform);
              transforms.add(node.transform!);
            }
            if (hasClip) {
              if (!emitClip(
                node.clipIndex!,
                () => scene._computeNodeBounds(node),
              )) {
                if (needSave) ops.add(_opRestore);
                return;
              }
            }
            if (isolate) {
              final alpha = (node.opacity * 255.0).round().clamp(0, 255);
              final lp = VectorPaint()
                ..color = Color32.fromARGB(alpha, 0, 0, 0)
                ..blendMode = node.blendMode;
              final bounds = scene._computePaintBounds(node);
              if (bounds != null) {
                ops.add(_opSaveLayerBounds);
                rects.add(bounds);
              } else {
                ops.add(_opSaveLayerNull);
              }
              layerPaints.add(lp);
            }
            for (final child in node.children) {
              emitNode(child, childCtm, Affine2D.identity);
            }
            coalescer?.flush();
            if (isolate) ops.add(_opRestore);
            if (needSave) ops.add(_opRestore);
          });

        case SvgShapeNode():
          if (!node.visible) return;
          final geom = scene.geometries[node.geometryIndex];
          final hasFill =
              node.fill is! SvgNoPaint &&
              node.fillOpacity > 0.0 &&
              geom.canEncloseArea;
          final hasStroke =
              node.stroke is! SvgNoPaint &&
              node.strokeOpacity > 0.0 &&
              node.strokeWidth > 0.0;
          final hasMarkers =
              node.markerStartIndex != null ||
              node.markerMidIndex != null ||
              node.markerEndIndex != null;
          if (!hasFill && !hasStroke && !hasMarkers) return;

          // Fallback for rare runtime features on this individual shape.
          if (hasMarkers ||
              (hasStroke && node.nonScalingStroke) ||
              node.fill is SvgTokenPaint ||
              node.stroke is SvgTokenPaint ||
              node.fill is SvgPatternPaint ||
              node.stroke is SvgPatternPaint ||
              hasDynamicGradient(node.fill) ||
              hasDynamicGradient(node.stroke)) {
            withEmittedScope(scopeXf, () {
              ops.add(_opFallback);
              fallbackNodes.add(node);
              fallbackCtms.add(ctm);
            });
            return;
          }

          // Curved dashes need a device-dependent tolerance, which the
          // reusable plan cannot know before the viewport is supplied.
          // Dot-bearing dashes also need runtime cap expansion.
          VectorPath? preDashedPath;
          if (hasStroke && node.strokeDashArray != null) {
            final dash = node.strokeDashArray!;
            var cycle = 0.0;
            for (var i = 0; i < dash.length; i++) {
              cycle += dash[i];
            }
            if (cycle > 0.0) {
              if (geom.verbsView.any(
                (verb) => verb == PathVerb.quadTo || verb == PathVerb.cubicTo,
              )) {
                withEmittedScope(scopeXf, () {
                  ops.add(_opFallback);
                  fallbackNodes.add(node);
                  fallbackCtms.add(ctm);
                });
                return;
              }
              final flat = geom.flatten(tolerance: 0.1);
              final dashed = PolyPath();
              dashPolyPath(
                flat,
                dash,
                cycle,
                node.strokeDashOffset,
                dashed,
                dashScratch ??= Float64Scratch(),
                emitZeroLengthDots: true,
                maxIntervals: scene.limits.maxSegments,
                onLimitExceeded: scene._dashLimitExceeded,
              );
              var hasDots = false;
              for (var k = 0; k < dashed.contourCount; k++) {
                if (dashed.contourEnd[k] - dashed.contourStart[k] == 1) {
                  hasDots = true;
                  break;
                }
              }
              if (hasDots) {
                withEmittedScope(scopeXf, () {
                  ops.add(_opFallback);
                  fallbackNodes.add(node);
                  fallbackCtms.add(ctm);
                });
                return;
              }
              if (dashed.contourCount > 0) {
                final vp = factory.create();
                for (var k = 0; k < dashed.contourCount; k++) {
                  final s = dashed.contourStart[k];
                  final e = dashed.contourEnd[k];
                  if (e - s < 2) continue;
                  vp.moveTo(dashed.vx[s], dashed.vy[s]);
                  for (var i = s + 1; i < e; i++) {
                    vp.lineTo(dashed.vx[i], dashed.vy[i]);
                  }
                  if (dashed.contourClosed[k] != 0) vp.close();
                }
                preDashedPath = vp;
              }
            }
          }

          final isolate =
              node.blendMode != BlendMode2D.srcOver ||
              node.isolate ||
              (node.opacity < 1.0 && hasFill && hasStroke);
          final foldedOpacity = isolate ? 1.0 : node.opacity;
          final hasClip = node.clipIndex != null;
          final hasXf = node.transform != null;

          VectorPaint? buildFillPaint() {
            if (!hasFill) return null;
            final op = (node.fillOpacity * foldedOpacity).clamp(0.0, 1.0);
            if (op <= 0.0) return null;
            switch (node.fill) {
              case SvgSolidPaint(:final color):
                final a = (((color.argb >>> 24) * op).round()).clamp(0, 255);
                if (a == 0) return null;
                return internSolidFill(
                  (a << 24) | (color.argb & 0x00FFFFFF),
                  node.antiAlias,
                );
              case SvgCurrentColorPaint(:final localColor):
                if (localColor != null) {
                  final a = (((localColor.argb >>> 24) * op).round()).clamp(
                    0,
                    255,
                  );
                  if (a == 0) return null;
                  return internSolidFill(
                    (a << 24) | (localColor.argb & 0x00FFFFFF),
                    node.antiAlias,
                  );
                }
                return internCurrentColorFill(op, node.antiAlias);
              case SvgGradientPaint(:final gradientIndex):
                return buildStaticGradient(
                  scene.gradients[gradientIndex],
                  op,
                  VectorStyle.fill,
                  node.antiAlias,
                  geom.getBounds,
                );
              case SvgNoPaint() ||
                  SvgTokenPaint() ||
                  SvgContextPaint() ||
                  SvgPatternPaint():
                return null;
            }
          }

          VectorPaint? buildStrokePaint({double widthScale = 1.0}) {
            if (!hasStroke) return null;
            if (node.strokeDashArray != null && preDashedPath == null) {
              return null;
            }
            final op = (node.strokeOpacity * foldedOpacity).clamp(0.0, 1.0);
            if (op <= 0.0) return null;
            final effectiveWidth = node.strokeWidth * widthScale;
            switch (node.stroke) {
              case SvgSolidPaint(:final color):
                final a = (((color.argb >>> 24) * op).round()).clamp(0, 255);
                if (a == 0) return null;
                return internSolidStroke(
                  (a << 24) | (color.argb & 0x00FFFFFF),
                  node.antiAlias,
                  effectiveWidth,
                  node.strokeCap,
                  node.strokeJoin,
                  node.strokeMiterLimit,
                );
              case SvgCurrentColorPaint(:final localColor):
                if (localColor != null) {
                  final a = (((localColor.argb >>> 24) * op).round()).clamp(
                    0,
                    255,
                  );
                  if (a == 0) return null;
                  return internSolidStroke(
                    (a << 24) | (localColor.argb & 0x00FFFFFF),
                    node.antiAlias,
                    effectiveWidth,
                    node.strokeCap,
                    node.strokeJoin,
                    node.strokeMiterLimit,
                  );
                }
                return internCurrentColorStroke(
                  op,
                  node.antiAlias,
                  effectiveWidth,
                  node.strokeCap,
                  node.strokeJoin,
                  node.strokeMiterLimit,
                );
              case SvgGradientPaint(:final gradientIndex):
                final paint = buildStaticGradient(
                  scene.gradients[gradientIndex],
                  op,
                  VectorStyle.stroke,
                  node.antiAlias,
                  geom.getBounds,
                );
                if (paint != null) {
                  paint
                    ..strokeWidth = effectiveWidth
                    ..strokeCap = node.strokeCap
                    ..strokeJoin = node.strokeJoin
                    ..strokeMiterLimit = node.strokeMiterLimit;
                }
                return paint;
              case SvgNoPaint() ||
                  SvgTokenPaint() ||
                  SvgContextPaint() ||
                  SvgPatternPaint():
                return null;
            }
          }

          // GPU coalescing fast path: merge disjoint same-paint paths and bake
          // transforms without save/transform/restore boundaries.
          if (coalescer != null && !isolate && !hasClip) {
            final effXf = hasXf
                ? (identical(scopeXf, Affine2D.identity)
                      ? node.transform!
                      : scopeXf * node.transform!)
                : scopeXf;
            final localBounds = geom.getBounds();
            final miterFactor = node.strokeJoin == StrokeJoin2D.miter
                ? math.min(math.max(1.0, node.strokeMiterLimit), 1.5)
                : 1.0;
            final strokePad = node.strokeWidth * miterFactor * 0.5;
            for (final step in node.paintOrder) {
              if (step == SvgPaintStep.fill) {
                final paint = buildFillPaint();
                if (paint == null) continue;
                final path = resolveGeom(node.geometryIndex, node.fillRule);
                if (!coalescer.tryAdd(
                  path,
                  effXf,
                  paint,
                  node.fillRule,
                  localBounds,
                  0.0,
                  primitive: node.primitive,
                )) {
                  withEmittedScope(effXf, () {
                    if (node.primitive == null ||
                        !tryEmitPrimitive(
                          node.primitive!,
                          Affine2D.identity,
                          paint,
                        )) {
                      emitDraw(path, paint);
                    }
                  });
                }
              } else if (step == SvgPaintStep.stroke) {
                final uniformScale = _GpuPathCoalescer.uniformScaleOf(effXf);
                final path =
                    preDashedPath ??
                    resolveGeom(node.geometryIndex, node.fillRule);
                final strokePrim = preDashedPath == null
                    ? node.primitive
                    : null;
                if (uniformScale != null) {
                  final paint = buildStrokePaint(widthScale: uniformScale);
                  if (paint == null) continue;
                  if (coalescer.tryAdd(
                    path,
                    effXf,
                    paint,
                    node.fillRule,
                    localBounds,
                    strokePad,
                    strokeAlreadyScaled: true,
                    primitive: strokePrim,
                  )) {
                    continue;
                  }
                }
                final paint = buildStrokePaint();
                if (paint == null) continue;
                withEmittedScope(effXf, () {
                  if (strokePrim == null ||
                      !tryEmitPrimitive(strokePrim, Affine2D.identity, paint)) {
                    emitDraw(path, paint);
                  }
                });
              }
            }
            return;
          }

          withEmittedScope(scopeXf, () {
            final needSave = hasClip || hasXf;
            if (needSave) ops.add(_opSave);
            if (hasXf) {
              ops.add(_opTransform);
              transforms.add(node.transform!);
            }
            if (hasClip) {
              if (!emitClip(node.clipIndex!, geom.getBounds)) {
                if (needSave) ops.add(_opRestore);
                return;
              }
            }
            if (isolate) {
              final alpha = (node.opacity * 255.0).round().clamp(0, 255);
              final lp = VectorPaint()
                ..color = Color32.fromARGB(alpha, 0, 0, 0)
                ..blendMode = node.blendMode;
              final bounds = scene._computePaintBounds(node);
              if (bounds != null) {
                ops.add(_opSaveLayerBounds);
                rects.add(bounds);
              } else {
                ops.add(_opSaveLayerNull);
              }
              layerPaints.add(lp);
            }

            for (final step in node.paintOrder) {
              if (step == SvgPaintStep.fill) {
                final paint = buildFillPaint();
                if (paint != null) {
                  emitDraw(
                    resolveGeom(node.geometryIndex, node.fillRule),
                    paint,
                  );
                }
              } else if (step == SvgPaintStep.stroke) {
                final paint = buildStrokePaint();
                if (paint != null) {
                  emitDraw(
                    preDashedPath ??
                        resolveGeom(node.geometryIndex, node.fillRule),
                    paint,
                  );
                }
              }
            }

            if (isolate) ops.add(_opRestore);
            if (needSave) ops.add(_opRestore);
          });

        case SvgImageNode():
          withEmittedScope(scopeXf, () {
            ops.add(_opFallback);
            fallbackNodes.add(node);
            fallbackCtms.add(ctm);
          });
      }
    }

    for (final child in scene.children) {
      emitNode(child, Affine2D.identity, Affine2D.identity);
    }
    coalescer?.flush();

    final pureDrawPaths =
        ops.isEmpty || (ops.length == 1 && ops[0] == _opDrawPathRun);

    return _FlatDrawPlan(
      factoryType: factory.runtimeType,
      ops: Uint8List.fromList(ops),
      runCounts: Int32List.fromList(runCounts),
      drawPaths: List<VectorPath>.of(drawPaths, growable: false),
      drawPaints: List<VectorPaint>.of(drawPaints, growable: false),
      clipPaths: List<VectorPath>.of(clipPaths, growable: false),
      layerPaints: List<VectorPaint>.of(layerPaints, growable: false),
      transforms: List<Affine2D>.of(transforms, growable: false),
      rects: List<Rect2D>.of(rects, growable: false),
      primPaints: List<VectorPaint>.of(primPaints, growable: false),
      primFloats: Float64List.fromList(primFloats),
      fallbackNodes: List<SvgNode>.of(fallbackNodes, growable: false),
      fallbackCtms: List<Affine2D>.of(fallbackCtms, growable: false),
      curColorPaints: List<VectorPaint>.of(curColorPaints, growable: false),
      curColorOpacity: Float64List.fromList(curColorOp),
      isPureDrawPaths: pureDrawPaths,
    );
  }
}

/// Painter's-order-safe disjoint path coalescer for GPU vector plans.
///
/// Merges disjoint shapes that share an identical solid/`currentColor`
/// [VectorPaint] and [FillRule2D] into a single [VectorPath] (baking rigid/affine
/// transforms via `addPath`), slashing Impeller/Vulkan per-frame Entity count
/// and draw calls by 10×–100× with exact pixel equivalence.
final class _GpuPathCoalescer {
  _GpuPathCoalescer({
    required this.factory,
    required Rect2D bounds,
    required this.onEmit,
    this.onEmitRich,
    this.onEmitPrimitive,
  }) : _originX = bounds.left,
       _originY = bounds.top,
       _invCellW = bounds.width > 0 ? 8.0 / bounds.width : 0.0,
       _invCellH = bounds.height > 0 ? 8.0 / bounds.height : 0.0;

  static const int _maxOpenBuckets = 24;
  static const int _maxItemsPerBucket = 256;

  final VectorPathFactory factory;
  final double _originX;
  final double _originY;
  final double _invCellW;
  final double _invCellH;
  final void Function(VectorPath path, VectorPaint paint) onEmit;
  final void Function(
    VectorPath path,
    VectorPaint paint,
    FillRule2D fillRule,
    Rect2D unionBounds,
  )?
  onEmitRich;
  final bool Function(SvgPrimitive prim, Affine2D xf, VectorPaint paint)?
  onEmitPrimitive;

  final List<_CoalesceBucket> _buckets = <_CoalesceBucket>[];

  /// Returns the uniform scale factor if [xf] is a similarity transform
  /// (translation + rotation/reflection + uniform scale), or `null` if skewed
  /// or non-uniformly scaled.
  static double? uniformScaleOf(Affine2D xf) {
    if (xf.b == 0.0 && xf.c == 0.0) {
      final sx = xf.a.abs();
      final sy = xf.d.abs();
      if (sx <= 0.0) return null;
      return (sx - sy).abs() <= 1e-4 * math.max(1.0, sx) ? sx : null;
    }
    final lenX2 = xf.a * xf.a + xf.b * xf.b;
    final lenY2 = xf.c * xf.c + xf.d * xf.d;
    final dot = xf.a * xf.c + xf.b * xf.d;
    if (lenX2 <= 0.0) return null;
    if ((lenX2 - lenY2).abs() > 1e-4 * math.max(1.0, lenX2)) return null;
    if (dot.abs() > 1e-4 * math.max(1.0, lenX2)) return null;
    return math.sqrt(lenX2);
  }

  static bool _isRigidTransform(Affine2D xf) {
    final s = uniformScaleOf(xf);
    return s != null && (s - 1.0).abs() < 1e-4;
  }

  (int, int) _cellMasks(double l, double t, double r, double b) {
    if (_invCellW <= 0 || _invCellH <= 0) return (0xFFFFFFFF, 0xFFFFFFFF);
    final x0 = ((l - _originX) * _invCellW).floor().clamp(0, 7);
    final x1 = ((r - _originX) * _invCellW).floor().clamp(0, 7);
    final y0 = ((t - _originY) * _invCellH).floor().clamp(0, 7);
    final y1 = ((b - _originY) * _invCellH).floor().clamp(0, 7);
    final rowBits = ((1 << (x1 - x0 + 1)) - 1) << x0;
    var lo = 0;
    var hi = 0;
    for (var y = y0; y <= y1; y++) {
      if (y < 4) {
        lo |= rowBits << (y * 8);
      } else {
        hi |= rowBits << ((y - 4) * 8);
      }
    }
    return (lo, hi);
  }

  bool tryAdd(
    VectorPath path,
    Affine2D xf,
    VectorPaint paint,
    FillRule2D fillRule,
    Rect2D localBounds,
    double inflate, {
    bool strokeAlreadyScaled = false,
    SvgPrimitive? primitive,
  }) {
    if (paint.shader != null || paint.blendMode != BlendMode2D.srcOver) {
      return false;
    }
    if (paint.style == VectorStyle.stroke &&
        !strokeAlreadyScaled &&
        !_isRigidTransform(xf)) {
      return false;
    }
    if (localBounds.isEmpty) return false;
    final base = inflate > 0.0 ? localBounds.inflate(inflate) : localBounds;
    final wb = identical(xf, Affine2D.identity)
        ? base
        : _transformRectBounds(base, xf);
    // Add a tight 0.25 px AA margin per side (0.5 px separation) so adjacent
    // shapes stay safely disjoint without blocking dense map footprints.
    final l = wb.left - 0.25;
    final t = wb.top - 0.25;
    final r = wb.right + 0.25;
    final b = wb.bottom + 0.25;
    if (!l.isFinite || !t.isFinite || !r.isFinite || !b.isFinite) return false;

    final (mLo, mHi) = _cellMasks(l, t, r, b);

    for (var j = _buckets.length - 1; j >= 0; j--) {
      final bucket = _buckets[j];
      if (identical(bucket.paint, paint) &&
          bucket.fillRule == fillRule &&
          bucket.paths.length < _maxItemsPerBucket) {
        if (!bucket.overlaps(l, t, r, b, mLo, mHi)) {
          bucket.add(path, xf, l, t, r, b, mLo, mHi, primitive: primitive);
          return true;
        }
        break;
      }
      if (bucket.overlaps(l, t, r, b, mLo, mHi)) {
        break;
      }
    }

    if (_buckets.length >= _maxOpenBuckets) {
      _emitBucket(_buckets.removeAt(0));
    }
    _buckets.add(
      _CoalesceBucket(paint, fillRule)
        ..add(path, xf, l, t, r, b, mLo, mHi, primitive: primitive),
    );
    return true;
  }

  void flush() {
    if (_buckets.isEmpty) return;
    for (var i = 0; i < _buckets.length; i++) {
      _emitBucket(_buckets[i]);
    }
    _buckets.clear();
  }

  void _emitBucket(_CoalesceBucket bucket) {
    final n = bucket.paths.length;
    if (n == 1 &&
        onEmitPrimitive != null &&
        onEmitRich == null &&
        bucket.singlePrimitive != null) {
      if (onEmitPrimitive!(
        bucket.singlePrimitive!,
        bucket.xfs[0],
        bucket.paint,
      )) {
        return;
      }
    }
    final VectorPath outPath;
    if (n == 1 &&
        (identical(bucket.xfs[0], Affine2D.identity) ||
            (bucket.xfs[0].a == 1.0 &&
                bucket.xfs[0].b == 0.0 &&
                bucket.xfs[0].c == 0.0 &&
                bucket.xfs[0].d == 1.0 &&
                bucket.xfs[0].tx == 0.0 &&
                bucket.xfs[0].ty == 0.0))) {
      outPath = bucket.paths[0];
    } else {
      final merged = factory.create()..fillType = bucket.fillRule;
      for (var i = 0; i < n; i++) {
        final xf = bucket.xfs[i];
        if (identical(xf, Affine2D.identity)) {
          merged.addPath(bucket.paths[i], Offset2D.zero);
        } else if (xf.a == 1.0 && xf.b == 0.0 && xf.c == 0.0 && xf.d == 1.0) {
          merged.addPath(bucket.paths[i], Offset2D(xf.tx, xf.ty));
        } else {
          merged.addPath(bucket.paths[i], Offset2D.zero, transform: xf);
        }
      }
      outPath = merged;
    }
    if (onEmitRich case final rich?) {
      rich(
        outPath,
        bucket.paint,
        bucket.fillRule,
        Rect2D.fromLTRB(bucket._uL, bucket._uT, bucket._uR, bucket._uB),
      );
    } else {
      onEmit(outPath, bucket.paint);
    }
  }
}

Rect2D _transformRectBounds(Rect2D r, Affine2D m) {
  final x0 = m.a * r.left + m.c * r.top + m.tx;
  final y0 = m.b * r.left + m.d * r.top + m.ty;
  final x1 = m.a * r.right + m.c * r.top + m.tx;
  final y1 = m.b * r.right + m.d * r.top + m.ty;
  final x2 = m.a * r.left + m.c * r.bottom + m.tx;
  final y2 = m.b * r.left + m.d * r.bottom + m.ty;
  final x3 = m.a * r.right + m.c * r.bottom + m.tx;
  final y3 = m.b * r.right + m.d * r.bottom + m.ty;
  final minX = math.min(math.min(x0, x1), math.min(x2, x3));
  final maxX = math.max(math.max(x0, x1), math.max(x2, x3));
  final minY = math.min(math.min(y0, y1), math.min(y2, y3));
  final maxY = math.max(math.max(y0, y1), math.max(y2, y3));
  return Rect2D.fromLTRB(minX, minY, maxX, maxY);
}

final class _CoalesceBucket {
  _CoalesceBucket(this.paint, this.fillRule);

  final VectorPaint paint;
  final FillRule2D fillRule;
  final List<VectorPath> paths = <VectorPath>[];
  final List<Affine2D> xfs = <Affine2D>[];
  SvgPrimitive? singlePrimitive;
  final List<double> _itemL = <double>[];
  final List<double> _itemT = <double>[];
  final List<double> _itemR = <double>[];
  final List<double> _itemB = <double>[];
  double _uL = double.infinity;
  double _uT = double.infinity;
  double _uR = double.negativeInfinity;
  double _uB = double.negativeInfinity;
  int _maskLo = 0;
  int _maskHi = 0;

  void add(
    VectorPath path,
    Affine2D xf,
    double l,
    double t,
    double r,
    double b,
    int mLo,
    int mHi, {
    SvgPrimitive? primitive,
  }) {
    singlePrimitive = paths.isEmpty ? primitive : null;
    paths.add(path);
    xfs.add(xf);
    _itemL.add(l);
    _itemT.add(t);
    _itemR.add(r);
    _itemB.add(b);
    if (l < _uL) _uL = l;
    if (t < _uT) _uT = t;
    if (r > _uR) _uR = r;
    if (b > _uB) _uB = b;
    _maskLo |= mLo;
    _maskHi |= mHi;
  }

  bool overlaps(double l, double t, double r, double b, int mLo, int mHi) {
    if (r <= _uL || l >= _uR || b <= _uT || t >= _uB) return false;
    if ((_maskLo & mLo) == 0 && (_maskHi & mHi) == 0) return false;
    for (var i = 0; i < _itemL.length; i++) {
      if (r > _itemL[i] && l < _itemR[i] && b > _itemT[i] && t < _itemB[i]) {
        return true;
      }
    }
    return false;
  }
}
