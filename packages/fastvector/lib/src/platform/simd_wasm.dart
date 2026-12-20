import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'telemetry.dart';

// Bind the fixed C ABI directly. A generic FFI marshaller can exceed
// Chromium's WasmGC subtype-depth limit when Flutter builds in debug mode.
@JS('WebAssembly.instantiate')
external JSPromise<_WasmResult> _instantiate(JSUint8Array bytes);

extension type _WasmResult(JSObject _) implements JSObject {
  external _WasmInstance get instance;
}

extension type _WasmInstance(JSObject _) implements JSObject {
  external _WasmExports get exports;
}

extension type _WasmMemory(JSObject _) implements JSObject {
  external JSArrayBuffer get buffer;
}

extension type _WasmExports(JSObject _) implements JSObject {
  external _WasmMemory get memory;
  @JS('_initialize')
  external void initialize();
  external int malloc(int bytes);
  external void free(int address);

  @JS('fastlottie_clear_pixels')
  external void clearPixels(int dst, int count);

  @JS('fastlottie_fill_solid_spans_v2')
  external void fillSolidSpans(
    int dst,
    int dstLen,
    int originX,
    int originY,
    int stride,
    int spans,
    int count,
    int color,
  );

  @JS('fastlottie_blend_rect')
  external void blendRect(
    int dst,
    int offset,
    int stride,
    int src,
    int width,
    int height,
    int mode,
  );

  @JS('fastlottie_blend_solid_v2')
  external void blendSolid(
    int dst,
    int dstLen,
    int originX,
    int originY,
    int stride,
    int spans,
    int count,
    int color,
    int mode,
  );

  @JS('fastlottie_inner_shadow')
  external void innerShadow(
    int dst,
    int offset,
    int stride,
    int src,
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
  );

  @JS('fastlottie_gradient_spans_v2')
  external void gradientSpans(
    int dst,
    int dstLen,
    int ox,
    int oy,
    int stride,
    int spans,
    int count,
    int lut,
    int opacity,
    int mode,
    int radial,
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
  );

  @JS('fastlottie_composite_matte')
  external void compositeMatte(
    int dst,
    int dstLen,
    int dstOriginX,
    int dstOriginY,
    int dstStride,
    int layerBuf,
    int matteBuf,
    int bw,
    int bh,
    int bx0,
    int by0,
    int isDstOut,
    int isLuma,
  );

  @JS('fl_dense_new')
  external int denseNew();

  @JS('fl_dense_free')
  external void denseFree(int state);

  @JS('fl_dense_trim')
  external void denseTrim(int state, int maxCells);

  @JS('fl_dense_raster')
  external int denseRaster(
    int state,
    int x,
    int y,
    int s,
    int e,
    int contours,
    int x0,
    int y0,
    int x1,
    int y1,
    int odd,
    int out,
    int cap,
    int bounds,
  );

  @JS('fl_dense_raster_solid')
  external int denseRasterSolid(
    int state,
    int x,
    int y,
    int s,
    int e,
    int contours,
    int x0,
    int y0,
    int x1,
    int y1,
    int odd,
    int out,
    int cap,
    int bounds,
    int dst,
    int dstLen,
    int originX,
    int originY,
    int stride,
    int color,
  );

  @JS('fl_bezier_fill_solid')
  external int bezierFillSolid(
    int state,
    int pts,
    int count,
    int closingCurve,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    double flatnessSq,
    int odd,
    int x0,
    int y0,
    int x1,
    int y1,
    int dst,
    int dstLen,
    int originX,
    int originY,
    int stride,
    int color,
  );
}

const bool _isWasm = bool.fromEnvironment('dart.tool.dart2wasm');

// On dart2wasm, C-Wasm kernels live in a separate JS-backed linear memory;
// keeping JSArrayBuffer typed-list views reachable forces dart2wasm TFA to
// treat every Uint32List/Int32List pixel & span buffer as polymorphic
// (10x-14x slower). Compile them out on dart2wasm unless explicitly opted in
// via `-DFASTLOTTIE_DART2WASM_C_KERNELS=true`.
const bool _allowWasmKernels =
    !_isWasm || bool.fromEnvironment('FASTLOTTIE_DART2WASM_C_KERNELS');

