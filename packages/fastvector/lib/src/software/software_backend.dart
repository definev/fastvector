import 'dart:math' as math;
import 'dart:typed_data';

import '../backend/vector_canvas.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import '../geometry/path_geometry.dart';
import '../geometry/raster_geometry.dart';
import '../geometry/vector_path.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'gradient_lut.dart';
import 'pixel_buffer_surface.dart';
import 'scanline_rasterizer.dart';
import 'software_workspace.dart';
import 'swar_blender.dart';
import 'vector_pixels.dart';

/// Opens stateful vector canvases on caller-owned pixel surfaces.
final class SoftwareVectorBackend implements VectorBackend<PixelBufferSurface> {
  SoftwareVectorBackend({bool preferNative = true})
    : workspace = SoftwareVectorWorkspace(preferNative: preferNative);

  final SoftwareVectorWorkspace workspace;
  final _spans = RleSpans();
  final _clippedSpans = RleSpans(initialSpans: 0);
  final _binarySpans = RleSpans(initialSpans: 0);
  PolylineSink? _pathSink;
  PolylineSink get _sink => _pathSink ??= PolylineSink();
  PolyPath? _transformed;
  final _stroke = PolyPath();
  final _strokeScratch = StrokeScratch();
  NativePixelBuffer? _nativeLut;
  VectorGradient? _lastGradient;
  bool _disposed = false;

  @override
  VectorBackendCapabilities get capabilities =>
      const VectorBackendCapabilities(supportsBlendModes: true);

  @override
  SoftwareVectorCanvas openCanvas(PixelBufferSurface surface) {
    _checkAlive();
    return SoftwareVectorCanvas._(this, surface);
  }

  void _checkAlive() {
    if (_disposed) throw StateError('SoftwareVectorBackend has been disposed');
  }

  // The rasterizer consumes geometry synchronously. Leave large one-off
  // outlines to the caller of this draw instead of retaining their buffers.
  static bool _oversized(PolyPath path) =>
      path.vx.length > PolyPath.softMaxVertices ||
      path.contourStart.length > PolyPath.softMaxContours;

  PolyPath _flatten(
    DartVectorPath path,
    Affine2D transform, {
    double tolerance = .15,
  }) {
    final outline = _sink.flatten(path, transform, tolerance: tolerance);
    if (_oversized(outline)) _pathSink = null;
    return outline;
  }

  /// Draws an evaluated polygon in device coordinates.
  void drawPolyPath(
    PixelBufferSurface surface,
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) => _draw(surface, path, paint, fillRule, Affine2D.identity, null);

