import '../core/image.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import '../geometry/raster_geometry.dart';

/// Rendering features and acceleration available through a command target.
final class VectorBackendCapabilities {
  const VectorBackendCapabilities({
    this.supportsNativeBezier = false,
    this.supportsTemporalTiles = false,
    this.supportsBlendModes = false,
    this.supportsImages = false,
  });

  /// The target consumes curves directly instead of flattening them in Dart.
  final bool supportsNativeBezier;

  /// The target can reuse unchanged pixel tiles between frames.
  final bool supportsTemporalTiles;

  /// The target implements the [BlendMode2D] operations.
  final bool supportsBlendModes;

  /// The target supports [VectorCanvas.drawImageRect] and [VectorImageShader].
  final bool supportsImages;
}

abstract interface class VectorBackend<S extends VectorSurface> {
  VectorBackendCapabilities get capabilities;

  /// Opens a command target. Dispose the canvas when done with it. The caller
  /// retains ownership of [surface].
  VectorCanvas openCanvas(S surface);
}

/// Destination for drawing. The creator retains ownership of its storage.
abstract interface class VectorSurface {}

/// Optional backend shortcut for a single open stroke with two endpoints.
abstract interface class VectorLineCanvas {
  void drawStrokeLine(
    double x0,
    double y0,
    double x1,
    double y1,
    VectorPaint paint,
  );
}

/// Paths created by a backend can be reused across its canvases.
abstract interface class VectorPath {
  FillRule2D get fillType;
  set fillType(FillRule2D value);

  void addRect(Rect2D rect);
  void addPath(VectorPath path, Offset2D offset, {Affine2D? transform});
  void arcTo(Rect2D rect, double start, double sweep, bool forceMoveTo);

  /// Appends an SVG endpoint-parameterized elliptical arc (`A`/`a`) from the
  /// current point to `(x, y)` per W3C SVG 2 Appendix B.
  void arcToSvg(
    double rx,
    double ry,
    double xAxisRotationDegrees,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  );

  void moveTo(double x, double y);
  void lineTo(double x, double y);
  void quadraticTo(double x1, double y1, double x2, double y2);
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  );
  void close();
  void reset();

  /// Tight bounding box of the path geometry, or [Rect2D.zero] if empty.
  Rect2D getBounds();

  /// Whether [point] lies inside this path according to [fillType].
  bool contains(Offset2D point);

  Iterable<VectorPathMetric> computeMetrics();
}

/// Position and unit tangent vector along a [VectorPathMetric].
final class VectorPathTangent {
  const VectorPathTangent(this.position, this.vector);

  final Offset2D position;
  final Offset2D vector;
}

abstract interface class VectorPathMetric {
  double get length;
  bool get isClosed;
  VectorPath extractPath(double start, double end);
  VectorPathTangent? getTangentForOffset(double distance);
}

/// Implementations must use a stable factory identity across compatible canvases.
abstract interface class VectorPathFactory {
  VectorPath create();
  VectorPath combine(PathOp2D op, VectorPath a, VectorPath b);
}

/// Stateful 2D command target. Save/restore scopes transform, clip and layers.
/// Mattes, masks, and shadows can be composed with layers and paint filters.
/// Pass paths from [paths] or a compatible factory. Drawing methods read
/// caller-owned paint and geometry synchronously.
abstract interface class VectorCanvas {
  VectorBackendCapabilities get capabilities;
  VectorPathFactory get paths;

  void save();
  void restore();
  void clipRect(Rect2D rect);
  void clipPath(VectorPath path);
  void saveLayer(Rect2D? bounds, VectorPaint paint);
  void translate(double dx, double dy);
  void transform(Affine2D transform);
  void drawRect(Rect2D rect, VectorPaint paint);
  void drawRoundedRect(
    Rect2D rect,
    double radius,
    VectorPaint paint, {
    double? radiusY,
  });
  void drawCircle(Offset2D center, double radius, VectorPaint paint);
  void drawBezierPath(VectorPath path, VectorPaint paint);