const int _zeroChunkPixels = 16384;
final Uint32List _zeroU32 = Uint32List(_zeroChunkPixels);

void _clearU32Fast(Uint32List dst, int count) {
  if (count <= 0) return;
  if (count <= _zeroChunkPixels) {
    dst.setRange(0, count, _zeroU32);
    return;
  }
  var offset = 0;
  while (offset < count) {
    final end = offset + _zeroChunkPixels;
    dst.setRange(offset, end < count ? end : count, _zeroU32);
    offset = end;
  }
}

_WasmExports? _kernels;
Future<void>? _wasmInitFuture;
int _wasmKernelCalls = 0;
int _wasmCopiedBytes = 0;

bool get isSimdSupported => _allowWasmKernels && _kernels != null;
bool get isNativeGradientSupported => isSimdSupported;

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
Future<void> ensureSimdReady({bool enableOnDartWasm = false}) async {}
({int calls, int copiedBytes}) readNativeKernelTelemetry() =>
    fastlottieTelemetryEnabled
    ? (calls: _wasmKernelCalls, copiedBytes: _wasmCopiedBytes)
    : const (calls: 0, copiedBytes: 0);

/// Initializes one C-Wasm instance per isolate. Concurrent callers share the
/// same attempt, and a failed attempt can be retried.
Future<void> initializeWasmKernels(Uint8List bytes) {
  if (!_allowWasmKernels || _kernels != null) return Future<void>.value();
  return _wasmInitFuture ??= _loadWasmKernels(bytes).whenComplete(() {
    _wasmInitFuture = null;
  });
}

Future<void> _loadWasmKernels(Uint8List bytes) async {
  final result = await _instantiate(bytes.toJS).toDart;
  final exports = result.instance.exports;
  for (final name in const [
    '_initialize',
    'malloc',
    'free',
    'fastlottie_clear_pixels',
    'fastlottie_fill_solid_spans_v2',
    'fastlottie_blend_rect',
    'fastlottie_blend_solid_v2',
    'fastlottie_inner_shadow',
    'fastlottie_gradient_spans_v2',
    'fastlottie_composite_matte',
    'fl_dense_new',
    'fl_dense_free',
    'fl_dense_trim',
    'fl_dense_raster',
    'fl_dense_raster_solid',
    'fl_bezier_fill_solid',
  ]) {
    if (!exports.getProperty<JSAny?>(name.toJS).typeofEquals('function')) {
      throw StateError('Missing FastLottie Wasm function: $name');
    }
  }
  exports.initialize();
  // Confirm the module exports readable memory before enabling the backend.
  if (exports.memory.buffer.toDart.lengthInBytes == 0) {
    throw StateError('FastLottie Wasm memory is empty');
  }

  _kernels = exports;
}

ByteBuffer get _heap => _kernels!.memory.buffer.toDart;

int _allocate(int bytes) {
  final address = _kernels!.malloc(bytes == 0 ? 1 : bytes) >>> 0;
  if (address == 0) throw StateError('Could not allocate $bytes Wasm bytes');
  _heap.asUint8List(address, bytes).fillRange(0, bytes, 0);
  return address;
}

final Int32List _emptyInt32 = Int32List(0);
final Uint32List _emptyUint32 = Uint32List(0);

final class NativeSpansBuffer {
  NativeSpansBuffer(int count) : _count = count {
    if (_allowWasmKernels && isSimdSupported) {
      ptr = _allocate(count * 4);
    } else {
      _fallbackList = Int32List(count);
    }
  }

  int _count;
  int? ptr;
  Int32List? _fallbackList;
  bool _disposed = false;

  // Wasm memory can grow during any allocation; fetch the current view.
  Int32List get typedList => _disposed
      ? _emptyInt32
      : _allowWasmKernels && ptr != null
      ? _heap.asInt32List(ptr!, _count)
      : _fallbackList!;