  void _draw(
    PixelBufferSurface surface,
    PolyPath path,
    VectorPaint paint,
    FillRule2D fillRule,
    Affine2D transform,
    _SoftwareClip? clip, {
    bool pathInDeviceSpace = false,
  }) {
    _checkAlive();
    if (clip?.spans.spanCount == 0) return;
    final pixels = surface.buffer;
    var outline = path;
    if (paint.style == VectorStyle.stroke) {
      if (!(paint.strokeWidth > 0) || !paint.strokeWidth.isFinite) return;
      _stroke.clear();
      expandStroke(
        path,
        paint.strokeWidth * .5,
        paint.strokeCap.index + 1,
        paint.strokeJoin.index + 1,
        paint.strokeMiterLimit,
        .25,
        _stroke,
        _strokeScratch,
      );
      outline = _stroke;
      fillRule = FillRule2D.nonZero;
    }
    if (!pathInDeviceSpace && !identical(transform, Affine2D.identity)) {
      final local = outline;
      outline = (_transformed ??= PolyPath())
        ..clear()
        ..appendTransformed(
          local,
          transform.a,
          transform.b,
          transform.c,
          transform.d,
          transform.tx,
          transform.ty,
        );
      if (_oversized(outline)) _transformed = null;
    }
    final shader = paint.shader;
    final inverse = shader == null ? null : transform.inverse;
    if (shader != null && inverse == null) return;
    final color = premultiplyColor(paint.color);
    final mode = paint.blendMode;
    final filter = paint.colorFilter;
    final stride = surface.rowStride;
    final evenOdd = fillRule == FillRule2D.evenOdd;
    final plainFill =
        shader == null && filter == null && mode == BlendMode2D.srcOver;
    if (plainFill && paint.isAntiAlias && (clip == null || clip.isOpaqueRect)) {
      final rect = clip?.spans;
      final filled = workspace.preferNative
          ? workspace.rasterizeSolid(
              outline,
              evenOdd,
              null,
              rect?.minX ?? 0,
              rect?.minY ?? 0,
              rect?.maxX ?? surface.width,
              rect?.maxY ?? surface.height,
              pixels,
              0,
              0,
              stride,
              color,
            )
          : workspace.rasterizeSolidDart(
              outline,
              evenOdd,
              rect?.minX ?? 0,
              rect?.minY ?? 0,
              rect?.maxX ?? surface.width,
              rect?.maxY ?? surface.height,
              pixels.typedList,
              0,
              0,
              stride,
              color,
            );
      if (filled) return;
    }
    workspace.rasterize(
      outline,
      evenOdd,
      _spans,
      0,
      0,
      surface.width,
      surface.height,
    );
    if (_spans.spanCount == 0) return;
    var spans = _spans;
    if (clip != null) {
      final geometry = paint.isAntiAlias ? _spans : _thresholdGeometry();
      spans = _clippedSpans;
      RleSpans.intersect(geometry, clip.spans, spans);
      if (spans.spanCount == 0) return;
    }
    // A hard-edged shape is thresholded before intersection. Its clip
    // coverage must still be applied, just like an antialiased shape.
    final antialias = paint.isAntiAlias || clip != null;
    if (plainFill && antialias) {
      SwarBlender.fillSolidSpans(
        pixels.typedList,
        0,
        0,
        stride,
        spans,
        color,
        workspace.preferNative ? pixels : null,
      );
      return;
    }
    final sampler = shader == null ? null : SoftwareGradientSampler(shader);
    final opacity = paint.color.argb >>> 24;
    if (sampler != null &&
        filter == null &&
        mode == BlendMode2D.srcOver &&
        antialias &&
        sampler.supportsSpans) {
      _fillGradient(surface, spans, sampler, inverse!, opacity);
      return;
    }
    final dst = pixels.typedList;
    final solid = filterVectorPixel(color, filter);
    final words = spans.data;
    for (var i = 0; i < spans.spanCount * 2; i += 2) {
      final xy = words[i], run = words[i + 1];
      final y = (xy >>> 16) & 65535, x = xy & 65535;
      final coverage = (run & 255) + 1;
      if (!antialias && coverage < 128) continue;
      final factor = antialias ? coverage : 256;
      final end = x + (run >>> 8);
      for (var column = x; column < end; column++) {
        var source = solid;
        if (sampler != null) {
          final local = inverse!.transformPoint(Offset2D(column + .5, y + .5));
          final sample = sampler.sample(local.dx, local.dy);
          source = filterVectorPixel(
            SwarBlender.scalePremul255(sample, opacity),
            filter,
          );
        }
        final p = y * stride + column;
        dst[p] = blendCovered(source, dst[p], mode, factor);
      }
    }
  }

  void _fillGradient(
    PixelBufferSurface target,
    RleSpans spans,
    SoftwareGradientSampler sampler,
    Affine2D m,
    int opacity,
  ) {
    if (opacity == 0 || spans.spanCount == 0) return;
    final g = sampler.gradient;
    final start = g.start;
    // Span kernels encode a centered radial gradient as two endpoints.
    final ex = g.end?.dx ?? start.dx + g.radius!;
    final ey = g.end?.dy ?? start.dy;
    final radial = g.radius != null;
    final dst = target.buffer;
    final stride = target.rowStride;
    if (workspace.preferNative && isNativeGradientSupported) {
      // Keep a single upload buffer per backend. A Wasm allocation may grow
      // memory, so fetch typed views only after allocating it.
      final lut = _nativeLut ??= NativePixelBuffer(1024);
      if (!identical(g, _lastGradient)) {
        lut.typedList.setAll(0, sampler.lut);
        _lastGradient = g;
      }
      if (nativeGradientSpans(
        dst,
        0,
        0,
        stride,
        spans.buffer,
        spans.spanCount,
        lut,
        opacity,
        0,
        radial,
        m.a,
        m.b,
        m.c,
        m.d,
        m.tx,
        m.ty,
        start.dx,
        start.dy,
        ex,
        ey,
      )) {
        return;
      }
    }
    final fill = radial
        ? SwarBlender.fillRadialGradientSpans
        : SwarBlender.fillLinearGradientSpans;
    fill(
      dst.typedList,
      0,
      0,
      stride,
      spans,
      sampler.lut,
      opacity,
      m.a,
      m.b,
      m.c,
      m.d,
      m.tx,
      m.ty,
      start.dx,
      start.dy,
      ex,
      ey,
    );
  }