  /// Draws [count] consecutive paths and paints starting at [start] under the
  /// current transform and clip. Backends may override this for monomorphic
  /// batch dispatch and paint-state deduplication.
  void drawBezierPathRun(
    List<VectorPath> paths,
    List<VectorPaint> paints,
    int start,
    int count,
  );

  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  });

  /// Draws the path using [gradient] with the remaining properties of [paint].
  void drawGradient(
    VectorPath path,
    VectorGradient gradient,
    VectorPaint paint,
  );

  /// Draws the pixel sub-rectangle [src] from [image] into local coordinates
  /// [dst], honoring the canvas transform, clip, and [paint] (opacity,
  /// blendMode, colorFilter, filterQuality, isAntiAlias).
  void drawImageRect(
    VectorImage image,
    Rect2D src,
    Rect2D dst,
    VectorPaint paint,
  );

  /// Draws [image] at [offset] in local coordinates at its intrinsic size.
  void drawImage(VectorImage image, Offset2D offset, VectorPaint paint);

  /// Synchronously renders [draw] into a backend-native offscreen [VectorImage]
  /// of size `[width] × [height]` (e.g. a `<pattern>` tile), optionally cached
  /// by [cacheKey]. Returns `null` if unsupported by the backend.
  VectorImage? renderOffscreenImage(
    int width,
    int height,
    VectorDraw draw, {
    Object? cacheKey,
  });

  /// Draws [content] into an isolated layer and masks it with [matte].
  void compositeMatte(
    Rect2D bounds, {
    required VectorDraw content,
    required VectorDraw matte,
    MatteMode2D mode = MatteMode2D.alpha,
    VectorPaint? paint,
    bool isolateMatte = false,
  });

  /// Draws content with a sharp inner shadow at [offset], in local coordinates.
  /// [content] can be called twice and must draw the same geometry each time.
  void applyInnerShadow(
    Rect2D bounds,
    Offset2D offset,
    Color32 color,
    VectorDraw content, {
    VectorPaint? paint,
  });

  /// Draws [content] into an isolated Gaussian-blurred layer.
  /// Supply local content [bounds] before blurring, or null if unknown.
  /// The result may extend beyond those bounds. Use a clip to limit output.
  void applyBlur(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY,
    VectorDraw content,
  );

  /// Saves a layer whose contents are Gaussian-blurred on restore.
  /// As in [applyBlur], [bounds] enclose the input, including stroke extents.
  /// When [colorFilter] is provided, it is applied to the blurred layer output
  /// in the same pass (avoiding a second nested offscreen layer).
  void saveBlurLayer(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY, {
    VectorColorFilter? colorFilter,
  });

  /// Releases canvas-owned resources. Balance save and restore before calling
  /// this method to finish drawing pending layers. The surface remains owned
  /// by the caller.
  void dispose();
}

/// Draws into the canvas passed by the caller during the current operation.
typedef VectorDraw = void Function(VectorCanvas canvas);

enum MatteMode2D {
  alpha,
  invertedAlpha,

  /// BT.601 luminance (`0.299 R + 0.587 G + 0.114 B`), matching Lottie / AE.
  luma,
  invertedLuma,

  /// BT.709 / sRGB luminance (`0.2126 R + 0.7152 G + 0.0722 B`), matching
  /// SVG 1.1 & CSS Masking Level 1.
  svgLuminance,
  invertedSvgLuminance,
}