  void reallocate(int newCount, int copyCount) {
    if (_disposed) throw StateError('NativeSpansBuffer has been disposed');
    if (_allowWasmKernels && ptr != null) {
      final nextPtr = _allocate(newCount * 4);
      try {
        final nextList = _heap.asInt32List(nextPtr, newCount);
        if (copyCount > 0) nextList.setRange(0, copyCount, typedList);
        _kernels!.free(ptr!);
        ptr = nextPtr;
        _count = newCount;
      } catch (_) {
        _kernels!.free(nextPtr);
        rethrow;
      }
    } else {
      final next = Int32List(newCount);
      if (copyCount > 0) next.setRange(0, copyCount, _fallbackList!);
      _fallbackList = next;
      _count = newCount;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (_allowWasmKernels && ptr != null) {
      _kernels!.free(ptr!);
      ptr = null;
    }
    _fallbackList = _emptyInt32;
    _count = 0;
  }
}

final class NativePixelBuffer {
  NativePixelBuffer(int count) : _owned = true, _count = count {
    if (_allowWasmKernels && isSimdSupported) {
      ptr = _allocate(count * 4);
    } else {
      _fallbackList = Uint32List(count);
    }
  }

  NativePixelBuffer._view(this.ptr, this._count, this._fallbackList)
    : _owned = false;

  /// Borrowing a native address requires the FFI backend.
  factory NativePixelBuffer.borrowed(Object address, int count) =>
      throw UnsupportedError('Borrowed pixels require dart:ffi');

  final bool _owned;
  int _count;
  int? ptr;
  Uint32List? _fallbackList;
  bool _disposed = false;

  /// Raw native memory address of the backing off-heap buffer, or 0 if not FFI.
  int get rawAddress => 0;

  Int32x4List? get simdView => null;
  Uint64List? get wordView => null;

  // Wasm memory can grow during any allocation; fetch the current view.
  Uint32List get typedList => _disposed
      ? _emptyUint32
      : _allowWasmKernels && ptr != null
      ? _heap.asUint32List(ptr!, _count)
      : _fallbackList!;

  NativePixelBuffer slice(int start, int count) {
    if (_disposed) throw StateError('NativePixelBuffer has been disposed');
    RangeError.checkValidRange(start, start + count, _count);
    final pointer = _allowWasmKernels ? ptr : null;
    if (pointer != null) {
      return NativePixelBuffer._view(pointer + start * 4, count, null);
    }
    if (_isWasm) {
      if (start == 0 && count == _count) {
        return NativePixelBuffer._view(null, _count, _fallbackList);
      }
      throw UnsupportedError(
        'NativePixelBuffer.slice sub-views are unsupported in dart2wasm fallback mode',
      );
    }
    return NativePixelBuffer._view(
      null,
      count,
      Uint32List.sublistView(_fallbackList!, start, start + count),
    );
  }