  RleSpans _thresholdGeometry() {
    _binarySpans.clear();
    var words = _spans.data;
    for (var i = 0; i < _spans.spanCount * 2; i += 2) {
      final xy = words[i], run = words[i + 1];
      if ((run & 255) >= 127 &&
          _binarySpans.addSpan(
            (xy >>> 16) & 65535,
            xy & 65535,
            run >>> 8,
            256,
          )) {
        words = _spans.data;
      }
    }
    return _binarySpans;
  }

  /// Releases backend scratch. Finish drawing and dispose its canvases first.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _nativeLut?.dispose();
    _nativeLut = null;
    _lastGradient = null;
    _pathSink = null;
    _transformed = null;
    workspace.dispose();
    _spans.dispose();
    _binarySpans.dispose();
    _clippedSpans.dispose();
  }
}

/// A raster command target. Finish saved layers with restore and dispose the
/// canvas before releasing its backend or surface.
final class SoftwareVectorCanvas
    with VectorCanvasEffects
    implements VectorCanvas {
  SoftwareVectorCanvas._(this._backend, this._target)
    : _rootWidth = _target.width,
      _rootHeight = _target.height;

  final int _rootWidth, _rootHeight;
  int _originX = 0, _originY = 0;

  // Only idle buffers count toward the cap. Never lend an active layer to
  // a nested saveLayer or retain an unusually large surface between draws.
  static const _maxCachedPixels = 512 * 512;
  PixelBufferSurface? _idleLayer;
  Uint32List? _blurScratch;

  PixelBufferSurface _acquireLayer(int width, int height) {
    final idle = _idleLayer;
    if (idle != null && idle.width == width && idle.height == height) {
      _idleLayer = null;
      if (_backend.workspace.preferNative) {
        simdClearPixels(idle.buffer, width * height);
      } else {
        SwarBlender.clearPixels(idle.buffer.typedList, width * height);
      }
      return idle;
    }
    return PixelBufferSurface(width, height);
  }

  void _releaseLayer(PixelBufferSurface surface) {
    if (surface.width * surface.height > _maxCachedPixels) {
      surface.dispose();
      return;
    }
    _idleLayer?.dispose();
    _idleLayer = surface;
  }

  Uint32List _scratch(int count) {
    if (count > _maxCachedPixels) return Uint32List(count);
    final cached = _blurScratch;
    if (cached != null && cached.length >= count) return cached;
    return _blurScratch = Uint32List(count);
  }

  final SoftwareVectorBackend _backend;
  PixelBufferSurface _target;
  final _stack = <_SavedCanvas>[];
  _SoftwareClip? _clip;
  Affine2D _transform = Affine2D.identity;
  bool _disposed = false;

  @override
  VectorBackendCapabilities get capabilities => _backend.capabilities;

  @override
  VectorPathFactory get paths => const DartVectorPathFactory();

  @override
  void save() {
    _checkAlive();
    _stack.add(_SavedCanvas(_transform, _clip));
  }

  void _checkAlive() {
    if (_disposed) throw StateError('SoftwareVectorCanvas has been disposed');
    _backend._checkAlive();
  }

  @override
  void saveLayer(Rect2D? bounds, VectorPaint paint) =>
      _saveLayer(bounds, paint);

  @override
  void saveBlurLayer(Rect2D? bounds, double sigmaX, double sigmaY) {
    if (!sigmaX.isFinite || sigmaX < 0 || !sigmaY.isFinite || sigmaY < 0) {
      throw ArgumentError('Blur requires finite nonnegative sigmas');
    }
    final ax = _transform.a * sigmaX, bx = _transform.b * sigmaX;
    final cy = _transform.c * sigmaY, dy = _transform.d * sigmaY;
    final deviceSigmaX = math.sqrt(ax * ax + cy * cy);
    final deviceSigmaY = math.sqrt(bx * bx + dy * dy);
    _saveLayer(bounds, VectorPaint(), (deviceSigmaX, deviceSigmaY));
  }

  void _saveLayer(Rect2D? bounds, VectorPaint paint, [(double, double)? blur]) {
    _checkAlive();
    var (left, top, right, bottom) = _layerRegion(bounds, blur);
    // An inherited clip applies once on restore. It may exclude pixels
    // needed by a blur nested inside an otherwise ordinary layer.
    final empty = left >= right || top >= bottom || _clip?.spans.spanCount == 0;
    if (empty) {
      left = top = right = bottom = 0;
    }
    final layer = _SoftwareLayer(_target, left, top, paint.copy(), blur, empty);
    // Avoid zero-length native allocations on empty clips.
    final buffer = _acquireLayer(
      empty ? 1 : right - left,
      empty ? 1 : bottom - top,
    );
    _stack.add(_SavedCanvas(_transform, _clip, layer));
    _target = buffer;
    // Keep subsequent geometry, gradients and local clips in layer pixels.
    if (left != 0 || top != 0) {
      _originX += left;
      _originY += top;
      _transform = _transform.translateAfter(
        Offset2D(-left.toDouble(), -top.toDouble()),
      );
    }
    // Apply the inherited coverage once, when the isolated layer is restored.
    _clip = null;
  }

  @override
  void restore() {
    if (_stack.isEmpty) return;
    final state = _stack.removeLast();
    if (!identical(_clip, state.clip)) _clip?.release();
    _clip = state.clip;
    _transform = state.transform;
    final layer = state.layer;
    if (layer == null) return;
    final source = _target;
    _target = layer.parent;
    _originX -= layer.left;
    _originY -= layer.top;
    try {
      _compositeLayer(source, layer);
    } finally {
      _releaseLayer(source);
    }
  }

  @override
  void translate(double dx, double dy) =>
      transform(Affine2D(1, 0, 0, 1, dx, dy));

  @override
  void transform(Affine2D transform) {
    _checkAlive();
    _transform = identical(_transform, Affine2D.identity)
        ? transform
        : _transform * transform;
  }

  @override
  void clipRect(Rect2D rect) {
    _checkAlive();
    _clipOutline(_backend._sink.rectangle(rect, _transform), false);
  }

  @override
  void clipPath(VectorPath path) {
    _checkAlive();
    final outline = _backend._flatten(_asDartPath(path), _transform);
    _clipOutline(outline, path.fillType == FillRule2D.evenOdd);
  }

  void _clipOutline(PolyPath outline, bool evenOdd) {
    // Native coverage retries by doubling the buffer on overflow.
    final spans = RleSpans(initialSpans: 16);
    _backend.workspace.rasterize(
      outline,
      evenOdd,
      spans,
      0,
      0,
      _target.width,
      _target.height,
    );
    _SoftwareClip? parent = _clip;
    if (parent != null) {
      final intersection = RleSpans(initialSpans: 0);
      RleSpans.intersect(parent.spans, spans, intersection);
      spans.dispose();
      if (_stack.isEmpty ||
          !identical(parent, _stack.last.clip) ||
          _stack.last.layer != null) {
        parent.release();
      }
      _clip = _SoftwareClip(intersection);
    } else {
      _clip = _SoftwareClip(spans);
    }
  }

  @override
  void drawRect(Rect2D rect, VectorPaint paint) {
    if (rect.isEmpty) return;
    _checkAlive();
    final fill = paint.style != VectorStyle.stroke;
    final outline = _backend._sink.rectangle(
      rect,
      fill ? _transform : Affine2D.identity,
    );
    _backend._draw(
      _target,
      outline,
      paint,
      FillRule2D.nonZero,
      _transform,
      _clip,
      pathInDeviceSpace: fill,
    );
  }

  @override
  void drawRoundedRect(Rect2D rect, double radius, VectorPaint paint) {
    if (rect.isEmpty ||
        !rect.left.isFinite ||
        !rect.top.isFinite ||
        !rect.right.isFinite ||
        !rect.bottom.isFinite) {
      return;
    }
    if (!(radius > 0)) {
      drawRect(rect, paint);
      return;
    }
    final r = radius.clamp(0.0, math.min(rect.width, rect.height) * .5);
    final l = rect.left, t = rect.top, b = rect.bottom, x = rect.right;
    const quarter = math.pi / 2;
    final path = DartVectorPath()
      ..arcTo(
        Rect2D.fromLTWH(x - 2 * r, t, 2 * r, 2 * r),
        -quarter,
        quarter,
        true,
      )
      ..arcTo(
        Rect2D.fromLTWH(x - 2 * r, b - 2 * r, 2 * r, 2 * r),
        0,
        quarter,
        false,
      )
      ..arcTo(
        Rect2D.fromLTWH(l, b - 2 * r, 2 * r, 2 * r),
        quarter,
        quarter,
        false,
      )
      ..arcTo(Rect2D.fromLTWH(l, t, 2 * r, 2 * r), math.pi, quarter, false)
      ..close();
    drawBezierPath(path, paint);
  }

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) {
    _checkAlive();
    final dartPath = _asDartPath(path);
    if (paint.style == VectorStyle.stroke) {
      // Expand the stroke in local coordinates, with enough subdivision for
      // the scale of the destination.
      final a = _transform.a, b = _transform.b;
      final c = _transform.c, d = _transform.d;
      final scale = math.sqrt(a * a + b * b + c * c + d * d);
      final outline = _backend._flatten(
        dartPath,
        Affine2D.identity,
        tolerance: .15 / math.max(1.0, scale),
      );
      drawPolyPath(outline, paint, fillRule: path.fillType);
      return;
    }
    final outline = _backend._flatten(dartPath, _transform);
    _backend._draw(
      _target,
      outline,
      paint,
      path.fillType,
      _transform,
      _clip,
      pathInDeviceSpace: true,
    );
  }

  @override
  void drawPolyPath(
    PolyPath path,
    VectorPaint paint, {
    FillRule2D fillRule = FillRule2D.nonZero,
  }) {
    _checkAlive();
    _backend._draw(_target, path, paint, fillRule, _transform, _clip);
  }

  /// Discards pending layers and releases canvas-owned scratch.
  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    while (_stack.isNotEmpty) {
      final state = _stack.removeLast();
      if (!identical(_clip, state.clip)) _clip?.release();
      _clip = state.clip;
      if (state.layer case final layer?) {
        _target.dispose();
        _target = layer.parent;
      }
    }
    _clip?.release();
    _clip = null;
    _idleLayer?.dispose();
    _idleLayer = null;
    _blurScratch = null;
  }

  (int, int, int, int) _layerRegion(Rect2D? bounds, (double, double)? blur) {
    final width = _target.width, height = _target.height;
    if (blur == null && bounds == null) return (0, 0, width, height);
    final rx = blur == null ? 0 : blurRadius(blur.$1, _rootWidth);
    final ry = blur == null ? 0 : blurRadius(blur.$2, _rootHeight);
    // A nested blur may read outside its cropped parent. Allow one kernel
    // radius on each side, but never sample beyond the original surface.
    final x0 = -math.min(rx, _originX), y0 = -math.min(ry, _originY);
    final x1 = math.min(width + rx, _rootWidth - _originX);
    final y1 = math.min(height + ry, _rootHeight - _originY);
    if (bounds == null) return (x0, y0, x1, y1);
    if (bounds.isEmpty) return (0, 0, 0, 0);
    final m = _transform;
    final a = m.transformPoint(Offset2D(bounds.left, bounds.top));
    final b = m.transformPoint(Offset2D(bounds.right, bounds.top));
    final c = m.transformPoint(Offset2D(bounds.left, bounds.bottom));
    final d = m.transformPoint(Offset2D(bounds.right, bounds.bottom));
    final left = math.min(math.min(a.dx, b.dx), math.min(c.dx, d.dx));
    final top = math.min(math.min(a.dy, b.dy), math.min(c.dy, d.dy));
    final right = math.max(math.max(a.dx, b.dx), math.max(c.dx, d.dx));
    final bottom = math.max(math.max(a.dy, b.dy), math.max(c.dy, d.dy));
    if (!(left < x1 &&
        top < y1 &&
        right > x0 &&
        bottom > y0 &&
        left < right &&
        top < bottom)) {
      return (0, 0, 0, 0);
    }
    // Reserve the blur output halo around the transformed input bounds.
    return (
      (left - rx).clamp(x0, x1).floor(),
      (top - ry).clamp(y0, y1).floor(),
      (right + rx).clamp(x0, x1).ceil(),
      (bottom + ry).clamp(y0, y1).ceil(),
    );
  }

  void _compositeLayer(PixelBufferSurface source, _SoftwareLayer layer) {
    if (layer.empty) return;
    var x0 = layer.left, y0 = layer.top;
    var x1 = x0 + source.width, y1 = y0 + source.height;
    if (layer.blur case (final x, final y)) {
      final area = blurSurface(source, x, y, _rootWidth, _rootHeight, _scratch);
      if (area == null) return;
      x0 = math.max(0, layer.left + area.$1);
      y0 = math.max(0, layer.top + area.$2);
      x1 = math.min(_target.width, layer.left + area.$3);
      y1 = math.min(_target.height, layer.top + area.$4);
      if (x0 >= x1 || y0 >= y1) return;
    }
    final src = source.buffer.typedList;
    final dst = _target.buffer.typedList;
    final mode = layer.paint.blendMode;
    final filter = layer.paint.colorFilter;
    final opacity = layer.paint.color.argb >>> 24;
    void drawRun(int y, int left, int right, int coverage) {
      final sourceRow = (y - layer.top) * source.rowStride - layer.left,
          destinationRow = y * _target.rowStride;
      for (var x = left; x < right; x++) {
        final i = destinationRow + x;
        final filtered = filterVectorPixel(src[sourceRow + x], filter);
        final pixel = SwarBlender.scalePremul255(filtered, opacity);
        dst[i] = blendCovered(pixel, dst[i], mode, coverage);
      }
    }

    final clip = _clip?.spans;
    if (clip == null) {
      for (var y = y0; y < y1; y++) {
        drawRun(y, x0, x1, 256);
      }
    } else {
      final words = clip.data;
      for (var i = 0; i < clip.spanCount * 2; i += 2) {
        final xy = words[i], run = words[i + 1];
        final y = (xy >>> 16) & 65535, x = xy & 65535;
        if (y < y0) continue;
        if (y >= y1) break;
        drawRun(
          y,
          math.max(x0, x),
          math.min(x1, x + (run >>> 8)),
          (run & 255) + 1,
        );
      }
    }
  }
}

