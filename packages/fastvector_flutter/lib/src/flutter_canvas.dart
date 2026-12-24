import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fastvector/fastvector.dart';
import 'package:flutter/scheduler.dart';

import 'flutter_image.dart';
import 'flutter_image_cache.dart';

/// A caller-owned Flutter canvas, including canvases that record a picture.
final class FlutterCanvasSurface implements VectorSurface {
  const FlutterCanvasSurface(this.canvas);

  final ui.Canvas canvas;
}

final class FlutterVectorBackend
    implements VectorBackend<FlutterCanvasSurface> {
  const FlutterVectorBackend();

  @override
  VectorBackendCapabilities get capabilities => _flutterCapabilities;

  @override
  FlutterVectorCanvas openCanvas(FlutterCanvasSurface surface) =>
      FlutterVectorCanvas(surface.canvas);
}

const _flutterCapabilities = VectorBackendCapabilities(
  supportsNativeBezier: true,
  supportsBlendModes: true,
  supportsImages: true,
);

/// Draws vector commands directly into a Flutter canvas or picture recorder.
final class FlutterVectorCanvas
    with VectorCanvasEffects
    implements VectorCanvas, VectorLineCanvas {
  FlutterVectorCanvas(this.canvas, {this.imageCache, this.onImagePending});

  final ui.Canvas canvas;
  final FlutterVectorImageCache? imageCache;

  /// Optional callback invoked when a CPU [PixelVectorImage] needs an async
  /// GPU upload before it can be painted (so callers can schedule a repaint).
  final void Function(VectorImage image)? onImagePending;
  Float64List? _matrix;
  bool _hadPendingImage = false;

  /// Whether any draw call on this canvas missed the GPU image cache and
  /// triggered an asynchronous upload (useful to avoid caching incomplete
  /// recorded `ui.Picture`s or offscreen textures).
  bool get hadPendingImage => _hadPendingImage;

  void _markPendingImage() {
    _hadPendingImage = true;
  }

  @override
  VectorPathFactory get paths => const _FlutterPaths();

  @override
  VectorBackendCapabilities get capabilities => _flutterCapabilities;

  @override
  void save() => canvas.save();

  @override
  void restore() => canvas.restore();

  @override
  void clipRect(Rect2D rect) => canvas.clipRect(_rect(rect));

  @override
  void clipPath(VectorPath path) => canvas.clipPath(_path(path));

  @override
  void saveLayer(Rect2D? bounds, VectorPaint paint) => canvas.saveLayer(
    bounds == null ? null : _rect(bounds),
    _paint(paint, imageCache, onImagePending, _markPendingImage),
  );

  @override
  void translate(double dx, double dy) => canvas.translate(dx, dy);

  @override
  void transform(Affine2D transform) {
    if (transform.b == 0.0 && transform.c == 0.0) {
      if (transform.tx != 0.0 || transform.ty != 0.0) {
        canvas.translate(transform.tx, transform.ty);
      }
      if (transform.a != 1.0 || transform.d != 1.0) {
        canvas.scale(transform.a, transform.d);
      }
      return;
    }
    final matrix = _matrix ??= Float64List(16);
    transform.writeMatrix4(matrix);
    canvas.transform(matrix);
  }

  @override
  void drawRect(Rect2D rect, VectorPaint paint) => canvas.drawRect(
    _rect(rect),
    _paint(paint, imageCache, onImagePending, _markPendingImage),
  );

  @override
  void drawRoundedRect(
    Rect2D rect,
    double radius,
    VectorPaint paint, {
    double? radiusY,
  }) => canvas.drawRRect(
    ui.RRect.fromRectAndRadius(
      _rect(rect),
      radiusY == null
          ? ui.Radius.circular(radius)
          : ui.Radius.elliptical(radius, radiusY),
    ),
    _paint(paint, imageCache, onImagePending, _markPendingImage),
  );

  @override
  void drawCircle(Offset2D center, double radius, VectorPaint paint) =>
      canvas.drawCircle(
        _offset(center),
        radius,
        _paint(paint, imageCache, onImagePending, _markPendingImage),
      );

  @override
  void drawStrokeLine(
    double x0,
    double y0,
    double x1,
    double y1,
    VectorPaint paint,
  ) => canvas.drawLine(
    ui.Offset(x0, y0),
    ui.Offset(x1, y1),
    _paint(paint, imageCache, onImagePending, _markPendingImage),
  );

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) => canvas.drawPath(
    _path(path),
    _paint(paint, imageCache, onImagePending, _markPendingImage),
  );

  @override
  void drawImageRect(
    VectorImage image,
    Rect2D src,
    Rect2D dst,
    VectorPaint paint,
  ) {
    if (src.isEmpty || dst.isEmpty || image.width <= 0 || image.height <= 0) {
      return;
    }
    final uiImage = _resolveUiImage(
      image,
      imageCache,
      onImagePending,
      _markPendingImage,
    );
    if (uiImage == null) return;
    canvas.drawImageRect(
      uiImage,
      _rect(src),
      _rect(dst),
      _paint(paint, imageCache, onImagePending, _markPendingImage),
    );
  }

  @override
  VectorImage? renderOffscreenImage(
    int width,
    int height,
    VectorDraw draw, {
    Object? cacheKey,
  }) {
    if (width <= 0 || height <= 0) return null;
    final effectiveCache = imageCache ?? FlutterVectorImageCache.instance;
    if (cacheKey != null) {
      final hit = effectiveCache.lookupByKey(cacheKey);
      if (hit != null) return hit.vectorImage;
    }
    final recorder = ui.PictureRecorder();
    final offUiCanvas = ui.Canvas(recorder);
    final offCanvas = FlutterVectorCanvas(
      offUiCanvas,
      imageCache: effectiveCache,
      onImagePending: onImagePending,
    );
    final ui.Picture picture;
    try {
      draw(offCanvas);
    } catch (_) {
      offCanvas.dispose();
      recorder.endRecording().dispose();
      rethrow;
    }
    offCanvas.dispose();
    picture = recorder.endRecording();
    try {
      final uiImage = picture.toImageSync(width, height);
      final vecImg = FlutterVectorImage(uiImage);
      if (offCanvas.hadPendingImage) {
        _hadPendingImage = true;
      } else if (cacheKey != null) {
        return effectiveCache.putByKey(cacheKey, vecImg).vectorImage;
      }
      try {
        SchedulerBinding.instance.addPostFrameCallback((_) => vecImg.dispose());
      } catch (_) {
        // Outside a Flutter binding frame loop; caller/GC manages lifetime.
      }
      return vecImg;
    } catch (_) {
      return null;
    } finally {
      picture.dispose();
    }
  }

  @override
  void drawBezierPathRun(
    List<VectorPath> paths,
    List<VectorPaint> paints,
    int start,
    int count,
  ) {
    final c = canvas;
    final end = start + count;
    VectorPaint? lastVp;
    ui.Paint? lastUi;
    for (var i = start; i < end; i++) {
      final vp = paints[i];
      final ui.Paint up;
      if (identical(vp, lastVp)) {
        up = lastUi!;
      } else {
        lastVp = vp;
        up = lastUi = _paint(vp, imageCache, onImagePending, _markPendingImage);
      }
      c.drawPath((paths[i] as _FlutterPath).path, up);
    }
  }

  @override
  void saveBlurLayer(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY, {
    VectorColorFilter? colorFilter,
  }) {
    final paint = ui.Paint()
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: sigmaX,
        sigmaY: sigmaY,
        tileMode: ui.TileMode.decal,
      );
    if (colorFilter != null) {
      paint.colorFilter = switch (colorFilter) {
        VectorModeFilter(:final color, :final mode) => ui.ColorFilter.mode(
          ui.Color(color.argb),
          _blendModes[mode.index],
        ),
        VectorMatrixFilter(:final matrix) => ui.ColorFilter.matrix(matrix),
      };
    }
    canvas.saveLayer(bounds == null ? null : _rect(bounds), paint);
  }

  @override
  void dispose() => _matrix = null;

  @override
  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) {
    final target = ui.Path()..fillType = ui.PathFillType.values[fillRule.index];
    for (var contour = 0; contour < path.contourCount; contour++) {
      final start = path.contourStart[contour];
      final end = path.contourEnd[contour];
      if (start == end) continue;
      target.moveTo(path.vx[start], path.vy[start]);
      for (var i = start + 1; i < end; i++) {
        target.lineTo(path.vx[i], path.vy[i]);
      }
      if (path.contourClosed[contour] != 0) target.close();
    }
    canvas.drawPath(
      target,
      _paint(paint, imageCache, onImagePending, _markPendingImage),
    );
  }
}