  void reallocate(int newCount, int copyCount) {
    if (_disposed) throw StateError('NativePixelBuffer has been disposed');
    if (!_owned) throw StateError('Cannot resize a borrowed pixel buffer');
    if (_allowWasmKernels && ptr != null) {
      final nextPtr = _allocate(newCount * 4);
      try {
        final nextList = _heap.asUint32List(nextPtr, newCount);
        if (copyCount > 0) nextList.setRange(0, copyCount, typedList);
        _kernels!.free(ptr!);
        ptr = nextPtr;
        _count = newCount;
      } catch (_) {
        _kernels!.free(nextPtr);
        rethrow;
      }
    } else {
      final next = Uint32List(newCount);
      if (copyCount > 0) next.setRange(0, copyCount, _fallbackList!);
      _fallbackList = next;
      _count = newCount;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (_allowWasmKernels && _owned && ptr != null) {
      _kernels!.free(ptr!);
      ptr = null;
    }
    _fallbackList = _emptyUint32;
    _count = 0;
  }
}

void simdClearPixels(NativePixelBuffer dst, int count) {
  if (count <= 0) return;
  if (count > dst._count) {
    throw RangeError.range(count, 0, dst._count, 'count');
  }
  if (_allowWasmKernels && dst.ptr != null) {
    if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
    _kernels!.clearPixels(dst.ptr!, count);
  } else {
    _clearU32Fast(dst.typedList, count);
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
) {
  if (!_allowWasmKernels) return false;
  if (dst.ptr != null &&
      spans.ptr != null &&
      stride > 0 &&
      spanCount >= 0 &&
      spanCount * 2 <= spans._count) {
    if (spanCount == 0) return true;
    if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
    _kernels!.fillSolidSpans(
      dst.ptr!,
      dst._count,
      dstOriginX,
      dstOriginY,
      stride,
      spans.ptr!,
      spanCount,
      srcPremul,
    );
    return true;
  }
  return false;
}

bool nativeBlendRect(
  NativePixelBuffer dst,
  int offset,
  int stride,
  NativePixelBuffer src,
  int width,
  int height,
  int mode,
) {
  if (!_allowWasmKernels) return false;
  final d = dst.ptr, s = src.ptr;
  if (d == null ||
      s == null ||
      width <= 0 ||
      height <= 0 ||
      stride <= 0 ||
      offset < 0 ||
      src._count < width * height ||
      offset + (height - 1) * stride + width > dst._count) {
    return false;
  }
  if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
  _kernels!.blendRect(d, offset, stride, s, width, height, mode);
  return true;
}

bool nativeBlendRectAlpha(
  NativePixelBuffer dst,
  int offset,
  int stride,
  NativePixelBuffer src,
  int width,
  int height,
  int mode,
  int alpha255,
) {
  if (alpha255 >= 255) {
    return nativeBlendRect(dst, offset, stride, src, width, height, mode);
  }
  return false;
}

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
) {
  if (!_allowWasmKernels) return false;
  final d = dst.ptr, s = spans.ptr;
  if (d == null ||
      s == null ||
      stride <= 0 ||
      count < 0 ||
      count * 2 > spans._count) {
    return false;
  }
  if (count == 0) return true;
  if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
  _kernels!.blendSolid(
    d,
    dst._count,
    originX,
    originY,
    stride,
    s,
    count,
    color,
    mode,
  );
  return true;
}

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
) {
  if (!_allowWasmKernels) return false;
  final d = dst.ptr, s = src.ptr;
  if (d == null ||
      s == null ||
      sw <= 0 ||
      sh <= 0 ||
      w <= 0 ||
      h <= 0 ||
      stride <= 0 ||
      offset < 0 ||
      x0 < 0 ||
      y0 < 0 ||
      x0 + w > sw ||
      y0 + h > sh ||
      src._count < sw * sh ||
      offset + (h - 1) * stride + w > dst._count) {
    return false;
  }
  if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
  _kernels!.innerShadow(
    d,
    offset,
    stride,
    s,
    sw,
    sh,
    x0,
    y0,
    w,
    h,
    stepX,
    stepY,
    wx,
    wy,
    tint,
    opacity,
  );
  return true;
}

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
}) {
  if (!_allowWasmKernels) return false;
  if (dst.ptr == null ||
      spans.ptr == null ||
      lut.ptr == null ||
      stride <= 0 ||
      count < 0 ||
      count * 2 > spans._count ||
      lut._count < 1024) {
    return false;
  }
  if (count == 0 || opacity <= 0) return true;
  final clampedOpacity = opacity > 255 ? 255 : opacity;
  if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
  _kernels!.gradientSpans(
    dst.ptr!,
    dst._count,
    ox,
    oy,
    stride,
    spans.ptr!,
    count,
    lut.ptr!,
    clampedOpacity,
    mode,
    radial ? 1 : 0,
    ia,
    ib,
    ic,
    id,
    itx,
    ity,
    sx,
    sy,
    ex,
    ey,
  );
  return true;
}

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
) {
  if (!_allowWasmKernels) return false;
  final d = dst.ptr, l = layer.ptr, m = matte.ptr;
  if (d == null ||
      l == null ||
      m == null ||
      width <= 0 ||
      height <= 0 ||
      dstStride <= 0 ||
      boxX < dstOriginX ||
      boxY < dstOriginY ||
      layer._count < width * height ||
      matte._count < width * height) {
    return false;
  }
  final firstOff = (boxY - dstOriginY) * dstStride + (boxX - dstOriginX);
  final lastEnd =
      (boxY + height - 1 - dstOriginY) * dstStride +
      (boxX - dstOriginX) +
      width;
  if (firstOff < 0 || lastEnd > dst._count) return false;
  if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
  _kernels!.compositeMatte(
    d,
    dst._count,
    dstOriginX,
    dstOriginY,
    dstStride,
    l,
    m,
    width,
    height,
    boxX,
    boxY,
    dstOut ? 1 : 0,
    luma ? 1 : 0,
  );
  return true;
}

final class NativeCoverageWorkspace {
  NativeCoverageWorkspace._(this._state);