DartVectorPath _asDartPath(VectorPath path) {
  if (path is DartVectorPath) return path;
  throw ArgumentError.value(
    path,
    'path',
    'Use a DartVectorPath for a software canvas',
  );
}

final class _SoftwareClip {
  _SoftwareClip(this.spans);
  final RleSpans spans;
  // A clip is immutable until released. Only a fully covered, contiguous
  // rectangle is equivalent to the rasterizer's integer clip bounds.
  late final bool isOpaqueRect = _checkRect();

  bool _checkRect() {
    if (spans.spanCount == 0 || spans.spanCount != spans.maxY - spans.minY) {
      return false;
    }
    final words = spans.data;
    final run = ((spans.maxX - spans.minX) << 8) | 255;
    for (var i = 0; i < spans.spanCount; i++) {
      final xy = ((spans.minY + i) << 16) | spans.minX;
      if (words[i * 2] != xy.toSigned(32) || words[i * 2 + 1] != run) {
        return false;
      }
    }
    return true;
  }

  void release() => spans.dispose();
}

final class _SavedCanvas {
  _SavedCanvas(this.transform, this.clip, [this.layer]);
  final Affine2D transform;
  final _SoftwareClip? clip;
  final _SoftwareLayer? layer;
}

final class _SoftwareLayer {
  _SoftwareLayer(
    this.parent,
    this.left,
    this.top,
    this.paint,
    this.blur,
    this.empty,
  );
  final PixelBufferSurface parent;
  final int left, top;
  final VectorPaint paint;
  final (double, double)? blur;
  final bool empty;
}