ui.Rect _rect(Rect2D rect) =>
    ui.Rect.fromLTRB(rect.left, rect.top, rect.right, rect.bottom);

ui.Offset _offset(Offset2D point) => ui.Offset(point.dx, point.dy);

ui.Path _path(VectorPath path) => (path as _FlutterPath).path;

final class _FlutterPaths implements VectorPathFactory {
  const _FlutterPaths();

  @override
  VectorPath create() => _FlutterPath(ui.Path());

  @override
  VectorPath combine(PathOp2D op, VectorPath a, VectorPath b) {
    final operation = switch (op) {
      PathOp2D.union => ui.PathOperation.union,
      PathOp2D.difference => ui.PathOperation.difference,
      PathOp2D.reverseDifference => ui.PathOperation.reverseDifference,
      PathOp2D.intersect => ui.PathOperation.intersect,
      PathOp2D.xor => ui.PathOperation.xor,
    };
    return _FlutterPath(ui.Path.combine(operation, _path(a), _path(b)));
  }
}

final class _FlutterPath implements VectorPath {
  _FlutterPath(this.path);

  final ui.Path path;
  Float64List? _matrix;

  @override
  FillRule2D get fillType => FillRule2D.values[path.fillType.index];

  @override
  set fillType(FillRule2D value) {
    path.fillType = ui.PathFillType.values[value.index];
  }