  static NativeCoverageWorkspace? _shared;
  static int _users = 0;

  static NativeCoverageWorkspace? tryCreate() {
    if (!_allowWasmKernels || !isSimdSupported) return null;
    final state = _kernels!.denseNew();
    return state != 0 ? NativeCoverageWorkspace._(state) : null;
  }

  static NativeCoverageWorkspace? acquire() {
    final existing = _shared;
    if (existing != null) {
      _users++;
      return existing;
    }
    final created = tryCreate();
    if (created == null) return null;
    _shared = created;
    _users = 1;
    return created;
  }

  final int _state;
  final int _bounds = _allocate(4 * 4);

  Int32List get bounds => _heap.asInt32List(_bounds, 4);

  int _points = 0, _contours = 0, _peakCells = 0;
  int get borrowedDraws => 0;
  int copiedDraws = 0;
  Int64List? enableProfile({bool timing = false, bool stats = false}) => null;
  void disableProfile() {}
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
  bool get hasOversizedScratch =>
      _peakCells > 256 * 256 || _points > 8192 || _contours > 512;

  int _x = 0, _y = 0;
  int _s = 0, _e = 0;
  int _pts = 0, _ptsCap = 0;

  bool _uploadGeometry(
    Float32List vx,
    Float32List vy,
    Int32List s,
    Int32List e,
    int nv,
    int nc,
  ) {
    for (var i = 0; i < nc; i++) {
      final si = s[i];
      final ei = e[i];
      if (si < 0 || ei < si || ei > nv) return false;
    }
    if (fastlottieTelemetryEnabled) {
      copiedDraws++;
      _wasmCopiedBytes += nv * 8 + nc * 8;
    }
    if (nv > _points) {
      if (_points > 0) {
        _kernels!.free(_x);
        _kernels!.free(_y);
        _x = 0;
        _y = 0;
        _points = 0;
      }
      final nextPoints = nv * 2;
      final nextX = _allocate(nextPoints * 4);
      final int nextY;
      try {
        nextY = _allocate(nextPoints * 4);
      } catch (_) {
        _kernels!.free(nextX);
        rethrow;
      }
      _x = nextX;
      _y = nextY;
      _points = nextPoints;
    }
    if (nc > _contours) {
      if (_contours > 0) {
        _kernels!.free(_s);
        _kernels!.free(_e);
        _s = 0;
        _e = 0;
        _contours = 0;
      }
      final nextContours = nc * 2;
      final nextS = _allocate(nextContours * 4);
      final int nextE;
      try {
        nextE = _allocate(nextContours * 4);
      } catch (_) {
        _kernels!.free(nextS);
        rethrow;
      }
      _s = nextS;
      _e = nextE;
      _contours = nextContours;
    }
    _heap.asFloat32List(_x, _points).setRange(0, nv, vx);
    _heap.asFloat32List(_y, _points).setRange(0, nv, vy);
    _heap.asInt32List(_s, _contours).setRange(0, nc, s);
    _heap.asInt32List(_e, _contours).setRange(0, nc, e);
    return true;
  }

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
  ) {
    if (nv < 2 ||
        nc <= 0 ||
        nv > vx.length ||
        nv > vy.length ||
        nc > s.length ||
        nc > e.length ||
        x0 < 0 ||
        y0 < 0 ||
        x0 >= x1 ||
        y0 >= y1 ||
        x1 > 65535 ||
        y1 > 65535 ||
        out.ptr == null) {
      return -2;
    }
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    if (!_uploadGeometry(vx, vy, s, e, nv, nc)) return -2;

    int run() {
      if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
      return _kernels!.denseRaster(
        _state,
        _x,
        _y,
        _s,
        _e,
        nc,
        x0,
        y0,
        x1,
        y1,
        odd ? 1 : 0,
        out.ptr!,
        out._count ~/ 2,
        _bounds,
      );
    }

    var n = run();
    while (n == -1) {
      out.reallocate(out._count < 32 ? 32 : out._count * 2, 0);
      n = run();
    }
    return n;
  }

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
  ) {
    if (nv < 2 ||
        nc <= 0 ||
        nv > vx.length ||
        nv > vy.length ||
        nc > s.length ||
        nc > e.length ||
        x0 < 0 ||
        y0 < 0 ||
        x0 >= x1 ||
        y0 >= y1 ||
        x1 > 65535 ||
        y1 > 65535 ||
        (out != null && out.ptr == null) ||
        dst.ptr == null ||
        stride <= 0 ||
        color == 0) {
      return -2;
    }
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    if (!_uploadGeometry(vx, vy, s, e, nv, nc)) return -2;

    int run() {
      if (fastlottieTelemetryEnabled) _wasmKernelCalls++;
      return _kernels!.denseRasterSolid(
        _state,
        _x,
        _y,
        _s,
        _e,
        nc,
        x0,
        y0,
        x1,
        y1,
        odd ? 1 : 0,
        out?.ptr ?? 0,
        out == null ? 0 : out._count ~/ 2,
        _bounds,
        dst.ptr!,
        dst._count,
        originX,
        originY,
        stride,
        color,
      );
    }

    var n = run();
    while (out != null && n == -1) {
      out.reallocate(out._count < 32 ? 32 : out._count * 2, 0);
      n = run();
    }
    return n;
  }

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
  ) {
    if (count <= 0 ||
        count > 128 ||
        count > pts.length ~/ 6 ||
        x0 < 0 ||
        y0 < 0 ||
        x0 >= x1 ||
        y0 >= y1 ||
        x1 > 65535 ||
        y1 > 65535 ||
        dst.ptr == null ||
        stride <= 0 ||
        color == 0) {
      return -2;
    }
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144) return -2;
    if (cells > _peakCells) _peakCells = cells;
    final needed = count * 6;
    if (needed > _ptsCap) {
      if (_pts != 0) {
        _kernels!.free(_pts);
        _pts = 0;
        _ptsCap = 0;
      }
      final cap = needed < 96 ? 96 : needed * 2;
      _pts = _allocate(cap * 4);
      _ptsCap = cap;
    }
    _heap.asFloat32List(_pts, _ptsCap).setRange(0, needed, pts);
    if (fastlottieTelemetryEnabled) {
      _wasmCopiedBytes += needed * 4;
      _wasmKernelCalls++;
    }
    return _kernels!.bezierFillSolid(
      _state,
      _pts,
      count,
      closingCurve ? 1 : 0,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      flatnessSq,
      odd ? 1 : 0,
      x0,
      y0,
      x1,
      y1,
      dst.ptr!,
      dst._count,
      originX,
      originY,
      stride,
      color,
    );
  }

  void trimIfOversized({bool aggressive = false}) {
    // Tile replay can grow the shared plane entirely inside the C kernel.
    // During an explicit purge the Dart high-water mark may still be zero.
    final softCells = aggressive ? 0 : 256 * 256;
    if (aggressive || _peakCells > softCells) {
      _kernels!.denseTrim(_state, softCells);
      _peakCells = 0;
    }
    final softPoints = aggressive ? 0 : 8192;
    if (_points > softPoints) {
      _kernels!.free(_x);
      _kernels!.free(_y);
      _points = 0;
      _x = 0;
      _y = 0;
    }
    final softContours = aggressive ? 0 : 512;
    if (_contours > softContours) {
      _kernels!.free(_s);
      _kernels!.free(_e);
      _contours = 0;
      _s = 0;
      _e = 0;
    }
    final softPts = aggressive ? 0 : 2048;
    if (_ptsCap > softPts) {
      _kernels!.free(_pts);
      _pts = 0;
      _ptsCap = 0;
    }
  }

  void release() {
    if (!identical(_shared, this)) {
      dispose();
      return;
    }
    _users--;
    if (_users > 0) return;
    _users = 0;
    _shared = null;
    dispose();
  }

  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (identical(_shared, this)) {
      _shared = null;
      _users = 0;
    }
    if (_state != 0) {
      _kernels!.denseFree(_state);
    }
    _kernels!.free(_bounds);
    if (_points > 0) {
      _kernels!.free(_x);
      _kernels!.free(_y);
      _points = 0;
      _x = 0;
      _y = 0;
    }
    if (_contours > 0) {
      _kernels!.free(_s);
      _kernels!.free(_e);
      _contours = 0;
      _s = 0;
      _e = 0;
    }
    if (_pts > 0) {
      _kernels!.free(_pts);
      _pts = 0;
      _ptsCap = 0;
    }
  }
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
