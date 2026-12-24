part of 'raster_core.dart';

void _recordStyleDrawn(
  RasterProfiler profiler,
  _Style style,
  double frame,
  int alpha,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int bx0,
  int by0,
  int bx1,
  int by1, {
  required bool isOpaqueSolid,
  required int solidColor,
  required int blendMode,
  required bool hasClipMask,
}) {
  if (profiler.analyzeStructure) {
    _classifyPrimitives(profiler, style, ma, mb, mc, md);
  }
  final paintSig = !profiler.analyzeTemporal
      ? 0
      : style.gradient == null
      ? _stylePremul(style, frame, alpha)
      : (identityHashCode(style.gradient) ^ alpha);
  profiler.recordDraw(
    style,
    paintSig,
    alpha,
    ma,
    mb,
    mc,
    md,
    mtx,
    mty,
    dst,
    dstOriginX,
    dstOriginY,
    dstStride,
    bx0,
    by0,
    bx1,
    by1,
    isOpaqueSolid: isOpaqueSolid,
    solidColor: solidColor,
    blendMode: blendMode,
    hasClipMask: hasClipMask,
    stroke: style.stroke,
    dashed: style.dash != null,
    isStaticGeometry: style.hasStaticCoverage,
  );
}

void _classifyPrimitives(
  RasterProfiler profiler,
  _Style style,
  double ma,
  double mb,
  double mc,
  double md,
) {
  final isAxisAligned = mb.abs() < 1e-6 && mc.abs() < 1e-6;
  void visit(_PathSource src) {
    var cur = src;
    while (cur is _Shape) {
      cur = cur.content;
    }
    if (cur is _OffsetPathGeometry) {
      visit(cur.input);
    } else if (cur is _RoundedGeometry) {
      visit(cur.input);
    } else if (cur is _BezierGeometry) {
      profiler.primBezier++;
    } else if (cur is _Primitive) {
      if (cur.ellipse) {
        profiler.primEllipse++;
      } else if (isAxisAligned) {
        profiler.primRectAxisAligned++;
      } else {
        profiler.primRectRotated++;
      }
    } else if (cur is _PolyStarGeometry) {
      profiler.primPolyStar++;
    } else if (cur is _TrimPart) {
      profiler.primTrim++;
    } else if (cur is _MergePathSource) {
      for (final child in cur.sources) {
        visit(child);
      }
    }
  }

  for (final s in style.sources) {
    visit(s);
  }
}