  @override
  void addRect(Rect2D rect) => path.addRect(_rect(rect));

  @override
  void addPath(VectorPath other, Offset2D offset, {Affine2D? transform}) {
    Float64List? matrix;
    if (transform != null) {
      matrix = _matrix ??= Float64List(16);
      transform.writeMatrix4(matrix);
    }
    path.addPath(_path(other), _offset(offset), matrix4: matrix);
  }

  @override
  void arcTo(Rect2D rect, double start, double sweep, bool forceMoveTo) =>
      path.arcTo(_rect(rect), start, sweep, forceMoveTo);

  @override
  void arcToSvg(
    double rx,
    double ry,
    double xAxisRotationDegrees,
    bool largeArc,
    bool sweep,
    double x,
    double y,
  ) {
    path.arcToPoint(
      ui.Offset(x, y),
      radius: ui.Radius.elliptical(rx.abs(), ry.abs()),
      rotation: xAxisRotationDegrees,
      largeArc: largeArc,
      clockwise: sweep,
    );
  }

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void quadraticTo(double x1, double y1, double x2, double y2) =>
      path.quadraticBezierTo(x1, y1, x2, y2);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();

  @override
  void reset() => path.reset();

  @override
  Rect2D getBounds() {
    final b = path.getBounds();
    return Rect2D.fromLTRB(b.left, b.top, b.right, b.bottom);
  }

  @override
  bool contains(Offset2D point) => path.contains(_offset(point));

  @override
  Iterable<VectorPathMetric> computeMetrics() =>
      path.computeMetrics().map(_FlutterPathMetric.new);
}

