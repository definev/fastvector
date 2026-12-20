import 'dart:typed_data';

bool get isSimdSupported => false;
Future<void> ensureSimdReady({bool enableOnDartWasm = false}) async {}
({int calls, int copiedBytes}) readNativeKernelTelemetry() =>
    (calls: 0, copiedBytes: 0);

final class NativeSpansBuffer {
  NativeSpansBuffer(int count) : typedList = Int32List(count);
  Int32List typedList;
  void reallocate(int newCount, int copyCount) {
    final next = Int32List(newCount)..setRange(0, copyCount, typedList);
    typedList = next;
  }

  void dispose() {}
}

final class NativePixelBuffer {
  NativePixelBuffer(int count) : typedList = Uint32List(count);
  NativePixelBuffer._view(this.typedList);

  /// Borrowing a native address requires the FFI backend.
  factory NativePixelBuffer.borrowed(Object address, int count) =>
      throw UnsupportedError('Borrowed pixels require dart:ffi');
  Uint32List typedList;
  Int32x4List? _simdView;
  Uint64List? _wordView;

  Int32x4List? get simdView {
    final cached = _simdView;
    if (cached != null) return cached;
    if ((typedList.offsetInBytes & 15) != 0) return null;
    return _simdView = Int32x4List.view(
      typedList.buffer,
      typedList.offsetInBytes,
      typedList.length >>> 2,
    );
  }

  Uint64List? get wordView {
    final cached = _wordView;
    if (cached != null) return cached;
    if ((typedList.offsetInBytes & 7) != 0) return null;
    return _wordView = Uint64List.view(
      typedList.buffer,
      typedList.offsetInBytes,
      typedList.length >>> 1,
    );
  }

  /// Raw native memory address of the backing off-heap buffer, or 0 if Dart heap.
  int get rawAddress => 0;

  NativePixelBuffer slice(int start, int count) => NativePixelBuffer._view(
    Uint32List.sublistView(typedList, start, start + count),
  );
  void reallocate(int newCount, int copyCount) {
    _simdView = null;
    _wordView = null;
    final next = Uint32List(newCount)..setRange(0, copyCount, typedList);
    typedList = next;
  }

  void dispose() {
    _simdView = null;
    _wordView = null;
  }
}

const int _zeroChunkPixels = 16384;
final Uint32List _zeroU32 = Uint32List(_zeroChunkPixels);

void simdClearPixels(NativePixelBuffer dst, int count) {
  if (count <= 0) return;
  final target = dst.typedList;
  if (count <= _zeroChunkPixels) {
    target.setRange(0, count, _zeroU32);
    return;
  }
  var offset = 0;
  while (offset < count) {
    final end = offset + _zeroChunkPixels;
    target.setRange(offset, end < count ? end : count, _zeroU32);
    offset = end;
  }
}

bool simdFillRect(
  NativePixelBuffer dst,
  int offset,
  int stride,
  int width,
  int height,
  int color,
) => false;

bool simdFillSolidSpans(
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int stride,
  NativeSpansBuffer spans,
  int spanCount,
  int srcPremul,
) => false;

bool nativeBlendRect(
  NativePixelBuffer dst,
  int offset,
  int stride,
  NativePixelBuffer src,
  int width,
  int height,
  int mode,
) => false;

bool nativeBlendRectAlpha(
  NativePixelBuffer dst,
  int offset,
  int stride,
  NativePixelBuffer src,
  int width,
  int height,
  int mode,
  int alpha255,
) => false;

bool nativeBlendSubrectAlpha(
  NativePixelBuffer dst,
  int dstOffset,
  int dstStride,
  NativePixelBuffer src,
  int srcOffset,
  int srcStride,
  int width,
  int height,
  int mode,
  int alpha255,
) => false;

bool nativeMatteComposite(
  NativePixelBuffer dst,
  int dstOffset,
  int dstStride,
  NativePixelBuffer src,
  int srcOffset,
  int srcStride,
  int width,
  int height,
  int op, {
  int paramPremul = 0,
}) => false;

bool nativeBlendSolid(
  NativePixelBuffer dst,
  int originX,
  int originY,
  int stride,
  NativeSpansBuffer spans,
  int count,
  int color,
  int mode,
) => false;

bool nativeCompositeMatte(
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  NativePixelBuffer layer,
  NativePixelBuffer matte,
  int width,
  int height,
  int boxX,
  int boxY,
  bool dstOut,
  bool luma,
) => false;

bool get isNativeGradientSupported => false;

bool get isNativeImageSupported => false;

bool get isNativeImageDecodeSupported => false;

bool nativeImageSpans(
  NativePixelBuffer dst,
  int stride,
  NativeSpansBuffer spans,
  int count,
  NativePixelBuffer src,
  int srcW,
  int srcH,
  int srcStride,
  double ia,
  double ib,
  double ic,
  double id,
  double itx,
  double ity,
  int tileX,
  int tileY,
  int filterMode,
  int opacity,
) => false;

(int width, int height, Uint32List pixels, bool isOpaque)? nativeDecodeImage(
  Uint8List bytes, {
  int maxDimension = 4096,
  int maxPixels = 16 * 1024 * 1024,
}) => null;

int nativeBlurSurfaceInto(
  NativePixelBuffer pixels,
  int width,
  int height,
  int stride,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
  Int32List outRect,
) => -1;