/// Implements complex operations in terms of the backend's layer primitives.
mixin VectorCanvasEffects implements VectorCanvas {
  @override
  void drawBezierPathRun(
    List<VectorPath> paths,
    List<VectorPaint> paints,
    int start,
    int count,
  ) {
    final end = start + count;
    for (var i = start; i < end; i++) {
      drawBezierPath(paths[i], paints[i]);
    }
  }

  @override
  void drawCircle(Offset2D center, double radius, VectorPaint paint) {
    if (radius <= 0) return;
    drawRoundedRect(
      Rect2D.fromLTRB(
        center.dx - radius,
        center.dy - radius,
        center.dx + radius,
        center.dy + radius,
      ),
      radius,
      paint,
    );
  }

  @override
  void drawGradient(
    VectorPath path,
    VectorGradient gradient,
    VectorPaint paint,
  ) {
    if (identical(paint.shader, gradient)) {
      drawBezierPath(path, paint);
    } else {
      drawBezierPath(path, paint.copy()..shader = gradient);
    }
  }

  @override
  void drawImage(VectorImage image, Offset2D offset, VectorPaint paint) {
    final w = image.width.toDouble();
    final h = image.height.toDouble();
    if (w <= 0 || h <= 0) return;
    drawImageRect(
      image,
      Rect2D.fromLTWH(0, 0, w, h),
      Rect2D.fromLTWH(offset.dx, offset.dy, w, h),
      paint,
    );
  }

  @override
  VectorImage? renderOffscreenImage(
    int width,
    int height,
    VectorDraw draw, {
    Object? cacheKey,
  }) => null;

  @override
  void compositeMatte(
    Rect2D bounds, {
    required VectorDraw content,
    required VectorDraw matte,
    MatteMode2D mode = MatteMode2D.alpha,
    VectorPaint? paint,
    bool isolateMatte = false,
  }) {
    final luma =
        mode == MatteMode2D.luma ||
        mode == MatteMode2D.invertedLuma ||
        mode == MatteMode2D.svgLuminance ||
        mode == MatteMode2D.invertedSvgLuminance;
    final svgLuma =
        mode == MatteMode2D.svgLuminance ||
        mode == MatteMode2D.invertedSvgLuminance;
    final inverted =
        mode == MatteMode2D.invertedAlpha ||
        mode == MatteMode2D.invertedLuma ||
        mode == MatteMode2D.invertedSvgLuminance;
    final mattePaint = VectorPaint()
      ..blendMode = inverted ? BlendMode2D.dstOut : BlendMode2D.dstIn
      ..colorFilter = !luma ? null : (svgLuma ? _svgLumaFilter : _lumaFilter);
    saveLayer(bounds, paint ?? _isolationPaint);
    try {
      content(this);
      saveLayer(bounds, mattePaint);
      try {
        if (luma) drawRect(bounds, _isolationPaint);
        if (luma && isolateMatte) saveLayer(bounds, _isolationPaint);
        try {
          matte(this);
        } finally {
          if (luma && isolateMatte) restore();
        }
      } finally {
        restore();
      }
    } finally {
      restore();
    }
  }

  @override
  void applyInnerShadow(
    Rect2D bounds,
    Offset2D offset,
    Color32 color,
    VectorDraw content, {
    VectorPaint? paint,
  }) {
    final argb = color.argb;
    final strength = argb >>> 24;
    int tint(int shift) =>
        255 - ((255 - ((argb >>> shift) & 255)) * strength + 127) ~/ 255;
    saveLayer(bounds, paint ?? _isolationPaint);
    try {
      content(this);
      saveLayer(bounds, _modulatePaint);
      try {
        drawRect(
          bounds,
          VectorPaint()
            ..color = Color32.fromARGB(255, tint(16), tint(8), tint(0)),
        );
        saveLayer(bounds, _silhouettePaint);
        try {
          translate(offset.dx, offset.dy);
          content(this);
        } finally {
          restore();
        }
      } finally {
        restore();
      }
    } finally {
      restore();
    }
  }

  @override
  void applyBlur(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY,
    VectorDraw content,
  ) {
    saveBlurLayer(bounds, sigmaX, sigmaY);
    try {
      content(this);
    } finally {
      restore();
    }
  }
}

final _isolationPaint = VectorPaint();
final _modulatePaint = VectorPaint()..blendMode = BlendMode2D.modulate;
final _silhouettePaint = VectorPaint()
  ..colorFilter = const VectorColorFilter.mode(
    Color32(0xffffffff),
    BlendMode2D.srcIn,
  );
const _lumaFilter = VectorColorFilter.matrix([
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  .299,
  .587,
  .114,
  0,
  0,
]);

const _svgLumaFilter = VectorColorFilter.matrix([
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  .2126,
  .7152,
  .0722,
  0,
  0,
]);