final class _FlutterPathMetric implements VectorPathMetric {
  const _FlutterPathMetric(this.metric);

  final ui.PathMetric metric;

  @override
  double get length => metric.length;

  @override
  bool get isClosed => metric.isClosed;

  @override
  VectorPath extractPath(double start, double end) =>
      _FlutterPath(metric.extractPath(start, end));

  @override
  VectorPathTangent? getTangentForOffset(double distance) {
    final t = metric.getTangentForOffset(distance);
    if (t == null) return null;
    return VectorPathTangent(
      Offset2D(t.position.dx, t.position.dy),
      Offset2D(t.vector.dx, t.vector.dy),
    );
  }
}

const _blendModes = [
  ui.BlendMode.srcOver,
  ui.BlendMode.srcIn,
  ui.BlendMode.dstOut,
  ui.BlendMode.dstIn,
  ui.BlendMode.modulate,
  ui.BlendMode.xor,
  ui.BlendMode.multiply,
  ui.BlendMode.screen,
  ui.BlendMode.overlay,
  ui.BlendMode.darken,
  ui.BlendMode.lighten,
  ui.BlendMode.colorDodge,
  ui.BlendMode.colorBurn,
  ui.BlendMode.hardLight,
  ui.BlendMode.softLight,
  ui.BlendMode.difference,
  ui.BlendMode.exclusion,
  ui.BlendMode.hue,
  ui.BlendMode.saturation,
  ui.BlendMode.color,
  ui.BlendMode.luminosity,
  ui.BlendMode.plus,
  ui.BlendMode.clear,
  ui.BlendMode.src,
  ui.BlendMode.dst,
  ui.BlendMode.dstOver,
  ui.BlendMode.srcOut,
  ui.BlendMode.srcATop,
  ui.BlendMode.dstATop,
];

final class _FlutterPaint {
  final paint = ui.Paint();
  int revision = -1;
  int structuralRevision = -1;
  ui.Image? shaderImage;
}

final class _CachedImageShader {
  _CachedImageShader(this.image, this.shader);
  final ui.Image image;
  final ui.ImageShader shader;
}

ui.Image? _resolveUiImage(
  VectorImage image,
  FlutterVectorImageCache? cache,
  void Function(VectorImage image)? onImagePending,
  void Function()? onCacheMiss,
) {
  if (image is FlutterVectorImage) {
    if (image.isDisposed) {
      onCacheMiss?.call();
      return null;
    }
    (cache ?? FlutterVectorImageCache.instance).touchGpuImage(image);
    return image.image;
  }
  if (image is PixelVectorImage) {
    final effectiveCache = cache ?? FlutterVectorImageCache.instance;
    final hit = effectiveCache.lookupGpu(image);
    if (hit != null) return hit.image;
    onCacheMiss?.call();
    effectiveCache.obtainGpu(
      image,
      onReady: (_) => onImagePending?.call(image),
    );
    return null;
  }
  final pixels = image.premulBgraPixels;
  if (pixels != null) {
    final wrapped = PixelVectorImage.fromPremultipliedBgra(
      image.width,
      image.height,
      pixels,
      rowStride: image.rowStride,
      copy: false,
      isOpaque: image.isOpaque,
      imageId: image.imageId,
    );
    final effectiveCache = cache ?? FlutterVectorImageCache.instance;
    final hit = effectiveCache.lookupGpu(wrapped);
    if (hit != null) return hit.image;
    onCacheMiss?.call();
    effectiveCache.obtainGpu(
      wrapped,
      onReady: (_) => onImagePending?.call(image),
    );
  }
  return null;
}

