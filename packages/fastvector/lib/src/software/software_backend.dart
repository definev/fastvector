import 'dart:math' as math;
import 'dart:typed_data';

import '../backend/vector_canvas.dart';
import '../core/image.dart';
import '../core/paint.dart';
import '../core/primitives.dart';
import '../geometry/path_geometry.dart';
import '../geometry/polygon_boolean.dart';
import '../geometry/raster_geometry.dart';
import '../geometry/vector_path.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'gradient_lut.dart';
import 'image_sampler.dart';
import 'pixel_buffer_surface.dart';
import 'scanline_rasterizer.dart';
import 'software_workspace.dart';
import 'swar_blender.dart';
import 'vector_pixels.dart';
import 'winding_rasterizer.dart';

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
  PolyPath? _stroke;
  StrokeScratch? _strokeScratch;
  static const _maxNativeLuts = 16;
  final _nativeLuts = Map<VectorGradient, NativePixelBuffer>.identity();
  // Bounded LRU cache of pinned off-heap buffers for CPU-resident PixelVectorImages.
  static const _maxNativeImagePixels = 4 * 1024 * 1024; // 16 MiB
  final _nativeImages = <int, NativePixelBuffer>{};
  int _nativeImagePixels = 0;
  // Capacity-based persistent layer buffer pool (survives across frames!).
  static const _maxCachedPixels = 512 * 512;
  static const _maxPooledTotalPixels = 8 * 512 * 512;
  final _layerBufPool = <NativePixelBuffer>[];
  int _pooledPixels = 0;
  Uint32List? _blurScratch;
  bool _disposed = false;

  PixelBufferSurface _acquireLayer(int width, int height) {
    final need = width * height;
    var bestIdx = -1;
    var bestLen = 0x7FFFFFFF;
    for (var i = 0; i < _layerBufPool.length; i++) {
      final len = _layerBufPool[i].typedList.length;
      if (len >= need && len < bestLen) {
        bestIdx = i;
        bestLen = len;
        if (len == need) break;
      }
    }
    if (bestIdx >= 0) {
      final buf = _layerBufPool.removeAt(bestIdx);
      _pooledPixels -= buf.typedList.length;
      if (workspace.preferNative) {
        simdClearPixels(buf, need);
      } else {
        SwarBlender.clearPixels(buf.typedList, need);
      }
      return PixelBufferSurface.borrowed(width, height, buf);
    }
    if (need <= _maxCachedPixels) {
      final buf = NativePixelBuffer(need);
      return PixelBufferSurface.borrowed(width, height, buf);
    }
    return PixelBufferSurface(width, height);
  }

  void _releaseLayer(PixelBufferSurface surface) {
    final buf = surface.buffer;
    final cap = buf.typedList.length;
    if (cap > _maxCachedPixels) {
      surface.dispose();
      return;
    }
    surface.dispose(); // borrowed: does not free `buf`
    while (_layerBufPool.isNotEmpty &&
        _pooledPixels + cap > _maxPooledTotalPixels) {
      final evicted = _layerBufPool.removeAt(0);
      _pooledPixels -= evicted.typedList.length;
      evicted.dispose();
    }
    _layerBufPool.add(buf);
    _pooledPixels += cap;
  }

  Uint32List _acquireBlurScratch(int count) {
    if (count > _maxCachedPixels) return Uint32List(count);
    final cached = _blurScratch;
    if (cached != null && cached.length >= count) return cached;
    return _blurScratch = Uint32List(count);
  }

  @override
  VectorBackendCapabilities get capabilities => const VectorBackendCapabilities(
    supportsBlendModes: true,
    supportsImages: true,
  );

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

  final _emptyPath = PolyPath(initialVertices: 0, initialContours: 0);
  PolygonBooleanScratch? _booleanScratch;
  final _filledOutlinesNonZero =
      Expando<({PolyPath path, bool needsWinding})>();
  final _filledOutlinesEvenOdd =
      Expando<({PolyPath path, bool needsWinding})>();

  // Signed area is coverage only after resolving overlaps and crossings.
  // A rejected boolean operation must keep that obligation through the
  // device transform, even when the source geometry is cached.
  ({PolyPath path, bool needsWinding}) _fillOutline(
    PolyPath path,
    FillRule2D rule, {
    bool cache = false,
  }) {
    if (path.vertexCount < 4) return (path: path, needsWinding: false);
    final outlineCache = rule == FillRule2D.evenOdd
        ? _filledOutlinesEvenOdd
        : _filledOutlinesNonZero;
    if (cache) {
      final hit = outlineCache[path];
      if (hit != null) return hit;
    }
    var needsWinding = path.contourCount > 1 || !_isConvex(path);
    var result = path;
    if (needsWinding &&
        path.vertexCount <= PolygonBooleanScratch.maxInputSegments) {
      final out = PolyPath(
        initialVertices: path.vertexCount,
        initialContours: path.contourCount,
      );
      if (PolygonBoolean.combine(
        PathOp2D.union,
        path,
        _emptyPath,
        out,
        _booleanScratch ??= PolygonBooleanScratch(),
        lhsFillRule: rule,
      )) {
        result = out;
        needsWinding = false;
      }
    }
    final fill = (path: result, needsWinding: needsWinding);
    if (cache) outlineCache[path] = fill;
    return fill;
  }

  void _rasterize(
    PolyPath path,
    bool needsWinding,
    bool evenOdd,
    RleSpans spans,
    int x0,
    int y0,
    int x1,
    int y1,
  ) {
    if (needsWinding) {
      rasterizeWinding(path, evenOdd, spans, x0, y0, x1, y1);
    } else {
      workspace.rasterize(path, evenOdd, spans, x0, y0, x1, y1);
    }
  }

  // A convex contour turns in one direction exactly once. Checking only
  // the sign of successive cross products would misclassify a pentagram.
  static bool _isConvex(PolyPath path) {
    final n = path.vertexCount;
    final x = path.vx, y = path.vy;
    var dx = x[0] - x[n - 1], dy = y[0] - y[n - 1];
    var turns = 0;
    var sign = 0;
    for (var i = 0; i < n; i++) {
      final next = i + 1 == n ? 0 : i + 1;
      final u = x[next] - x[i], v = y[next] - y[i];
      final cross = dx * v - dy * u;
      if (cross != 0) {
        final direction = cross > 0 ? 1 : -1;
        if (sign != 0 && sign != direction) return false;
        sign = direction;
      } else if (dx * u + dy * v <= 0) {
        return false;
      }
      if ((dy > 0) != (v > 0)) turns++;
      dx = u;
      dy = v;
    }
    return turns == 2;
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
    bool cacheFill = false,
  }) {
    _checkAlive();
    if (clip != null && clip.isEmpty) return;
    final pixels = surface.buffer;
    var outline = path;
    if (paint.style == VectorStyle.stroke) {
      if (!(paint.strokeWidth > 0) || !paint.strokeWidth.isFinite) return;
      // Expansion happens in local coordinates. Bound round-join and cap
      // error after the transform using the largest singular value.
      final a = transform.a, b = transform.b, c = transform.c, d = transform.d;
      final scale =
          0.5 *
          (math.sqrt((a + d) * (a + d) + (b - c) * (b - c)) +
              math.sqrt((a - d) * (a - d) + (b + c) * (b + c)));
      final stroke = (_stroke ??= PolyPath())..clear();
      expandStroke(
        path,
        paint.strokeWidth * .5,
        paint.strokeCap.index + 1,
        paint.strokeJoin.index + 1,
        paint.strokeMiterLimit,
        .25 / math.max(1.0, scale),
        stroke,
        _strokeScratch ??= StrokeScratch(workspace.nativeStroke),
      );
      outline = stroke;
      fillRule = FillRule2D.nonZero;
    }
    final fill = _fillOutline(outline, fillRule, cache: cacheFill);
    outline = fill.path;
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

    // Restrict dense coverage storage to the intersection of the clip
    // and the device outline. Keep large sparse draws on the sparse path.
    var effectiveClip = clip;
    final opaqueClip = clip != null && clip.isOpaqueRect;
    var rx0 = opaqueClip ? clip.minX : 0, ry0 = opaqueClip ? clip.minY : 0;
    var rx1 = opaqueClip ? clip.maxX : surface.width;
    var ry1 = opaqueClip ? clip.maxY : surface.height;
    final dense = !fill.needsWinding && (rx1 - rx0) * (ry1 - ry0) <= 262144;
    final vc = outline.vertexCount;
    if (vc == 0) return;
    if (dense || (clip != null && !opaqueClip)) {
      final vx = outline.vx, vy = outline.vy;
      var minX = vx[0], maxX = minX;
      var minY = vy[0], maxY = minY;
      for (var i = 1; i < vc; i++) {
        final x = vx[i], y = vy[i];
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
      // A closed contour contributes only within its device-space hull.
      // Clamp before rounding, including Float32 overflow in transforms.
      if (minX.isFinite && maxX.isFinite && minY.isFinite && maxY.isFinite) {
        if (maxX <= (clip?.minX ?? rx0) ||
            minX >= (clip?.maxX ?? rx1) ||
            maxY <= (clip?.minY ?? ry0) ||
            minY >= (clip?.maxY ?? ry1)) {
          return;
        }
        if (dense) {
          if (minX > rx0) rx0 = minX.floor();
          if (minY > ry0) ry0 = minY.floor();
          if (maxX < rx1) rx1 = maxX.ceil();
          if (maxY < ry1) ry1 = maxY.ceil();
        }
      }
      if (clip != null &&
          !opaqueClip &&
          clip.hasInnerOpaqueRect &&
          minX >= clip.inX0 &&
          maxX <= clip.inX1 &&
          minY >= clip.inY0 &&
          maxY <= clip.inY1) {
        effectiveClip = null;
      }
    }

    final shader = paint.shader;
    Affine2D? inverse;
    if (shader != null) {
      final gradientSpace = shader.transform == null
          ? transform
          : transform * shader.transform!;
      inverse = gradientSpace.inverse;
      if (inverse == null) return;
    }
    final color = premultiplyColor(paint.color);
    final mode = paint.blendMode;
    final filter = paint.colorFilter;
    final stride = surface.rowStride;
    final evenOdd = fillRule == FillRule2D.evenOdd;
    final plainFill =
        shader == null && filter == null && mode == BlendMode2D.srcOver;
    final rectClip = effectiveClip != null && effectiveClip.isOpaqueRect
        ? effectiveClip
        : null;
    if (rx0 >= rx1 || ry0 >= ry1) return;

    if (!fill.needsWinding &&
        plainFill &&
        paint.isAntiAlias &&
        (effectiveClip == null || rectClip != null)) {
      final filled = workspace.preferNative
          ? workspace.rasterizeSolid(
              outline,
              evenOdd,
              null,
              rx0,
              ry0,
              rx1,
              ry1,
              pixels,
              0,
              0,
              stride,
              color,
            )
          : workspace.rasterizeSolidDart(
              outline,
              evenOdd,
              rx0,
              ry0,
              rx1,
              ry1,
              pixels.typedList,
              0,
              0,
              stride,
              color,
            );
      if (filled) return;
    }
    _rasterize(outline, fill.needsWinding, evenOdd, _spans, rx0, ry0, rx1, ry1);
    if (_spans.spanCount == 0) return;
    var spans = _spans;
    final needSpanClip = effectiveClip != null && rectClip == null;
    if (needSpanClip) {
      final geometry = paint.isAntiAlias ? _spans : _thresholdGeometry();
      spans = _clippedSpans;
      RleSpans.intersect(geometry, effectiveClip.spans!, spans);
      if (spans.spanCount == 0) return;
    }
    // A hard-edged shape is thresholded before intersection. Its clip
    // coverage must still be applied, just like an antialiased shape.
    final antialias = paint.isAntiAlias || needSpanClip;
    if (plainFill && antialias) {
      SwarBlender.fillSolidSpans(
        pixels.typedList,
        0,
        0,
        stride,
        spans,
        color,
        workspace.preferNative ? pixels : null,
        pixels.simdView,
        pixels.wordView,
      );
      return;
    }
    final gradientSampler = shader is VectorGradient
        ? SoftwareGradientSampler(shader)
        : null;
    final imageSampler = shader is VectorImageShader
        ? SoftwareImageSampler(
            _asPixelImage(shader.image),
            tileX: shader.tileX,
            tileY: shader.tileY,
            filterQuality: shader.filterQuality,
            deviceToImage: inverse!,
          )
        : null;
    final opacity = paint.color.argb >>> 24;
    if (gradientSampler != null &&
        filter == null &&
        mode == BlendMode2D.srcOver &&
        antialias &&
        (gradientSampler.supportsSpans || gradientSampler.supportsFocalSpans)) {
      _fillGradient(surface, spans, gradientSampler, inverse!, opacity);
      return;
    }
    if (imageSampler != null &&
        filter == null &&
        mode == BlendMode2D.srcOver &&
        antialias) {
      _fillImage(surface, spans, imageSampler, inverse!, opacity);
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
        if (gradientSampler != null) {
          final local = inverse!.transformPoint(Offset2D(column + .5, y + .5));
          final sample = gradientSampler.sample(local.dx, local.dy);
          source = filterVectorPixel(
            SwarBlender.scalePremul255(sample, opacity),
            filter,
          );
        } else if (imageSampler != null) {
          final local = inverse!.transformPoint(Offset2D(column + .5, y + .5));
          final sample = imageSampler.sample(local.dx, local.dy);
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

  NativePixelBuffer? _obtainNativeImage(PixelVectorImage image) {
    final key = image.imageId;
    final hit = _nativeImages.remove(key);
    if (hit != null) {
      _nativeImages[key] = hit;
      return hit;
    }
    final count = image.width * image.height;
    if (count <= 0 || count > _maxNativeImagePixels) return null;
    while (_nativeImages.isNotEmpty &&
        _nativeImagePixels + count > _maxNativeImagePixels) {
      final oldestKey = _nativeImages.keys.first;
      final evicted = _nativeImages.remove(oldestKey)!;
      _nativeImagePixels -= evicted.typedList.length;
      evicted.dispose();
    }
    final buf = NativePixelBuffer(count);
    final src = image.premulBgraPixels;
    if (image.rowStride == image.width) {
      buf.typedList.setRange(0, count, src);
    } else {
      for (var y = 0; y < image.height; y++) {
        buf.typedList.setRange(
          y * image.width,
          (y + 1) * image.width,
          src,
          y * image.rowStride,
        );
      }
    }
    _nativeImages[key] = buf;
    _nativeImagePixels += count;
    return buf;
  }

  void _fillImage(
    PixelBufferSurface target,
    RleSpans spans,
    SoftwareImageSampler sampler,
    Affine2D m,
    int opacity,
  ) {
    if (opacity == 0 || spans.spanCount == 0) return;
    if (workspace.preferNative &&
        isNativeImageSupported &&
        sampler.supportsSingleMipSpans) {
      final mip = sampler.primaryMip;
      final srcBuf = _obtainNativeImage(mip);
      if (srcBuf != null) {
        final mipInv = sampler.mipInverse(m);
        final filterMode = sampler.filterQuality == FilterQuality2D.none
            ? 0
            : 1;
        if (nativeImageSpans(
          target.buffer,
          target.rowStride,
          spans.buffer,
          spans.spanCount,
          srcBuf,
          mip.width,
          mip.height,
          mip.width,
          mipInv.a,
          mipInv.b,
          mipInv.c,
          mipInv.d,
          mipInv.tx,
          mipInv.ty,
          sampler.tileX.index,
          sampler.tileY.index,
          filterMode,
          opacity,
        )) {
          return;
        }
      }
    }
    sampler.fillSpansSrcOver(
      target.buffer.typedList,
      target.rowStride,
      spans,
      m,
      opacity,
    );
  }

  NativePixelBuffer _obtainNativeLut(VectorGradient g, Uint32List lutData) {
    final hit = _nativeLuts[g];
    if (hit != null) return hit;
    final NativePixelBuffer buf;
    if (_nativeLuts.length >= _maxNativeLuts) {
      final oldest = _nativeLuts.keys.first;
      buf = _nativeLuts.remove(oldest)!;
    } else {
      buf = NativePixelBuffer(1024);
    }
    buf.typedList.setAll(0, lutData);
    _nativeLuts[g] = buf;
    return buf;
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
    final dst = target.buffer;
    final stride = target.rowStride;
    final focus = g.focal;
    if (focus != null) {
      final radius = g.radius!;
      if (workspace.preferNative && isNativeGradientSupported) {
        final lut = _obtainNativeLut(g, sampler.lut);
        if (nativeFocalGradientSpans(
          dst,
          0,
          0,
          stride,
          spans.buffer,
          spans.spanCount,
          lut,
          opacity,
          m.a,
          m.b,
          m.c,
          m.d,
          m.tx,
          m.ty,
          start.dx,
          start.dy,
          radius,
          focus.dx,
          focus.dy,
          opaqueHint: sampler.isOpaque ? 1 : 0,
        )) {
          return;
        }
      }
      SwarBlender.fillFocalGradientSpans(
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
        radius,
        focus.dx,
        focus.dy,
      );
      return;
    }
    // Span kernels encode a centered radial gradient as two endpoints.
    final ex = g.end?.dx ?? start.dx + g.radius!;
    final ey = g.end?.dy ?? start.dy;
    final radial = g.radius != null;
    if (workspace.preferNative && isNativeGradientSupported) {
      final lut = _obtainNativeLut(g, sampler.lut);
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
        opaqueHint: sampler.isOpaque ? 1 : 0,
      )) {
        return;
      }
    }
    if (radial) {
      SwarBlender.fillRadialGradientSpans(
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
        dst4: dst.simdView,
        dst64: dst.wordView,
      );
    } else {
      SwarBlender.fillLinearGradientSpans(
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
        dst4: dst.simdView,
        dst64: dst.wordView,
      );
    }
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
    for (final buf in _layerBufPool) {
      buf.dispose();
    }
    _layerBufPool.clear();
    _pooledPixels = 0;
    _blurScratch = null;
    for (final buf in _nativeLuts.values) {
      buf.dispose();
    }
    _nativeLuts.clear();
    for (final buf in _nativeImages.values) {
      buf.dispose();
    }
    _nativeImages.clear();
    _nativeImagePixels = 0;
    _pathSink = null;
    _booleanScratch = null;
    _stroke = null;
    _strokeScratch = null;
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

  PixelBufferSurface _acquireLayer(int width, int height) =>
      _backend._acquireLayer(width, height);

  void _releaseLayer(PixelBufferSurface surface) =>
      _backend._releaseLayer(surface);

  final SoftwareVectorBackend _backend;
  PixelBufferSurface _target;
  final _stack = <_SavedCanvas>[];
  int _stackDepth = 0;
  final Int32List _regionOut = Int32List(4);
  final Float64List _blurWeights = Float64List(64);
  late final Uint32List Function(int) _scratchFn = _backend._acquireBlurScratch;
  _SoftwareClip? _clip;
  Affine2D _transform = Affine2D.identity;
  bool _disposed = false;

  @override
  VectorBackendCapabilities get capabilities => _backend.capabilities;

  @override
  VectorPathFactory get paths => const DartVectorPathFactory();

  _SavedCanvas _pushFrame() {
    final depth = _stackDepth++;
    if (depth < _stack.length) return _stack[depth];
    final frame = _SavedCanvas();
    _stack.add(frame);
    return frame;
  }

  @override
  void save() {
    _checkAlive();
    final frame = _pushFrame();
    frame.transform = _transform;
    frame.clip = _clip;
    frame.hasLayer = false;
  }

  void _checkAlive() {
    if (_disposed) throw StateError('SoftwareVectorCanvas has been disposed');
    _backend._checkAlive();
  }

  @override
  void saveLayer(Rect2D? bounds, VectorPaint paint) => _saveLayer(
    bounds,
    paint.blendMode,
    paint.color.argb >>> 24,
    paint.colorFilter,
    false,
    0.0,
    0.0,
  );

  @override
  void saveBlurLayer(
    Rect2D? bounds,
    double sigmaX,
    double sigmaY, {
    VectorColorFilter? colorFilter,
  }) {
    if (!sigmaX.isFinite || sigmaX < 0 || !sigmaY.isFinite || sigmaY < 0) {
      throw ArgumentError('Blur requires finite nonnegative sigmas');
    }
    final ax = _transform.a * sigmaX, bx = _transform.b * sigmaX;
    final cy = _transform.c * sigmaY, dy = _transform.d * sigmaY;
    final deviceSigmaX = math.sqrt(ax * ax + cy * cy);
    final deviceSigmaY = math.sqrt(bx * bx + dy * dy);
    _saveLayer(
      bounds,
      BlendMode2D.srcOver,
      255,
      colorFilter,
      true,
      deviceSigmaX,
      deviceSigmaY,
    );
  }

  /// Maps a local-space [bounds] rectangle to clamped device pixel bounds
  /// `(left, top, right, bottom)` relative to the current canvas target.
  (int, int, int, int) mapBoundsToDevice(Rect2D bounds) {
    _layerRegionInto(bounds, false, 0.0, 0.0, _regionOut);
    return (_regionOut[0], _regionOut[1], _regionOut[2], _regionOut[3]);
  }

  /// Current local-to-device transform on this software canvas.
  Affine2D get currentTransform => _transform;

  /// Root surface dimensions (used for blur radius clamping).
  int get rootWidth => _rootWidth;
  int get rootHeight => _rootHeight;

  /// Whether native SIMD kernels are enabled on this backend.
  bool get preferNative => _backend.workspace.preferNative;

  /// Acquires a zeroed pooled offscreen surface from the backend pool.
  PixelBufferSurface acquireScratchSurface(int width, int height) =>
      _backend._acquireLayer(width, height);

  /// Returns a scratch surface acquired via [acquireScratchSurface] or
  /// [captureDeviceRegion] back to the backend pool.
  void releaseScratchSurface(PixelBufferSurface surface) =>
      _backend._releaseLayer(surface);

  /// Renders [draw] ONCE into an isolated pooled surface covering the clamped
  /// device pixel rectangle `(left, top, right, bottom)` of the current target.
  PixelBufferSurface captureDeviceRegion(
    int left,
    int top,
    int right,
    int bottom,
    void Function() draw,
  ) {
    _checkAlive();
    final w = right - left;
    final h = bottom - top;
    final buf = _backend._acquireLayer(w, h);
    final savedTarget = _target;
    final savedTransform = _transform;
    final savedClip = _clip;
    final savedOx = _originX;
    final savedOy = _originY;
    _target = buf;
    _clip = null;
    if (left != 0 || top != 0) {
      _originX += left;
      _originY += top;
      _transform = _transform.translateAfter(
        Offset2D(-left.toDouble(), -top.toDouble()),
      );
    }
    try {
      draw();
    } finally {
      _target = savedTarget;
      _transform = savedTransform;
      _clip = savedClip;
      _originX = savedOx;
      _originY = savedOy;
    }
    return buf;
  }

  /// Composites a scratch surface (positioned at `(left, top)` in current target
  /// pixel coordinates) onto the current target, honoring active clips.
  void compositeScratchSurface(
    PixelBufferSurface source,
    int left,
    int top, {
    VectorPaint? paint,
  }) {
    _checkAlive();
    _compositeLayer(
      source,
      left,
      top,
      paint?.blendMode ?? BlendMode2D.srcOver,
      paint == null ? 255 : (paint.color.argb >>> 24),
      paint?.colorFilter,
      false,
      0.0,
      0.0,
      false,
    );
  }

  /// Runs separable Gaussian/3-pass box blur in-place on [surface].
  (int, int, int, int)? blurScratchSurface(
    PixelBufferSurface surface,
    double deviceSigmaX,
    double deviceSigmaY,
  ) => blurSurface(
    surface,
    deviceSigmaX,
    deviceSigmaY,
    _rootWidth,
    _rootHeight,
    _scratchFn,
    preferNative: _backend.workspace.preferNative,
  );

  /// Runs native SIMD or SWAR blend/matte composite from [src] onto [dst].
  void compositeSurfaces(
    PixelBufferSurface dst,
    int dstX,
    int dstY,
    PixelBufferSurface src,
    int srcX,
    int srcY,
    int width,
    int height, {
    BlendMode2D mode = BlendMode2D.srcOver,
    int opacity = 255,
    VectorColorFilter? colorFilter,
  }) {
    if (width <= 0 || height <= 0) return;
    final cx0 = dstX.clamp(0, dst.width);
    final cy0 = dstY.clamp(0, dst.height);
    final cx1 = (dstX + width).clamp(0, dst.width);
    final cy1 = (dstY + height).clamp(0, dst.height);
    if (cx0 >= cx1 || cy0 >= cy1) return;
    final clampedOpacity = opacity.clamp(0, 255);
    final savedTarget = _target;
    final savedClip = _clip;
    _target = dst;
    _clip = _SoftwareClip.rect(cx0, cy0, cx1, cy1);
    try {
      _compositeLayer(
        src,
        dstX - srcX,
        dstY - srcY,
        mode,
        clampedOpacity,
        colorFilter,
        false,
        0.0,
        0.0,
        false,
      );
    } finally {
      _target = savedTarget;
      _clip = savedClip;
    }
  }

  void _saveLayer(
    Rect2D? bounds,
    BlendMode2D blendMode,
    int opacity,
    VectorColorFilter? colorFilter,
    bool hasBlur,
    double blurX,
    double blurY,
  ) {
    _checkAlive();
    _layerRegionInto(bounds, hasBlur, blurX, blurY, _regionOut);
    var left = _regionOut[0];
    var top = _regionOut[1];
    final right = _regionOut[2];
    final bottom = _regionOut[3];
    // An inherited clip applies once on restore. It may exclude pixels
    // needed by a blur nested inside an otherwise ordinary layer.
    final empty = left >= right || top >= bottom || (_clip?.isEmpty ?? false);
    if (empty) {
      left = top = 0;
    }
    // Avoid zero-length native allocations on empty clips.
    final buffer = _acquireLayer(
      empty ? 1 : right - left,
      empty ? 1 : bottom - top,
    );
    final frame = _pushFrame();
    frame.transform = _transform;
    frame.clip = _clip;
    frame.hasLayer = true;
    frame.layerParent = _target;
    frame.layerLeft = left;
    frame.layerTop = top;
    frame.layerBlendMode = blendMode;
    frame.layerOpacity = opacity;
    frame.layerColorFilter = colorFilter;
    frame.hasBlur = hasBlur;
    frame.blurSigmaX = blurX;
    frame.blurSigmaY = blurY;
    frame.layerEmpty = empty;
    _target = buffer;
    // Keep subsequent geometry, gradients and local clips in layer pixels.
    if (left != 0 || top != 0) {
      _originX += left;
      _originY += top;
      final m = _transform;
      _transform = Affine2D(m.a, m.b, m.c, m.d, m.tx - left, m.ty - top);
    }
    // Apply the inherited coverage once, when the isolated layer is restored.
    _clip = null;
  }

  @override
  void restore() {
    if (_stackDepth == 0) return;
    final state = _stack[--_stackDepth];
    final savedClip = state.clip;
    if (!identical(_clip, savedClip)) _clip?.release();
    _clip = savedClip;
    _transform = state.transform;
    state.clip = null;
    if (!state.hasLayer) return;
    final source = _target;
    final left = state.layerLeft;
    final top = state.layerTop;
    final blendMode = state.layerBlendMode;
    final opacity = state.layerOpacity;
    final colorFilter = state.layerColorFilter;
    final hasBlur = state.hasBlur;
    final blurX = state.blurSigmaX;
    final blurY = state.blurSigmaY;
    final empty = state.layerEmpty;
    _target = state.layerParent!;
    state.hasLayer = false;
    state.layerParent = null;
    state.layerColorFilter = null;
    _originX -= left;
    _originY -= top;
    try {
      _compositeLayer(
        source,
        left,
        top,
        blendMode,
        opacity,
        colorFilter,
        hasBlur,
        blurX,
        blurY,
        empty,
      );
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
    if (rect.isEmpty) {
      final parent = _clip;
      if (parent != null &&
          (_stackDepth == 0 ||
              !identical(parent, _stack[_stackDepth - 1].clip) ||
              _stack[_stackDepth - 1].hasLayer)) {
        parent.release();
      }
      _clip = _SoftwareClip.rect(0, 0, 0, 0);
      return;
    }
    final m = _transform;
    // Zero-allocation axis-aligned integer rect clip fast path.
    if (m.b == 0.0 && m.c == 0.0) {
      final xA = m.a * rect.left + m.tx;
      final xB = m.a * rect.right + m.tx;
      final yA = m.d * rect.top + m.ty;
      final yB = m.d * rect.bottom + m.ty;
      final lf = xA < xB ? xA : xB;
      final rf = xA < xB ? xB : xA;
      final tf = yA < yB ? yA : yB;
      final bf = yA < yB ? yB : yA;
      final li = lf.round(), ri = rf.round(), ti = tf.round(), bi = bf.round();
      if ((lf - li).abs() < 1e-6 &&
          (rf - ri).abs() < 1e-6 &&
          (tf - ti).abs() < 1e-6 &&
          (bf - bi).abs() < 1e-6) {
        final cx0 = li.clamp(0, _target.width);
        final cy0 = ti.clamp(0, _target.height);
        final cx1 = ri.clamp(0, _target.width);
        final cy1 = bi.clamp(0, _target.height);
        final parent = _clip;
        if (parent == null) {
          // Full-surface clipRect is a complete no-op!
          if (cx0 <= 0 &&
              cy0 <= 0 &&
              cx1 >= _target.width &&
              cy1 >= _target.height) {
            return;
          }
          _clip = _SoftwareClip.rect(cx0, cy0, cx1, cy1);
          return;
        }
        if (parent.isOpaqueRect) {
          final nx0 = math.max(parent.minX, cx0);
          final ny0 = math.max(parent.minY, cy0);
          final nx1 = math.min(parent.maxX, cx1);
          final ny1 = math.min(parent.maxY, cy1);
          if (nx0 == parent.minX &&
              ny0 == parent.minY &&
              nx1 == parent.maxX &&
              ny1 == parent.maxY) {
            return;
          }
          if (_stackDepth == 0 ||
              !identical(parent, _stack[_stackDepth - 1].clip) ||
              _stack[_stackDepth - 1].hasLayer) {
            parent.release();
          }
          _clip = _SoftwareClip.rect(nx0, ny0, nx1, ny1);
          return;
        }
        // If rect completely encloses parent clip bounds, it is a no-op!
        if (cx0 <= parent.minX &&
            cy0 <= parent.minY &&
            cx1 >= parent.maxX &&
            cy1 >= parent.maxY) {
          return;
        }
      }
    }
    _clipOutline(_backend._sink.rectangle(rect, _transform), false);
  }

  @override
  void clipPath(VectorPath path) {
    _checkAlive();
    final outline = _backend._flatten(_asDartPath(path), _transform);
    _clipOutline(outline, path.fillType == FillRule2D.evenOdd);
  }

  void _clipOutline(PolyPath outline, bool evenOdd) {
    final parent = _clip;
    if (parent != null && parent.isEmpty) return;
    final rx0 = parent != null && parent.isOpaqueRect ? parent.minX : 0;
    final ry0 = parent != null && parent.isOpaqueRect ? parent.minY : 0;
    final rx1 = parent != null && parent.isOpaqueRect
        ? parent.maxX
        : _target.width;
    final ry1 = parent != null && parent.isOpaqueRect
        ? parent.maxY
        : _target.height;
    final fill = _backend._fillOutline(
      outline,
      evenOdd ? FillRule2D.evenOdd : FillRule2D.nonZero,
    );
    final spans = RleSpans(initialSpans: 16);
    _backend._rasterize(
      fill.path,
      fill.needsWinding,
      evenOdd,
      spans,
      rx0,
      ry0,
      rx1,
      ry1,
    );
    if (parent != null && !parent.isOpaqueRect) {
      final intersection = RleSpans(initialSpans: 0);
      RleSpans.intersect(parent.spans!, spans, intersection);
      spans.dispose();
      if (_stackDepth == 0 ||
          !identical(parent, _stack[_stackDepth - 1].clip) ||
          _stack[_stackDepth - 1].hasLayer) {
        parent.release();
      }
      _clip = _SoftwareClip.fromSpans(intersection);
    } else {
      if (parent != null &&
          (_stackDepth == 0 ||
              !identical(parent, _stack[_stackDepth - 1].clip) ||
              _stack[_stackDepth - 1].hasLayer)) {
        parent.release();
      }
      _clip = _SoftwareClip.fromSpans(spans);
    }
  }

  @override
  VectorImage? renderOffscreenImage(
    int width,
    int height,
    VectorDraw draw, {
    Object? cacheKey,
  }) {
    if (width <= 0 || height <= 0) return null;
    _checkAlive();
    final surface = _backend._acquireLayer(width, height);
    final savedTarget = _target;
    final savedTransform = _transform;
    final savedClip = _clip;
    final savedOriginX = _originX;
    final savedOriginY = _originY;
    final savedStackLen = _stackDepth;
    try {
      _target = surface;
      _transform = Affine2D.identity;
      _clip = null;
      _originX = 0;
      _originY = 0;
      draw(this);
      while (_stackDepth > savedStackLen) {
        restore();
      }
      return PixelVectorImage.fromSurface(surface);
    } finally {
      while (_stackDepth > savedStackLen) {
        final state = _stack[--_stackDepth];
        if (!identical(_clip, state.clip)) _clip?.release();
        _clip = state.clip;
        state.clip = null;
        if (state.hasLayer) {
          final source = _target;
          _target = state.layerParent!;
          state.hasLayer = false;
          state.layerParent = null;
          state.layerColorFilter = null;
          _releaseLayer(source);
        }
      }
      if (!identical(_clip, savedClip)) _clip?.release();
      _target = savedTarget;
      _transform = savedTransform;
      _clip = savedClip;
      _originX = savedOriginX;
      _originY = savedOriginY;
      _backend._releaseLayer(surface);
    }
  }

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
    _checkAlive();
    final clip = _clip;
    if (clip != null && clip.isEmpty) return;

    final pixelImage = _asPixelImage(image);
    final opacity = paint.color.argb >>> 24;
    if (opacity == 0 &&
        _blendPreservesDstOnZeroSrc(paint.blendMode) &&
        paint.colorFilter == null) {
      return;
    }

    // Clamp src to valid image bounds and adjust dst proportionally so out-of-bounds
    // src edges are clipped rather than stretched across the full dst rect.
    final imgW = pixelImage.width.toDouble();
    final imgH = pixelImage.height.toDouble();
    final sL = src.left.clamp(0.0, imgW);
    final sT = src.top.clamp(0.0, imgH);
    final sR = src.right.clamp(0.0, imgW);
    final sB = src.bottom.clamp(0.0, imgH);
    final sW = sR - sL;
    final sH = sB - sT;
    if (sW <= 0 || sH <= 0) return;
    final Rect2D effDst;
    if (sL != src.left ||
        sT != src.top ||
        sR != src.right ||
        sB != src.bottom) {
      final scaleX = dst.width / src.width;
      final scaleY = dst.height / src.height;
      effDst = Rect2D.fromLTRB(
        dst.left + (sL - src.left) * scaleX,
        dst.top + (sT - src.top) * scaleY,
        dst.left + (sR - src.left) * scaleX,
        dst.top + (sB - src.top) * scaleY,
      );
      if (effDst.isEmpty) return;
    } else {
      effDst = dst;
    }

    final m = _transform;
    final rectClip = clip == null || clip.isOpaqueRect;
    final rx0 = clip?.minX ?? 0;
    final ry0 = clip?.minY ?? 0;
    final rx1 = clip?.maxX ?? _target.width;
    final ry1 = clip?.maxY ?? _target.height;

    if (rectClip && m.b == 0.0 && m.c == 0.0 && m.a > 0.0 && m.d > 0.0) {
      final dL = m.a * effDst.left + m.tx;
      final dT = m.d * effDst.top + m.ty;
      final dW = m.a * effDst.width;
      final dH = m.d * effDst.height;
      final alignedDst =
          dL == dL.roundToDouble() &&
          dT == dT.roundToDouble() &&
          dW == dW.roundToDouble() &&
          dH == dH.roundToDouble();

      // Fast Path 1: Exact 1:1 integer-aligned blit.
      if (alignedDst &&
          dW == sW &&
          dH == sH &&
          sL == sL.roundToDouble() &&
          sT == sT.roundToDouble() &&
          paint.colorFilter == null) {
        final ix = dL.toInt();
        final iy = dT.toInt();
        final iw = dW.toInt();
        final ih = dH.toInt();
        final sx0 = sL.toInt();
        final sy0 = sT.toInt();

        final x0 = math.max(rx0, ix);
        final y0 = math.max(ry0, iy);
        final x1 = math.min(rx1, ix + iw);
        final y1 = math.min(ry1, iy + ih);
        if (x0 >= x1 || y0 >= y1) return;
        final rw = x1 - x0;
        final rh = y1 - y0;
        final srcX = sx0 + (x0 - ix);
        final srcY = sy0 + (y0 - iy);
        final dstStride = _target.rowStride;
        final srcStride = pixelImage.rowStride;

        if (paint.blendMode == BlendMode2D.srcOver &&
            opacity == 255 &&
            pixelImage.isOpaque) {
          final dstPx = _target.buffer.typedList;
          final srcPx = pixelImage.premulBgraPixels;
          for (var row = 0; row < rh; row++) {
            final dOff = (y0 + row) * dstStride + x0;
            final sOff = (srcY + row) * srcStride + srcX;
            dstPx.setRange(dOff, dOff + rw, srcPx, sOff);
          }
          return;
        }

        final nativeMode = _nativeBlendMode(paint.blendMode);
        if (_backend.workspace.preferNative && nativeMode >= 0) {
          final srcBuf = _backend._obtainNativeImage(pixelImage);
          if (srcBuf != null &&
              nativeBlendSubrectAlpha(
                _target.buffer,
                y0 * dstStride + x0,
                dstStride,
                srcBuf,
                srcY * pixelImage.width + srcX,
                pixelImage.width,
                rw,
                rh,
                nativeMode,
                opacity,
              )) {
            return;
          }
        }

        final dstPx = _target.buffer.typedList;
        final srcPx = pixelImage.premulBgraPixels;
        final simpleOver = paint.blendMode == BlendMode2D.srcOver;
        for (var row = 0; row < rh; row++) {
          final dOff = (y0 + row) * dstStride + x0;
          final sOff = (srcY + row) * srcStride + srcX;
          for (var col = 0; col < rw; col++) {
            final raw = srcPx[sOff + col];
            if (simpleOver) {
              if (raw == 0) continue;
              final s = opacity == 255
                  ? raw
                  : SwarBlender.scalePremul255(raw, opacity);
              if (s == 0) continue;
              final sa = s >>> 24;
              dstPx[dOff + col] = sa == 255
                  ? s
                  : SwarBlender.blendSrcOver(s, dstPx[dOff + col]);
            } else {
              final s = opacity == 255
                  ? raw
                  : SwarBlender.scalePremul255(raw, opacity);
              dstPx[dOff + col] = blendVectorPixel(
                s,
                dstPx[dOff + col],
                paint.blendMode,
              );
            }
          }
        }
        return;
      }

      // Fast Path 2: Axis-aligned scaled blit (integer dst bounds or non-AA).
      if ((alignedDst || !paint.isAntiAlias) &&
          paint.filterQuality != FilterQuality2D.high) {
        SoftwareImageSampler.blitAxisAligned(
          dst: _target.buffer.typedList,
          dstStride: _target.rowStride,
          clipX0: rx0,
          clipY0: ry0,
          clipX1: rx1,
          clipY1: ry1,
          image: pixelImage,
          srcLeft: sL,
          srcTop: sT,
          srcWidth: sW,
          srcHeight: sH,
          dstLeft: dL,
          dstTop: dT,
          dstWidth: dW,
          dstHeight: dH,
          filterQuality: paint.filterQuality,
          opacity: opacity,
          mode: paint.blendMode,
          filter: paint.colorFilter,
        );
        return;
      }
    }

    // General Path: Arbitrary affine transform, ClipPath, fractional edge AA,
    // or trilinear filtering via VectorImageShader on the dst rect.
    // Slice integer sub-rects zero-copy so clamp prevents texture bleeding.
    var effectiveImage = pixelImage;
    var subLeft = sL;
    var subTop = sT;
    final isFullRect = sL == 0.0 && sT == 0.0 && sR == imgW && sB == imgH;
    if (!isFullRect) {
      final ix0 = sL.floor();
      final iy0 = sT.floor();
      final ix1 = sR.ceil().clamp(ix0 + 1, pixelImage.width);
      final iy1 = sB.ceil().clamp(iy0 + 1, pixelImage.height);
      final subW = ix1 - ix0;
      final subH = iy1 - iy0;
      if (subW < pixelImage.width || subH < pixelImage.height) {
        final viewStart = iy0 * pixelImage.rowStride + ix0;
        final viewLen = (subH - 1) * pixelImage.rowStride + subW;
        effectiveImage = PixelVectorImage.fromPremultipliedBgra(
          subW,
          subH,
          Uint32List.sublistView(
            pixelImage.premulBgraPixels,
            viewStart,
            viewStart + viewLen,
          ),
          rowStride: pixelImage.rowStride,
          copy: false,
          isOpaque: pixelImage.isOpaque,
        );
        subLeft = sL - ix0;
        subTop = sT - iy0;
      }
    }

    final sx = effDst.width / sW;
    final sy = effDst.height / sH;
    final srcToDst = Affine2D(
      sx,
      0.0,
      0.0,
      sy,
      effDst.left - subLeft * sx,
      effDst.top - subTop * sy,
    );
    final imagePaint = VectorPaint()
      ..color = Color32.fromARGB(opacity, 255, 255, 255)
      ..blendMode = paint.blendMode
      ..colorFilter = paint.colorFilter
      ..isAntiAlias = paint.isAntiAlias
      ..filterQuality = paint.filterQuality
      ..shader = VectorImageShader(
        effectiveImage,
        tileX: TileMode2D.clamp,
        tileY: TileMode2D.clamp,
        filterQuality: paint.filterQuality,
        transform: srcToDst,
      );
    final outline = _backend._sink.rectangle(effDst, _transform);
    _backend._draw(
      _target,
      outline,
      imagePaint,
      FillRule2D.nonZero,
      _transform,
      _clip,
      pathInDeviceSpace: true,
    );
  }

  @override
  void drawRect(Rect2D rect, VectorPaint paint) {
    if (rect.isEmpty) return;
    _checkAlive();
    final fill = paint.style != VectorStyle.stroke;
    final clip = _clip;
    if (clip != null && clip.isEmpty) return;
    if (fill &&
        (clip == null || clip.isOpaqueRect) &&
        paint.colorFilter == null &&
        paint.blendMode == BlendMode2D.srcOver &&
        _fillAlignedRect(rect, paint, clip)) {
      return;
    }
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

  // A pixel-aligned fill has no fractional edge coverage. Round only
  // after confirming exact device integers and preserve path semantics
  // for coordinates beyond the scan converter's fixed-point range.
  bool _fillAlignedRect(Rect2D rect, VectorPaint paint, _SoftwareClip? clip) {
    final shader = paint.shader;
    if (shader != null && shader is! VectorGradient) return false;
    // RLE packs each coordinate into 16 bits. Keep the generic path for
    // larger surfaces and gradients with no exact span representation.
    if (shader != null && (_target.width > 65535 || _target.height > 65535)) {
      return false;
    }
    final m = _transform;
    if (m.b != 0 || m.c != 0) return false;
    final x0 = m.a * rect.left + m.tx, x1 = m.a * rect.right + m.tx;
    final y0 = m.d * rect.top + m.ty, y1 = m.d * rect.bottom + m.ty;
    if (!_exactPixel(x0) ||
        !_exactPixel(x1) ||
        !_exactPixel(y0) ||
        !_exactPixel(y1)) {
      return false;
    }
    final left = math.max(clip?.minX ?? 0, math.min(x0, x1).toInt());
    final top = math.max(clip?.minY ?? 0, math.min(y0, y1).toInt());
    final right = math.min(
      clip?.maxX ?? _target.width,
      math.max(x0, x1).toInt(),
    );
    final bottom = math.min(
      clip?.maxY ?? _target.height,
      math.max(y0, y1).toInt(),
    );
    if (left >= right || top >= bottom) return true;
    if (shader is VectorGradient) {
      final inverse =
          (shader.transform == null ? m : m * shader.transform!).inverse;
      if (inverse == null) return true;
      final sampler = SoftwareGradientSampler(shader);
      if (!sampler.supportsSpans && !sampler.supportsFocalSpans) return false;
      final opacity = paint.color.argb >>> 24;
      if (opacity == 0) return true;
      final spans = _backend._spans..clear();
      for (var y = top; y < bottom; y++) {
        spans.addSpan(y, left, right - left, 256);
      }
      _backend._fillGradient(_target, spans, sampler, inverse, opacity);
      return true;
    }
    final src = premultiplyColor(paint.color);
    if (src == 0) return true;
    final pixels = _target.buffer;
    final stride = _target.rowStride;
    final offset = top * stride + left;
    final w = right - left, h = bottom - top;
    if (!_backend.workspace.preferNative ||
        !simdFillRect(pixels, offset, stride, w, h, src)) {
      SwarBlender.fillSolidRect(
        pixels.typedList,
        offset,
        stride,
        w,
        h,
        src,
        dst4: pixels.simdView,
        dst64: pixels.wordView,
      );
    }
    return true;
  }

  static bool _exactPixel(double v) =>
      v.abs() <= 1048576 && v == v.truncateToDouble();

  @override
  void drawRoundedRect(
    Rect2D rect,
    double radius,
    VectorPaint paint, {
    double? radiusY,
  }) {
    if (rect.isEmpty ||
        !rect.left.isFinite ||
        !rect.top.isFinite ||
        !rect.right.isFinite ||
        !rect.bottom.isFinite) {
      return;
    }
    final ryIn = radiusY ?? radius;
    if (!(radius > 0) && !(ryIn > 0)) {
      drawRect(rect, paint);
      return;
    }
    final rx = radius.isFinite ? radius.clamp(0.0, rect.width * .5) : 0.0;
    final ry = ryIn.isFinite ? ryIn.clamp(0.0, rect.height * .5) : 0.0;
    if (rx == 0.0 || ry == 0.0) {
      drawRect(rect, paint);
      return;
    }
    final l = rect.left, t = rect.top, b = rect.bottom, x = rect.right;
    const quarter = math.pi / 2;
    final path = DartVectorPath()
      ..arcTo(
        Rect2D.fromLTWH(x - 2 * rx, t, 2 * rx, 2 * ry),
        -quarter,
        quarter,
        true,
      )
      ..arcTo(
        Rect2D.fromLTWH(x - 2 * rx, b - 2 * ry, 2 * rx, 2 * ry),
        0,
        quarter,
        false,
      )
      ..arcTo(
        Rect2D.fromLTWH(l, b - 2 * ry, 2 * rx, 2 * ry),
        quarter,
        quarter,
        false,
      )
      ..arcTo(Rect2D.fromLTWH(l, t, 2 * rx, 2 * ry), math.pi, quarter, false)
      ..close();
    drawBezierPath(path, paint);
  }

  @override
  void drawBezierPath(VectorPath path, VectorPaint paint) {
    _checkAlive();
    if (_clip != null && _clip!.isEmpty) return;
    final dartPath = _asDartPath(path);
    final m = _transform;
    final isIdentity =
        identical(m, Affine2D.identity) ||
        (m.a == 1.0 &&
            m.b == 0.0 &&
            m.c == 0.0 &&
            m.d == 1.0 &&
            m.tx == 0.0 &&
            m.ty == 0.0);
    if (paint.style == VectorStyle.stroke) {
      final double scale;
      if (isIdentity) {
        scale = 1.0;
      } else {
        final a = m.a, b = m.b, c = m.c, d = m.d;
        scale = math.sqrt(a * a + b * b + c * c + d * d);
      }
      final tol = _quantizedTol(0.15, scale);
      final outline = dartPath.flattenCached(tolerance: tol);
      _backend._draw(
        _target,
        outline,
        paint,
        path.fillType,
        isIdentity ? Affine2D.identity : m,
        _clip,
        pathInDeviceSpace: false,
      );
      return;
    }
    if (isIdentity) {
      final outline = dartPath.flattenCached(tolerance: 0.15);
      _backend._draw(
        _target,
        outline,
        paint,
        path.fillType,
        Affine2D.identity,
        _clip,
        cacheFill: true,
        pathInDeviceSpace: true,
      );
      return;
    }
    final a = m.a, b = m.b, c = m.c, d = m.d;
    final scale = math.max(math.sqrt(a * a + b * b), math.sqrt(c * c + d * d));
    if (_canCacheFill(m, scale)) {
      final tol = _quantizedTol(0.15, scale);
      final outline = dartPath.flattenCached(tolerance: tol);
      _backend._draw(
        _target,
        outline,
        paint,
        path.fillType,
        m,
        _clip,
        cacheFill: true,
        pathInDeviceSpace: false,
      );
      return;
    }
    final outline = _backend._flatten(dartPath, m);
    _backend._draw(
      _target,
      outline,
      paint,
      path.fillType,
      m,
      _clip,
      pathInDeviceSpace: true,
    );
  }

  @override
  void drawBezierPathRun(
    List<VectorPath> paths,
    List<VectorPaint> paints,
    int start,
    int count,
  ) {
    _checkAlive();
    final clip = _clip;
    if (clip != null && clip.isEmpty) return;
    final m = _transform;
    final isIdentity =
        identical(m, Affine2D.identity) ||
        (m.a == 1.0 &&
            m.b == 0.0 &&
            m.c == 0.0 &&
            m.d == 1.0 &&
            m.tx == 0.0 &&
            m.ty == 0.0);
    final double fillScale;
    final double strokeScale;
    if (isIdentity) {
      fillScale = 1.0;
      strokeScale = 1.0;
    } else {
      final a = m.a, b = m.b, c = m.c, d = m.d;
      fillScale = math.max(math.sqrt(a * a + b * b), math.sqrt(c * c + d * d));
      strokeScale = math.sqrt(a * a + b * b + c * c + d * d);
    }
    final fillTol = _quantizedTol(0.15, fillScale);
    final strokeTol = _quantizedTol(0.15, strokeScale);
    final canCacheFill = isIdentity || _canCacheFill(m, fillScale);
    final effectiveM = isIdentity ? Affine2D.identity : m;
    final target = _target;
    final backend = _backend;
    final end = start + count;
    for (var i = start; i < end; i++) {
      final dartPath = _asDartPath(paths[i]);
      final paint = paints[i];
      if (paint.style == VectorStyle.stroke) {
        final outline = dartPath.flattenCached(tolerance: strokeTol);
        backend._draw(
          target,
          outline,
          paint,
          dartPath.fillType,
          effectiveM,
          clip,
          pathInDeviceSpace: false,
        );
      } else if (canCacheFill) {
        final outline = dartPath.flattenCached(tolerance: fillTol);
        backend._draw(
          target,
          outline,
          paint,
          dartPath.fillType,
          effectiveM,
          clip,
          cacheFill: true,
          pathInDeviceSpace: isIdentity,
        );
      } else {
        final outline = backend._flatten(dartPath, m);
        backend._draw(
          target,
          outline,
          paint,
          dartPath.fillType,
          m,
          clip,
          pathInDeviceSpace: true,
        );
      }
    }
  }

  // Cached vertices are Float32. If a large translation cancels large
  // local coordinates, round only after mapping into the viewport. At
  // 2^15 the float spacing already reaches one raster subpixel (1/256).
  static bool _canCacheFill(Affine2D m, double scale) =>
      scale > 0 && scale <= 16 && m.tx.abs() < 32768 && m.ty.abs() < 32768;

  static double _quantizedTol(double baseTol, double scale) {
    if (scale <= 1.0) return baseTol;
    if (scale <= 2.0) return baseTol * 0.5;
    if (scale <= 4.0) return baseTol * 0.25;
    if (scale <= 8.0) return baseTol * 0.125;
    return baseTol / scale;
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
    while (_stackDepth > 0) {
      final state = _stack[--_stackDepth];
      if (!identical(_clip, state.clip)) _clip?.release();
      _clip = state.clip;
      state.clip = null;
      if (state.hasLayer) {
        _backend._releaseLayer(_target);
        _target = state.layerParent!;
        state.hasLayer = false;
        state.layerParent = null;
        state.layerColorFilter = null;
      }
    }
    _stack.clear();
    _clip?.release();
    _clip = null;
  }

  void _layerRegionInto(
    Rect2D? bounds,
    bool hasBlur,
    double blurX,
    double blurY,
    Int32List out,
  ) {
    final width = _target.width, height = _target.height;
    if (!hasBlur && bounds == null) {
      out[0] = 0;
      out[1] = 0;
      out[2] = width;
      out[3] = height;
      return;
    }
    final rx = !hasBlur ? 0 : blurRadius(blurX, _rootWidth);
    final ry = !hasBlur ? 0 : blurRadius(blurY, _rootHeight);
    // A nested blur may read outside its cropped parent. Allow one kernel
    // radius on each side, but never sample beyond the original surface.
    final x0 = -math.min(rx, _originX), y0 = -math.min(ry, _originY);
    final x1 = math.min(width + rx, _rootWidth - _originX);
    final y1 = math.min(height + ry, _rootHeight - _originY);
    if (bounds == null) {
      out[0] = x0;
      out[1] = y0;
      out[2] = x1;
      out[3] = y1;
      return;
    }
    if (bounds.isEmpty) {
      out[0] = 0;
      out[1] = 0;
      out[2] = 0;
      out[3] = 0;
      return;
    }
    final m = _transform;
    final ma = m.a, mb = m.b, mc = m.c, md = m.d, mtx = m.tx, mty = m.ty;
    final bl = bounds.left,
        bt = bounds.top,
        br = bounds.right,
        bb = bounds.bottom;
    final ax = ma * bl + mc * bt + mtx, ay = mb * bl + md * bt + mty;
    final bx = ma * br + mc * bt + mtx, by = mb * br + md * bt + mty;
    final cx = ma * bl + mc * bb + mtx, cy = mb * bl + md * bb + mty;
    final dx = ma * br + mc * bb + mtx, dy = mb * br + md * bb + mty;
    final left = math.min(math.min(ax, bx), math.min(cx, dx));
    final top = math.min(math.min(ay, by), math.min(cy, dy));
    final right = math.max(math.max(ax, bx), math.max(cx, dx));
    final bottom = math.max(math.max(ay, by), math.max(cy, dy));
    if (!(left < x1 &&
        top < y1 &&
        right > x0 &&
        bottom > y0 &&
        left < right &&
        top < bottom)) {
      out[0] = 0;
      out[1] = 0;
      out[2] = 0;
      out[3] = 0;
      return;
    }
    // Reserve the blur output halo around the transformed input bounds.
    out[0] = (left - rx).clamp(x0, x1).floor();
    out[1] = (top - ry).clamp(y0, y1).floor();
    out[2] = (right + rx).clamp(x0, x1).ceil();
    out[3] = (bottom + ry).clamp(y0, y1).ceil();
  }

  void _compositeLayer(
    PixelBufferSurface source,
    int layerLeft,
    int layerTop,
    BlendMode2D mode,
    int opacity,
    VectorColorFilter? filter,
    bool hasBlur,
    double blurX,
    double blurY,
    bool empty,
  ) {
    if (empty) return;
    var x0 = math.max(0, layerLeft);
    var y0 = math.max(0, layerTop);
    var x1 = math.min(_target.width, layerLeft + source.width);
    var y1 = math.min(_target.height, layerTop + source.height);
    if (hasBlur) {
      if (!blurSurfaceInto(
        source,
        blurX,
        blurY,
        _rootWidth,
        _rootHeight,
        _scratchFn,
        _regionOut,
        preferNative: _backend.workspace.preferNative,
        weightScratch: _blurWeights,
      )) {
        return;
      }
      x0 = math.max(0, layerLeft + _regionOut[0]);
      y0 = math.max(0, layerTop + _regionOut[1]);
      x1 = math.min(_target.width, layerLeft + _regionOut[2]);
      y1 = math.min(_target.height, layerTop + _regionOut[3]);
    }
    if (x0 >= x1 || y0 >= y1) return;
    final src = source.buffer.typedList;
    final dst = _target.buffer.typedList;
    final srcStride = source.rowStride;
    final dstStride = _target.rowStride;
    final clipObj = _clip;
    // If the active clip is an opaque integer rect (e.g. viewport clip or
    // filterRegion clipRect), clamping (x0, y0, x1, y1) is mathematically
    // identical to clipping AND keeps us on the C11/NEON unclipped fast path!
    final RleSpans? clip;
    if (clipObj == null) {
      clip = null;
    } else if (clipObj.isOpaqueRect) {
      x0 = math.max(x0, clipObj.minX);
      y0 = math.max(y0, clipObj.minY);
      x1 = math.min(x1, clipObj.maxX);
      y1 = math.min(y1, clipObj.maxY);
      if (x0 >= x1 || y0 >= y1) return;
      clip = null;
    } else {
      if (clipObj.isEmpty) return;
      clip = clipObj.spans;
    }

    // Fast path for unclipped or opaque-rect-clipped layers (99% of SVG
    // filters, masks, and opacity/blend groups).
    if (clip == null) {
      final rw = x1 - x0;
      final rh = y1 - y0;
      final dstOff = y0 * dstStride + x0;
      final srcOff = (y0 - layerTop) * srcStride + (x0 - layerLeft);
      final preferNative = _backend.workspace.preferNative;

      if (filter == null) {
        if (opacity == 0 && _blendPreservesDstOnZeroSrc(mode)) return;
        // Native C11 / ARM64 NEON compositor for srcOver and PDF blend modes.
        final nativeMode = _nativeBlendMode(mode);
        if (nativeMode >= 0 &&
            preferNative &&
            nativeBlendSubrectAlpha(
              _target.buffer,
              dstOff,
              dstStride,
              source.buffer,
              srcOff,
              srcStride,
              rw,
              rh,
              nativeMode,
              opacity,
            )) {
          return;
        }
      }
      if (filter == null && opacity == 255) {
        if (preferNative) {
          final matteOp = switch (mode) {
            BlendMode2D.dstIn => 0,
            BlendMode2D.dstOut => 1,
            BlendMode2D.srcIn => 2,
            _ => -1,
          };
          if (matteOp >= 0 &&
              nativeMatteComposite(
                _target.buffer,
                dstOff,
                dstStride,
                source.buffer,
                srcOff,
                srcStride,
                rw,
                rh,
                matteOp,
              )) {
            return;
          }
        }
        if (mode == BlendMode2D.srcOver) {
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final s = src[sRow + x];
              if (s == 0) continue;
              final i = dRow + x;
              dst[i] = (s >>> 24) == 255
                  ? s
                  : SwarBlender.blendSrcOver(s, dst[i]);
            }
          }
          return;
        }
        if (mode == BlendMode2D.dstIn) {
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final sa = src[sRow + x] >>> 24;
              if (sa == 255) continue;
              final i = dRow + x;
              dst[i] = sa == 0 ? 0 : SwarBlender.scalePremul255(dst[i], sa);
            }
          }
          return;
        }
        if (mode == BlendMode2D.dstOut) {
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final sa = src[sRow + x] >>> 24;
              if (sa == 0) continue;
              final i = dRow + x;
              dst[i] = sa == 255
                  ? 0
                  : SwarBlender.scalePremul255(dst[i], 255 - sa);
            }
          }
          return;
        }
        if (mode == BlendMode2D.srcIn) {
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final i = dRow + x;
              final da = dst[i] >>> 24;
              if (da == 0) {
                dst[i] = 0;
                continue;
              }
              final s = src[sRow + x];
              dst[i] = s == 0
                  ? 0
                  : (da == 255 ? s : SwarBlender.scalePremul255(s, da));
            }
          }
          return;
        }
      } else if (filter is VectorModeFilter &&
          filter.mode == BlendMode2D.srcIn &&
          mode == BlendMode2D.srcOver &&
          opacity == 255 &&
          preferNative &&
          nativeMatteComposite(
            _target.buffer,
            dstOff,
            dstStride,
            source.buffer,
            srcOff,
            srcStride,
            rw,
            rh,
            8,
            paramPremul: premultiplyColor(filter.color),
          )) {
        return;
      } else if (filter is VectorMatrixFilter) {
        final m = filter.matrix;
        final rgbZero =
            m[0] == 0.0 &&
            m[1] == 0.0 &&
            m[2] == 0.0 &&
            m[3] == 0.0 &&
            m[4] == 0.0 &&
            m[5] == 0.0 &&
            m[6] == 0.0 &&
            m[7] == 0.0 &&
            m[8] == 0.0 &&
            m[9] == 0.0 &&
            m[10] == 0.0 &&
            m[11] == 0.0 &&
            m[12] == 0.0 &&
            m[13] == 0.0 &&
            m[14] == 0.0;
        // Fast path 1: SourceAlpha extraction (r=g=b=0, a=a).
        if (rgbZero &&
            m[15] == 0.0 &&
            m[16] == 0.0 &&
            m[17] == 0.0 &&
            m[18] == 1.0 &&
            m[19] == 0.0 &&
            opacity == 255) {
          if (mode == BlendMode2D.srcOver) {
            if (preferNative &&
                nativeMatteComposite(
                  _target.buffer,
                  dstOff,
                  dstStride,
                  source.buffer,
                  srcOff,
                  srcStride,
                  rw,
                  rh,
                  7,
                )) {
              return;
            }
            for (var y = y0; y < y1; y++) {
              final sRow = (y - layerTop) * srcStride - layerLeft;
              final dRow = y * dstStride;
              for (var x = x0; x < x1; x++) {
                final s = src[sRow + x] & 0xFF000000;
                if (s == 0) continue;
                final i = dRow + x;
                dst[i] = s == 0xFF000000
                    ? s
                    : SwarBlender.blendSrcOver(s, dst[i]);
              }
            }
            return;
          }
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final i = dRow + x;
              dst[i] = blendVectorPixel(
                src[sRow + x] & 0xFF000000,
                dst[i],
                mode,
              );
            }
          }
          return;
        }
        // Fast path 2: Luminance-to-alpha matte (BT.709 SVG or BT.601 Lottie).
        if (rgbZero && m[18] == 0.0 && m[19] == 0.0 && opacity == 255) {
          final lr = m[15], lg = m[16], lb = m[17];
          if (preferNative &&
              (mode == BlendMode2D.dstIn || mode == BlendMode2D.dstOut)) {
            final isBt709 =
                (lr - 0.2126).abs() < 1e-3 &&
                (lg - 0.7152).abs() < 1e-3 &&
                (lb - 0.0722).abs() < 1e-3;
            final isBt601 =
                (lr - 0.299).abs() < 1e-3 &&
                (lg - 0.587).abs() < 1e-3 &&
                (lb - 0.114).abs() < 1e-3;
            if (isBt709 || isBt601) {
              final op = isBt709
                  ? (mode == BlendMode2D.dstIn ? 3 : 4)
                  : (mode == BlendMode2D.dstIn ? 5 : 6);
              if (nativeMatteComposite(
                _target.buffer,
                dstOff,
                dstStride,
                source.buffer,
                srcOff,
                srcStride,
                rw,
                rh,
                op,
              )) {
                return;
              }
            }
          }
          for (var y = y0; y < y1; y++) {
            final sRow = (y - layerTop) * srcStride - layerLeft;
            final dRow = y * dstStride;
            for (var x = x0; x < x1; x++) {
              final s = src[sRow + x];
              final i = dRow + x;
              final int outA;
              final a = s >>> 24;
              if (a == 0 || (s & 0x00FFFFFF) == 0) {
                outA = 0;
              } else if (a == 255) {
                final v =
                    ((s >>> 16) & 255) * lr +
                    ((s >>> 8) & 255) * lg +
                    (s & 255) * lb;
                outA = v.isNaN || v <= 0.0 ? 0 : (v >= 255.0 ? 255 : v.round());
              } else {
                final inv = 255.0 / a;
                final rp = ((s >>> 16) & 255) * inv;
                final gp = ((s >>> 8) & 255) * inv;
                final bp = (s & 255) * inv;
                final v =
                    (rp < 255.0 ? rp : 255.0) * lr +
                    (gp < 255.0 ? gp : 255.0) * lg +
                    (bp < 255.0 ? bp : 255.0) * lb;
                outA = v.isNaN || v <= 0.0 ? 0 : (v >= 255.0 ? 255 : v.round());
              }
              if (mode == BlendMode2D.dstIn) {
                if (outA == 0) {
                  dst[i] = 0;
                } else if (outA != 255) {
                  dst[i] = SwarBlender.scalePremul255(dst[i], outA);
                }
              } else if (mode == BlendMode2D.dstOut) {
                if (outA == 255) {
                  dst[i] = 0;
                } else if (outA != 0) {
                  dst[i] = SwarBlender.scalePremul255(dst[i], 255 - outA);
                }
              } else {
                dst[i] = blendVectorPixel(outA << 24, dst[i], mode);
              }
            }
          }
          return;
        }
      }
      // General unclipped full-coverage fallback (zero closure allocation).
      final modeColorPremul = filter is VectorModeFilter
          ? premultiplyColor(filter.color)
          : 0;
      final skipZero = filter == null && _blendPreservesDstOnZeroSrc(mode);
      for (var y = y0; y < y1; y++) {
        final sRow = (y - layerTop) * srcStride - layerLeft;
        final dRow = y * dstStride;
        for (var x = x0; x < x1; x++) {
          final raw = src[sRow + x];
          if (raw == 0 && skipZero) continue;
          final i = dRow + x;
          final filtered = filter == null
              ? raw
              : (filter is VectorModeFilter
                    ? blendVectorPixel(modeColorPremul, raw, filter.mode)
                    : filterVectorPixel(raw, filter));
          final pixel = opacity == 255
              ? filtered
              : SwarBlender.scalePremul255(filtered, opacity);
          dst[i] = blendVectorPixel(pixel, dst[i], mode);
        }
      }
      return;
    }

    // Clipped layer fallback.
    final modeColorPremul = filter is VectorModeFilter
        ? premultiplyColor(filter.color)
        : 0;
    final skipZero = filter == null && _blendPreservesDstOnZeroSrc(mode);
    final words = clip.data;
    for (var idx = 0; idx < clip.spanCount * 2; idx += 2) {
      final xy = words[idx], run = words[idx + 1];
      final y = (xy >>> 16) & 65535, sx = xy & 65535;
      if (y < y0) continue;
      if (y >= y1) break;
      final left = math.max(x0, sx);
      final right = math.min(x1, sx + (run >>> 8));
      final coverage = (run & 255) + 1;
      final sRow = (y - layerTop) * srcStride - layerLeft;
      final dRow = y * dstStride;
      for (var x = left; x < right; x++) {
        final raw = src[sRow + x];
        if (raw == 0 && skipZero) continue;
        final i = dRow + x;
        final filtered = filter == null
            ? raw
            : (filter is VectorModeFilter
                  ? blendVectorPixel(modeColorPremul, raw, filter.mode)
                  : filterVectorPixel(raw, filter));
        final pixel = opacity == 255
            ? filtered
            : SwarBlender.scalePremul255(filtered, opacity);
        dst[i] = blendCovered(pixel, dst[i], mode, coverage);
      }
    }
  }
}