(int, int, int, int)? nativeBlurSurface(
  NativePixelBuffer pixels,
  int width,
  int height,
  int stride,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
) => null;

bool nativeInnerShadow(
  NativePixelBuffer dst,
  int offset,
  int stride,
  NativePixelBuffer src,
  int sw,
  int sh,
  int x0,
  int y0,
  int w,
  int h,
  int stepX,
  int stepY,
  int wx,
  int wy,
  int tint,
  int opacity,
) => false;

bool nativeGradientSpans(
  NativePixelBuffer dst,
  int ox,
  int oy,
  int stride,
  NativeSpansBuffer spans,
  int count,
  NativePixelBuffer lut,
  int opacity,
  int mode,
  bool radial,
  double ia,
  double ib,
  double ic,
  double id,
  double itx,
  double ity,
  double sx,
  double sy,
  double ex,
  double ey, {
  int opaqueHint = -1,
}) => false;

bool nativeFocalGradientSpans(
  NativePixelBuffer dst,
  int ox,
  int oy,
  int stride,
  NativeSpansBuffer spans,
  int count,
  NativePixelBuffer lut,
  int opacity,
  double ia,
  double ib,
  double ic,
  double id,
  double itx,
  double ity,
  double cx,
  double cy,
  double radius,
  double focalX,
  double focalY, {
  int opaqueHint = -1,
}) => false;

abstract class NativeCoverageWorkspace {
  static NativeCoverageWorkspace? tryCreate() => null;
  static NativeCoverageWorkspace? acquire() => null;
  Int32List get bounds;
  bool get hasOversizedScratch;
  int get borrowedDraws => 0;
  int get copiedDraws => 0;
  Int64List? enableProfile({bool timing = false, bool stats = false}) => null;
  void disableProfile() {}
  void trimIfOversized({bool aggressive = false}) {}
  void release() {}
  int raster(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    bool odd,
    int x0,
    int y0,
    int x1,
    int y1,
    NativeSpansBuffer out,
  );
  int rasterSolid(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    bool odd,
    int x0,
    int y0,
    int x1,
    int y1,
    NativeSpansBuffer? out,
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride,
    int color,
  ) => -2;
  int rasterSolidTransformed(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    bool odd,
    int x0,
    int y0,
    int x1,
    int y1,
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride,
    int color,
  ) => -2;
  int bezierFillSolid(
    Float32List pts,
    int count,
    bool closingCurve,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    double flatnessSq,
    bool odd,
    int x0,
    int y0,
    int x1,
    int y1,
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride,
    int color,
  ) => -2;
  int strokeFillSolid(
    Float32List sx,
    Float32List sy,
    int vertices,
    Int32List starts,
    Int32List ends,
    Uint8List closed,
    int contours,
    double hw,
    int cap,
    int join,
    double miter,
    double flatness,
    Float64List scratch,
    Float32List outX,
    Float32List outY,
    int vertexCapacity,
    Int32List outStarts,
    Int32List outEnds,
    int contourCapacity,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int x0,
    int y0,
    int x1,
    int y1,
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride,
    int color,
  ) => -2;
  void dispose();
}

abstract class NativeTileEngine {
  static NativeTileEngine? tryCreate([NativeCoverageWorkspace? coverage]) =>
      null;
  void attachProfileFrom(NativeCoverageWorkspace? coverage) {}
  void detachProfile() {}
  void invalidateTemporal() {}
  void trimIfOversized({bool aggressive = false}) {}
  bool beginFrame(
    int width,
    int height, {
    required bool temporalMode,
    required bool dstHasPrev,
  }) => false;
  int pushPolyXform(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int x0,
    int y0,
    int x1,
    int y1,
    bool odd,
    int color, [
    int geomId = 0,
  ]) => -2;
  int pushPoly(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    int x0,
    int y0,
    int x1,
    int y1,
    bool odd,
    int color,
  ) => -2;
  int pushBezier(
    Float32List pts,
    int count,
    bool closingCurve,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    double flatnessSq,
    bool odd,
    int x0,
    int y0,
    int x1,
    int y1,
    int color,
  ) => -2;
  int pushStroke(
    Float32List sx,
    Float32List sy,
    int vertices,
    Int32List starts,
    Int32List ends,
    Uint8List closed,
    int contours,
    double hw,
    int cap,
    int join,
    double miter,
    double flatness,
    Float64List scratch,
    Float32List outX,
    Float32List outY,
    int vertexCapacity,
    Int32List outStarts,
    Int32List outEnds,
    int contourCapacity,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int x0,
    int y0,
    int x1,
    int y1,
    int color,
  ) => -2;
  int pushBezierStroke(
    Float32List pts,
    int count,
    bool closingCurve,
    double hw,
    int cap,
    int join,
    double miter,
    double flatness,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int x0,
    int y0,
    int x1,
    int y1,
    int color,
  ) => -2;
  int pushGradient(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
    int x0,
    int y0,
    int x1,
    int y1,
    bool odd,
    NativePixelBuffer lut,
    bool lutIsStatic,
    int opacity,
    bool radial,
    double ia,
    double ib,
    double ic,
    double id,
    double itx,
    double ity,
    double sx,
    double sy,
    double ex,
    double ey,
  ) => -2;
  void flush(
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride, {
    required bool loadBackdrop,
    required bool isFinal,
  }) {}
  void dispose() {}
}