@pragma('vm:prefer-inline')
ui.Paint _paint(
  VectorPaint source,
  FlutterVectorImageCache? imageCache,
  void Function(VectorImage image)? onImagePending, [
  void Function()? onCacheMiss,
]) {
  final raw = source.backendCache;
  final _FlutterPaint cached;
  final sourceShader = source.shader;
  final resolvedShaderImage = sourceShader is VectorImageShader
      ? _resolveUiImage(
          sourceShader.image,
          imageCache,
          onImagePending,
          onCacheMiss,
        )
      : null;

  if (raw is _FlutterPaint) {
    final shaderStable = identical(raw.shaderImage, resolvedShaderImage);
    if (shaderStable && raw.revision == source.revision) return raw.paint;
    if (shaderStable && raw.structuralRevision == source.structuralRevision) {
      raw.paint.color = ui.Color(source.color.argb);
      raw.revision = source.revision;
      return raw.paint;
    }
    cached = raw;
  } else {
    cached = _FlutterPaint();
    source.backendCache = cached;
  }
  final paint = cached.paint
    ..blendMode = _blendModes[source.blendMode.index]
    ..colorFilter = switch (source.colorFilter) {
      null => null,
      VectorModeFilter(:final color, :final mode) => ui.ColorFilter.mode(
        ui.Color(color.argb),
        _blendModes[mode.index],
      ),
      VectorMatrixFilter(:final matrix) => ui.ColorFilter.matrix(matrix),
    }
    ..isAntiAlias = source.isAntiAlias
    ..filterQuality = ui.FilterQuality.values[source.filterQuality.index]
    ..style = source.style == VectorStyle.fill
        ? ui.PaintingStyle.fill
        : ui.PaintingStyle.stroke
    ..strokeCap = ui.StrokeCap.values[source.strokeCap.index]
    ..strokeJoin = ui.StrokeJoin.values[source.strokeJoin.index]
    ..strokeWidth = source.strokeWidth
    ..strokeMiterLimit = source.strokeMiterLimit
    ..color = ui.Color(source.color.argb)
    ..shader = switch (sourceShader) {
      null => null,
      final VectorGradient gradient => switch (gradient.backendCache) {
        final ui.Shader s => s,
        _ => _cacheGradientShader(gradient),
      },
      final VectorImageShader imgShader =>
        resolvedShaderImage == null
            ? null
            : _cacheImageShader(imgShader, resolvedShaderImage),
    };
  cached
    ..revision = source.revision
    ..structuralRevision = source.structuralRevision
    ..shaderImage = resolvedShaderImage;
  return paint;
}

ui.Shader _cacheGradientShader(VectorGradient gradient) {
  final s = _gradientShader(gradient);
  gradient.backendCache = s;
  return s;
}

ui.Shader _cacheImageShader(VectorImageShader shader, ui.Image image) {
  final existing = shader.backendCache;
  if (existing is _CachedImageShader && identical(existing.image, image)) {
    return existing.shader;
  }
  final matrix4 = Float64List(16);
  (shader.transform ?? Affine2D.identity).writeMatrix4(matrix4);
  final created = ui.ImageShader(
    image,
    ui.TileMode.values[shader.tileX.index],
    ui.TileMode.values[shader.tileY.index],
    matrix4,
    filterQuality: ui.FilterQuality.values[shader.filterQuality.index],
  );
  shader.backendCache = _CachedImageShader(image, created);
  return created;
}

ui.Shader _gradientShader(VectorGradient gradient) {
  final colors = [for (final color in gradient.colors) ui.Color(color.argb)];
  final tileMode = ui.TileMode.values[gradient.tileMode.index];
  Float64List? matrix4;
  if (gradient.transform case final m?) {
    matrix4 = Float64List(16);
    m.writeMatrix4(matrix4);
  }
  final end = gradient.end;
  if (end != null) {
    return ui.Gradient.linear(
      _offset(gradient.start),
      _offset(end),
      colors,
      gradient.stops,
      tileMode,
      matrix4,
    );
  }
  final focal = gradient.focal;
  return ui.Gradient.radial(
    _offset(gradient.start),
    gradient.radius!,
    colors,
    gradient.stops,
    tileMode,
    matrix4,
    focal == null ? null : _offset(focal),
    gradient.focalRadius,
  );
}