@pragma('vm:prefer-inline')
bool _blendPreservesDstOnZeroSrc(BlendMode2D mode) {
  if (mode == BlendMode2D.srcOver ||
      mode == BlendMode2D.dst ||
      mode == BlendMode2D.dstOver ||
      mode == BlendMode2D.dstOut ||
      mode == BlendMode2D.xor) {
    return true;
  }
  return mode.index >= BlendMode2D.multiply.index &&
      mode.index <= BlendMode2D.plus.index;
}

@pragma('vm:prefer-inline')
int _nativeBlendMode(BlendMode2D mode) {
  if (mode == BlendMode2D.srcOver) return 0;
  if (mode.index >= BlendMode2D.multiply.index &&
      mode.index <= BlendMode2D.plus.index) {
    return mode.index - BlendMode2D.multiply.index + 1;
  }
  return -1;
}

DartVectorPath _asDartPath(VectorPath path) {
  if (path is DartVectorPath) return path;
  throw ArgumentError.value(
    path,
    'path',
    'Use a DartVectorPath for a software canvas',
  );
}

PixelVectorImage _asPixelImage(VectorImage image) {
  if (image is PixelVectorImage) return image;
  final pixels = image.premulBgraPixels;
  if (pixels != null) {
    return PixelVectorImage.fromPremultipliedBgra(
      image.width,
      image.height,
      pixels,
      rowStride: image.rowStride,
      copy: false,
      isOpaque: image.isOpaque,
      imageId: image.imageId,
    );
  }
  throw ArgumentError.value(
    image,
    'image',
    'SoftwareVectorBackend requires a CPU-backed PixelVectorImage '
        '(convert GPU images via toPixelVectorImage() first)',
  );
}

final class _SoftwareClip {
  _SoftwareClip.rect(this.minX, this.minY, this.maxX, this.maxY)
    : spans = null,
      isOpaqueRect = true,
      isEmpty = minX >= maxX || minY >= maxY,
      inX0 = minX,
      inY0 = minY,
      inX1 = maxX,
      inY1 = maxY;

  factory _SoftwareClip.fromSpans(RleSpans spans) {
    if (spans.spanCount == 0) {
      spans.dispose();
      return _SoftwareClip.rect(0, 0, 0, 0);
    }
    final minX = spans.minX, minY = spans.minY;
    final maxX = spans.maxX, maxY = spans.maxY;
    final words = spans.data;
    final count = spans.spanCount;

    // Check if spans form an exact contiguous opaque rectangle.
    if (count == maxY - minY) {
      final expectedRun = ((maxX - minX) << 8) | 255;
      var exactRect = true;
      for (var i = 0; i < count; i++) {
        final xy = ((minY + i) << 16) | minX;
        if (words[i * 2] != xy.toSigned(32) ||
            words[i * 2 + 1] != expectedRun) {
          exactRect = false;
          break;
        }
      }
      if (exactRect) {
        spans.dispose();
        return _SoftwareClip.rect(minX, minY, maxX, maxY);
      }
    }

    // For non-rect clips (e.g. rounded-rect map frames, circles, avatars),
    // compute an inscribed fully-opaque interior rectangle `(inX0..inX1, inY0..inY1)`
    // so shapes strictly inside the interior bypass RLE intersection and run
    // directly on fused `fl_dense_sweep_solid_direct`!
    // Heuristic: take the widest contiguous full-coverage (cov == 255) span at
    // the vertical midpoint, shrink slightly to maximize area by expanding up/down
    // across consecutive rows that contain a cov==255 span covering [rx0, rx1].
    final midY = (minY + maxY) >> 1;
    var bestX0 = 0, bestX1 = 0, bestY0 = 0, bestY1 = 0;
    var bestArea = 0;
    // Record the single widest opaque span per row in [minY, maxY).
    final rowH = maxY - minY;
    if (rowH > 0 && rowH <= 4096) {
      final rowL = Int32List(rowH);
      final rowR = Int32List(rowH);
      for (var i = 0; i < count * 2; i += 2) {
        final run = words[i + 1];
        if ((run & 255) != 255) continue;
        final xy = words[i];
        final y = (xy >>> 16) & 65535;
        final ry = y - minY;
        if (ry < 0 || ry >= rowH) continue;
        final x0 = xy & 65535;
        final x1 = x0 + (run >>> 8);
        if (x1 - x0 > rowR[ry] - rowL[ry]) {
          rowL[ry] = x0;
          rowR[ry] = x1;
        }
      }
      // Expand outward from midY maintaining intersection of [rowL, rowR].
      final m = midY - minY;
      if (m >= 0 && m < rowH && rowR[m] > rowL[m]) {
        var curL = rowL[m], curR = rowR[m];
        var up = m, down = m;
        // Try both full-width expansion (rounded rects) and progressive shrink (circles).
        while (true) {
          final area = (curR - curL) * (down - up + 1);
          if (area > bestArea) {
            bestArea = area;
            bestX0 = curL;
            bestX1 = curR;
            bestY0 = minY + up;
            bestY1 = minY + down + 1;
          }
          final canUp = up > 0 && rowR[up - 1] > rowL[up - 1];
          final canDown = down + 1 < rowH && rowR[down + 1] > rowL[down + 1];
          if (!canUp && !canDown) break;
          // Prefer whichever side preserves more width.
          final upW = canUp
              ? (math.min(curR, rowR[up - 1]) - math.max(curL, rowL[up - 1]))
              : -1;
          final dnW = canDown
              ? (math.min(curR, rowR[down + 1]) -
                    math.max(curL, rowL[down + 1]))
              : -1;
          if (upW <= 0 && dnW <= 0) break;
          if (upW >= dnW) {
            up--;
            if (rowL[up] > curL) curL = rowL[up];
            if (rowR[up] < curR) curR = rowR[up];
          } else {
            down++;
            if (rowL[down] > curL) curL = rowL[down];
            if (rowR[down] < curR) curR = rowR[down];
          }
        }
      }
    }
    return _SoftwareClip._spans(
      spans,
      minX,
      minY,
      maxX,
      maxY,
      bestX0,
      bestY0,
      bestX1,
      bestY1,
    );
  }

  _SoftwareClip._spans(
    this.spans,
    this.minX,
    this.minY,
    this.maxX,
    this.maxY,
    this.inX0,
    this.inY0,
    this.inX1,
    this.inY1,
  ) : isOpaqueRect = false,
      isEmpty = false;

  final RleSpans? spans;
  final bool isOpaqueRect;
  final bool isEmpty;
  final int minX, minY, maxX, maxY;
  final int inX0, inY0, inX1, inY1;

  bool get hasInnerOpaqueRect => inX1 > inX0 && inY1 > inY0;

  void release() => spans?.dispose();
}

final class _SavedCanvas {
  Affine2D transform = Affine2D.identity;
  _SoftwareClip? clip;
  bool hasLayer = false;
  PixelBufferSurface? layerParent;
  int layerLeft = 0, layerTop = 0;
  BlendMode2D layerBlendMode = BlendMode2D.srcOver;
  int layerOpacity = 255;
  VectorColorFilter? layerColorFilter;
  bool hasBlur = false;
  double blurSigmaX = 0.0, blurSigmaY = 0.0;
  bool layerEmpty = false;
}
