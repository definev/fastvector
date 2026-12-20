import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'telemetry.dart';

int _kernelCalls = 0;
int _geometryCopyBytes = 0;
({int calls, int copiedBytes}) readNativeKernelTelemetry() =>
    fastlottieTelemetryEnabled
    ? (calls: _kernelCalls, copiedBytes: _geometryCopyBytes)
    : const (calls: 0, copiedBytes: 0);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Uint32>, ffi.Int32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_clear_pixels',
  isLeaf: true,
)
external void _nativeClearPixelsAsset(ffi.Pointer<ffi.Uint32> dst, int count);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_fill_solid_spans_v2',
  isLeaf: true,
)
external void _nativeFillSolidSpansAsset(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int dstOriginX,
  int dstOriginY,
  int stride,
  ffi.Pointer<ffi.Int32> data,
  int spanCount,
  int srcPremul,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_blend_rect',
  isLeaf: true,
)
external void _blendRect(
  ffi.Pointer<ffi.Uint32> dst,
  int offset,
  int stride,
  ffi.Pointer<ffi.Uint32> src,
  int width,
  int height,
  int mode,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_blend_rect_alpha',
  isLeaf: true,
)
external void _blendRectAlpha(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int offset,
  int stride,
  ffi.Pointer<ffi.Uint32> src,
  int width,
  int height,
  int mode,
  int alpha255,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_blend_subrect_alpha',
  isLeaf: true,
)
external void _blendSubrectAlpha(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int dstOffset,
  int dstStride,
  ffi.Pointer<ffi.Uint32> src,
  int srcLen,
  int srcOffset,
  int srcStride,
  int width,
  int height,
  int mode,
  int alpha255,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_matte_composite',
  isLeaf: true,
)
external void _matteComposite(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int dstOffset,
  int dstStride,
  ffi.Pointer<ffi.Uint32> src,
  int srcLen,
  int srcOffset,
  int srcStride,
  int width,
  int height,
  int op,
  int paramPremul,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Uint32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_blend_solid_v2',
  isLeaf: true,
)
external void _blendSolid(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  ffi.Pointer<ffi.Int32> spans,
  int count,
  int color,
  int mode,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_composite_matte',
  isLeaf: true,
)
external void _compositeMatte(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  ffi.Pointer<ffi.Uint32> layer,
  ffi.Pointer<ffi.Uint32> matte,
  int width,
  int height,
  int boxX,
  int boxY,
  int dstOut,
  int luma,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Uint32,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_gradient_spans_v2',
  isLeaf: true,
)
external void _gradientSpans(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int ox,
  int oy,
  int stride,
  ffi.Pointer<ffi.Int32> spans,
  int count,
  ffi.Pointer<ffi.Uint32> lut,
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

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_blur_surface',
  isLeaf: true,
)
external int _blurSurface(
  ffi.Pointer<ffi.Uint32> pixels,
  int width,
  int height,
  int stride,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
  ffi.Pointer<ffi.Int32> outRect,
);

final _blurOutRect = calloc<ffi.Int32>(4);

/// Runs native blur into [outRect] (`[x0, y0, x1, y1]`).
/// Returns `1` if non-empty, `0` if transparent, or `-1` if unavailable.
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
) {
  if (!isSimdSupported ||
      pixels.ptr == null ||
      width <= 0 ||
      height <= 0 ||
      stride < width ||
      stride > 0x7fffffff ||
      height > 65535 ||
      width > 65535 ||
      rootWidth <= 0 ||
      rootHeight <= 0 ||
      rootWidth > 65535 ||
      rootHeight > 65535 ||
      !sigmaX.isFinite ||
      !sigmaY.isFinite ||
      sigmaX < 0.0 ||
      sigmaY < 0.0 ||
      (height - 1) * stride + width > pixels.typedList.length) {
    return -1;
  }
  final status = _blurSurface(
    pixels.ptr!,
    width,
    height,
    stride,
    sigmaX,
    sigmaY,
    rootWidth,
    rootHeight,
    _blurOutRect,
  );
  if (status > 0) {
    outRect[0] = _blurOutRect[0];
    outRect[1] = _blurOutRect[1];
    outRect[2] = _blurOutRect[2];
    outRect[3] = _blurOutRect[3];
  }
  return status;
}

/// Returns the non-empty blurred pixel bounds, `(0, 0, 0, 0)` if all pixels
/// were transparent, or `null` if native blur is unavailable.
(int, int, int, int)? nativeBlurSurface(
  NativePixelBuffer pixels,
  int width,
  int height,
  int stride,
  double sigmaX,
  double sigmaY,
  int rootWidth,
  int rootHeight,
) {
  if (!isSimdSupported ||
      pixels.ptr == null ||
      width <= 0 ||
      height <= 0 ||
      stride < width ||
      stride > 0x7fffffff ||
      height > 65535 ||
      width > 65535 ||
      rootWidth <= 0 ||
      rootHeight <= 0 ||
      rootWidth > 65535 ||
      rootHeight > 65535 ||
      !sigmaX.isFinite ||
      !sigmaY.isFinite ||
      sigmaX < 0.0 ||
      sigmaY < 0.0 ||
      (height - 1) * stride + width > pixels.typedList.length) {
    return null;
  }
  final status = _blurSurface(
    pixels.ptr!,
    width,
    height,
    stride,
    sigmaX,
    sigmaY,
    rootWidth,
    rootHeight,
    _blurOutRect,
  );
  if (status < 0) return null;
  if (status == 0) return const (0, 0, 0, 0);
  return (_blurOutRect[0], _blurOutRect[1], _blurOutRect[2], _blurOutRect[3]);
}

bool get isNativeGradientSupported => isSimdSupported;

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Uint32,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Pointer<ffi.Uint64>,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_gradient_spans_tile_v2',
  isLeaf: true,
)
external void _gradientSpansTile(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int ox,
  int oy,
  int stride,
  ffi.Pointer<ffi.Int32> spans,
  int count,
  ffi.Pointer<ffi.Uint32> lut,
  int opacity,
  int radial,
  int opaqueHint,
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
  ffi.Pointer<ffi.Uint64> dirtyBits,
  int dirtyWords,
);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Uint32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_focal_gradient_spans',
  isLeaf: true,
)
external void _focalGradientSpans(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int ox,
  int oy,
  int stride,
  ffi.Pointer<ffi.Int32> spans,
  int count,
  ffi.Pointer<ffi.Uint32> lut,
  int opacity,
  int opaqueHint,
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
  double focalY,
);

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
  if (!isSimdSupported ||
      dst.ptr == null ||
      spans.ptr == null ||
      lut.ptr == null ||
      stride <= 0 ||
      count < 0 ||
      count * 2 > spans.typedList.length ||
      lut.typedList.length < 1024) {
    return false;
  }
  if (count == 0 || opacity <= 0) return true;
  final clampedOpacity = opacity > 255 ? 255 : opacity;
  if (mode == 0 && opaqueHint >= 0) {
    _gradientSpansTile(
      dst.ptr!,
      dst.typedList.length,
      ox,
      oy,
      stride,
      spans.ptr!,
      count,
      lut.ptr!,
      clampedOpacity,
      radial ? 1 : 0,
      opaqueHint,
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
      ffi.nullptr,
      0,
    );
  } else {
    _gradientSpans(
      dst.ptr!,
      dst.typedList.length,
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
  }
  if (fastlottieTelemetryEnabled) _kernelCalls++;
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
}) {
  if (!isSimdSupported ||
      dst.ptr == null ||
      spans.ptr == null ||
      lut.ptr == null ||
      stride <= 0 ||
      count < 0 ||
      count * 2 > spans.typedList.length ||
      lut.typedList.length < 1024) {
    return false;
  }
  if (count == 0 || opacity <= 0) return true;
  final clampedOpacity = opacity > 255 ? 255 : opacity;
  _focalGradientSpans(
    dst.ptr!,
    dst.typedList.length,
    ox,
    oy,
    stride,
    spans.ptr!,
    count,
    lut.ptr!,
    clampedOpacity,
    opaqueHint,
    ia,
    ib,
    ic,
    id,
    itx,
    ity,
    cx,
    cy,
    radius,
    focalX,
    focalY,
  );
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastlottie_inner_shadow',
  isLeaf: true,
)
external void _innerShadow(
  ffi.Pointer<ffi.Uint32> dst,
  int offset,
  int stride,
  ffi.Pointer<ffi.Uint32> src,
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
  final d = dst.ptr, s = src.ptr;
  if (!isSimdSupported ||
      d == null ||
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
      src.typedList.length < sw * sh ||
      offset + (h - 1) * stride + w > dst.typedList.length) {
    return false;
  }
  _innerShadow(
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
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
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
  final d = dst.ptr, s = src.ptr;
  if (!isSimdSupported ||
      d == null ||
      s == null ||
      width <= 0 ||
      height <= 0 ||
      stride <= 0 ||
      offset < 0 ||
      src.typedList.length < width * height ||
      offset + (height - 1) * stride + width > dst.typedList.length) {
    return false;
  }
  _blendRect(d, offset, stride, s, width, height, mode);
  if (fastlottieTelemetryEnabled) _kernelCalls++;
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
  final d = dst.ptr, s = src.ptr;
  final dstLen = dst.typedList.length;
  if (!isSimdSupported ||
      d == null ||
      s == null ||
      width <= 0 ||
      height <= 0 ||
      stride <= 0 ||
      offset < 0 ||
      alpha255 <= 0 ||
      src.typedList.length < width * height ||
      offset + (height - 1) * stride + width > dstLen) {
    return false;
  }
  if (alpha255 >= 255) {
    _blendRect(d, offset, stride, s, width, height, mode);
  } else {
    _blendRectAlpha(
      d,
      dstLen,
      offset,
      stride,
      s,
      width,
      height,
      mode,
      alpha255,
    );
  }
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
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
) {
  final d = dst.ptr, s = src.ptr;
  final dstLen = dst.typedList.length;
  final srcLen = src.typedList.length;
  if (!isSimdSupported ||
      d == null ||
      s == null ||
      width <= 0 ||
      height <= 0 ||
      dstStride <= 0 ||
      srcStride <= 0 ||
      dstOffset < 0 ||
      srcOffset < 0 ||
      alpha255 <= 0 ||
      srcOffset + (height - 1) * srcStride + width > srcLen ||
      dstOffset + (height - 1) * dstStride + width > dstLen) {
    return false;
  }
  _blendSubrectAlpha(
    d,
    dstLen,
    dstOffset,
    dstStride,
    s,
    srcLen,
    srcOffset,
    srcStride,
    width,
    height,
    mode,
    alpha255,
  );
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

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
}) {
  final d = dst.ptr, s = src.ptr;
  final dstLen = dst.typedList.length;
  final srcLen = src.typedList.length;
  if (!isSimdSupported ||
      d == null ||
      s == null ||
      width <= 0 ||
      height <= 0 ||
      dstStride <= 0 ||
      srcStride <= 0 ||
      dstOffset < 0 ||
      srcOffset < 0 ||
      srcOffset + (height - 1) * srcStride + width > srcLen ||
      dstOffset + (height - 1) * dstStride + width > dstLen) {
    return false;
  }
  _matteComposite(
    d,
    dstLen,
    dstOffset,
    dstStride,
    s,
    srcLen,
    srcOffset,
    srcStride,
    width,
    height,
    op,
    paramPremul,
  );
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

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
  final d = dst.ptr, s = spans.ptr;
  final dstLen = dst.typedList.length;
  if (!isSimdSupported ||
      d == null ||
      s == null ||
      stride <= 0 ||
      count < 0 ||
      count * 2 > spans.typedList.length) {
    return false;
  }
  if (count == 0) return true;
  _blendSolid(d, dstLen, originX, originY, stride, s, count, color, mode);
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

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
  final d = dst.ptr, target = layer.ptr, mask = matte.ptr;
  if (!isSimdSupported ||
      d == null ||
      target == null ||
      mask == null ||
      width <= 0 ||
      height <= 0 ||
      dstStride <= 0 ||
      boxX < dstOriginX ||
      boxY < dstOriginY ||
      layer.typedList.length < width * height ||
      matte.typedList.length < width * height ||
      (boxY + height - 1 - dstOriginY) * dstStride +
              (boxX - dstOriginX) +
              width >
          dst.typedList.length) {
    return false;
  }
  _compositeMatte(
    d,
    dst.typedList.length,
    dstOriginX,
    dstOriginY,
    dstStride,
    target,
    mask,
    width,
    height,
    boxX,
    boxY,
    dstOut ? 1 : 0,
    luma ? 1 : 0,
  );
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

bool _initLib() {
  try {
    _nativeClearPixelsAsset(ffi.nullptr, 0);
    return true;
  } catch (_) {
    return false;
  }
}

final bool isSimdSupported = _initLib();
Future<void> ensureSimdReady({bool enableOnDartWasm = false}) async {}

final Int32List _emptyInt32 = Int32List(0);
final Uint32List _emptyUint32 = Uint32List(0);

final class NativeSpansBuffer {
  NativeSpansBuffer(int count) {
    if (isSimdSupported) {
      ptr = malloc<ffi.Int32>(count);
      typedList = ptr!.asTypedList(count);
    } else {
      typedList = Int32List(count);
    }
  }

  ffi.Pointer<ffi.Int32>? ptr;
  late Int32List typedList;
  bool _disposed = false;

  void reallocate(int newCount, int copyCount) {
    if (_disposed) throw StateError('NativeSpansBuffer has been disposed');
    if (ptr != null) {
      final nextPtr = malloc<ffi.Int32>(newCount);
      try {
        final nextList = nextPtr.asTypedList(newCount);
        if (copyCount > 0) nextList.setRange(0, copyCount, typedList);
        malloc.free(ptr!);
        ptr = nextPtr;
        typedList = nextList;
      } catch (_) {
        malloc.free(nextPtr);
        rethrow;
      }
    } else {
      final next = Int32List(newCount);
      if (copyCount > 0) next.setRange(0, copyCount, typedList);
      typedList = next;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (ptr != null) {
      malloc.free(ptr!);
      ptr = null;
    }
    typedList = _emptyInt32;
  }
}

final class NativePixelBuffer {
  NativePixelBuffer(int count) : _owned = true {
    if (isSimdSupported) {
      ptr = calloc<ffi.Uint32>(count);
      typedList = ptr!.asTypedList(count);
    } else {
      typedList = Uint32List(count);
    }
  }

  NativePixelBuffer._view(this.ptr, this.typedList) : _owned = false;

  /// Views caller-owned memory. The caller keeps it valid for the entire draw.
  NativePixelBuffer.borrowed(ffi.Pointer<ffi.Uint32> pixels, int count)
    : this._view(
        pixels == ffi.nullptr && count > 0
            ? throw ArgumentError.value(pixels, 'pixels', 'Null pointer')
            : pixels,
        count < 0
            ? throw RangeError.value(count, 'count')
            : pixels == ffi.nullptr
            ? _emptyUint32
            : pixels.asTypedList(count),
      );

  final bool _owned;
  ffi.Pointer<ffi.Uint32>? ptr;
  late Uint32List typedList;
  Int32x4List? _simdView;
  Uint64List? _wordView;
  bool _disposed = false;

  /// Cached 16-byte aligned SIMD view for SWAR software fills, or null.
  Int32x4List? get simdView {
    if (_disposed) return null;
    final cached = _simdView;
    if (cached != null) return cached;
    if ((typedList.offsetInBytes & 15) != 0) return null;
    return _simdView = Int32x4List.view(
      typedList.buffer,
      typedList.offsetInBytes,
      typedList.length >>> 2,
    );
  }

  /// Cached 8-byte aligned 64-bit word view for SWAR software fills, or null.
  Uint64List? get wordView {
    if (_disposed) return null;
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
  int get rawAddress => _disposed ? 0 : (ptr?.address ?? 0);

  /// Borrowed until the owner is resized or disposed.
  NativePixelBuffer slice(int start, int count) {
    if (_disposed) throw StateError('NativePixelBuffer has been disposed');
    return NativePixelBuffer._view(
      ptr == null ? null : ptr! + start,
      Uint32List.sublistView(typedList, start, start + count),
    );
  }

  void reallocate(int newCount, int copyCount) {
    if (_disposed) throw StateError('NativePixelBuffer has been disposed');
    if (!_owned) throw StateError('Cannot resize a borrowed pixel buffer');
    _simdView = null;
    _wordView = null;
    if (ptr != null) {
      final nextPtr = calloc<ffi.Uint32>(newCount);
      try {
        final nextList = nextPtr.asTypedList(newCount);
        if (copyCount > 0) nextList.setRange(0, copyCount, typedList);
        calloc.free(ptr!);
        ptr = nextPtr;
        typedList = nextList;
      } catch (_) {
        calloc.free(nextPtr);
        rethrow;
      }
    } else {
      final next = Uint32List(newCount);
      if (copyCount > 0) next.setRange(0, copyCount, typedList);
      typedList = next;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _simdView = null;
    _wordView = null;
    if (_owned && ptr != null) {
      calloc.free(ptr!);
      ptr = null;
    }
    typedList = _emptyUint32;
  }
}

void simdClearPixels(NativePixelBuffer dst, int count) {
  if (count <= 0) return;
  if (count > dst.typedList.length) {
    throw RangeError.range(count, 0, dst.typedList.length, 'count');
  }
  final p = dst.ptr;
  if (p != null) {
    _nativeClearPixelsAsset(p, count);
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return;
  }
  dst.typedList.fillRange(0, count, 0);
}

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastvector_fill_rect',
  isLeaf: true,
)
external void _fillRect(
  ffi.Pointer<ffi.Uint32> dst,
  int stride,
  int width,
  int height,
  int color,
);

bool simdFillRect(
  NativePixelBuffer dst,
  int offset,
  int stride,
  int width,
  int height,
  int color,
) {
  final ptr = dst.ptr;
  if (ptr == null ||
      offset < 0 ||
      width <= 0 ||
      height <= 0 ||
      stride < width ||
      stride > 0x7fffffff ||
      height > 0x7fffffff ||
      offset > dst.typedList.length ||
      (height - 1) * stride + width > dst.typedList.length - offset ||
      stride * height > 0x7fffffff) {
    return false;
  }
  _fillRect(ptr + offset, stride, width, height, color);
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

bool simdFillSolidSpans(
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int stride,
  NativeSpansBuffer spans,
  int spanCount,
  int srcPremul,
) {
  final d = dst.ptr, s = spans.ptr;
  if (d != null &&
      s != null &&
      stride > 0 &&
      spanCount >= 0 &&
      spanCount * 2 <= spans.typedList.length) {
    if (spanCount == 0) return true;
    _nativeFillSolidSpansAsset(
      d,
      dst.typedList.length,
      dstOriginX,
      dstOriginY,
      stride,
      s,
      spanCount,
      srcPremul,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return true;
  }
  return false;
}

@ffi.Native<ffi.Pointer<ffi.Void> Function()>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_new',
)
external ffi.Pointer<ffi.Void> _denseNew();

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_free',
)
external void _denseFree(ffi.Pointer<ffi.Void> p);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>, ffi.Int32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_trim',
  isLeaf: true,
)
external void _denseTrim(ffi.Pointer<ffi.Void> p, int maxCells);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int64>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_set_profile',
  isLeaf: true,
)
external void _denseSetProfile(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Int64> counters,
);

@ffi.Native<ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_reserve',
  isLeaf: true,
)
external int _denseReserve(ffi.Pointer<ffi.Void> state, int width, int height);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_raster_borrowed',
  isLeaf: true,
)
external int _denseBorrowed(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  int nv,
  int nc,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  ffi.Pointer<ffi.Int32> dst,
  int cap,
  ffi.Pointer<ffi.Int32> bounds,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_raster_solid_borrowed',
  isLeaf: true,
)
external int _denseSolidBorrowed(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  int nv,
  int nc,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  ffi.Pointer<ffi.Int32> spans,
  int capacity,
  ffi.Pointer<ffi.Int32> bounds,
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_raster_solid_xform_borrowed',
  isLeaf: true,
)
external int _denseSolidXformBorrowed(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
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
  int odd,
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_raster_solid',
)
external int _denseSolid(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  int nc,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  ffi.Pointer<ffi.Int32> spans,
  int capacity,
  ffi.Pointer<ffi.Int32> bounds,
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_bezier_fill_solid',
  isLeaf: true,
)
external int _bezierFillSolidLeaf(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> pts,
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
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_bezier_fill_solid',
)
external int _bezierFillSolid(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> pts,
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
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_dense_raster',
  isLeaf: true,
)
external int _denseRaster(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> vx,
  ffi.Pointer<ffi.Float> vy,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  int nc,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  ffi.Pointer<ffi.Int32> dst,
  int cap,
  ffi.Pointer<ffi.Int32> bounds,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Pointer<ffi.Double>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_stroke_xform_solid_borrowed',
  isLeaf: true,
)
external int _strokeXformSolidBorrowed(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> sx,
  ffi.Pointer<ffi.Float> sy,
  int vertices,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  ffi.Pointer<ffi.Uint8> closed,
  int contours,
  double hw,
  int cap,
  int join,
  double miter,
  double flatness,
  ffi.Pointer<ffi.Double> scratch,
  ffi.Pointer<ffi.Float> outX,
  ffi.Pointer<ffi.Float> outY,
  int vertexCapacity,
  ffi.Pointer<ffi.Int32> outStarts,
  ffi.Pointer<ffi.Int32> outEnds,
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
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int color,
);

final class NativeCoverageWorkspace {
  NativeCoverageWorkspace._(this._state);

  static NativeCoverageWorkspace? _shared;
  static int _users = 0;

  static NativeCoverageWorkspace? tryCreate() {
    if (!isSimdSupported) return null;
    final state = _denseNew();
    return state != ffi.nullptr ? NativeCoverageWorkspace._(state) : null;
  }

  /// One cell plane per isolate. Sessions rasterize one at a time.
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

  final ffi.Pointer<ffi.Void> _state;
  final _bounds = calloc<ffi.Int32>(4);
  late final bounds = _bounds.asTypedList(4);
  ffi.Pointer<ffi.Int64> _profilePtr = ffi.nullptr;
  Int64List? _profileCounters;
  bool _disposed = false;

  Int64List? enableProfile({bool timing = false, bool stats = false}) {
    if (!fastlottieProfileEnabled) return null;
    if (_profilePtr == ffi.nullptr) {
      _profilePtr = calloc<ffi.Int64>(20);
      _profileCounters = _profilePtr.asTypedList(20);
    }
    final c = _profileCounters!;
    c.fillRange(0, c.length, 0);
    c[0] = (timing ? 1 : 0) | (stats ? 2 : 0);
    _denseSetProfile(_state, _profilePtr);
    return c;
  }

  void disableProfile() {
    if (_profilePtr != ffi.nullptr) {
      _denseSetProfile(_state, ffi.nullptr);
    }
  }

  int _points = 0, _contours = 0, _peakCells = 0;
  int borrowedDraws = 0, copiedDraws = 0;
  int _borrowedCells = 0, _borrowedWords = 0;
  bool get hasOversizedScratch =>
      _peakCells > 256 * 256 || _points > 8192 || _contours > 512;

  ffi.Pointer<ffi.Float> _x = ffi.nullptr, _y = ffi.nullptr;
  ffi.Pointer<ffi.Int32> _s = ffi.nullptr, _e = ffi.nullptr;
  late Float32List _xs, _ys;
  late Int32List _ss, _es;

  void _reservePointScratch(int needed) {
    if (needed <= _points) return;
    if (_points > 0) {
      malloc.free(_x);
      malloc.free(_y);
      _points = 0;
      _x = ffi.nullptr;
      _y = ffi.nullptr;
    }
    final nextCap = needed * 2;
    final nx = malloc<ffi.Float>(nextCap);
    final ffi.Pointer<ffi.Float> ny;
    try {
      ny = malloc<ffi.Float>(nextCap);
    } catch (_) {
      malloc.free(nx);
      rethrow;
    }
    _x = nx;
    _y = ny;
    _points = nextCap;
    _xs = _x.asTypedList(_points);
    _ys = _y.asTypedList(_points);
  }

  bool _uploadCopied(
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
    if (fastlottieTelemetryEnabled) copiedDraws++;
    _reservePointScratch(nv);
    if (nc > _contours) {
      if (_contours > 0) {
        malloc.free(_s);
        malloc.free(_e);
        _contours = 0;
        _s = ffi.nullptr;
        _e = ffi.nullptr;
      }
      final nextCap = nc * 2;
      final ns = malloc<ffi.Int32>(nextCap);
      final ffi.Pointer<ffi.Int32> ne;
      try {
        ne = malloc<ffi.Int32>(nextCap);
      } catch (_) {
        malloc.free(ns);
        rethrow;
      }
      _s = ns;
      _e = ne;
      _contours = nextCap;
      _ss = _s.asTypedList(_contours);
      _es = _e.asTypedList(_contours);
    }
    _xs.setRange(0, nv, vx);
    _ys.setRange(0, nv, vy);
    _ss.setRange(0, nc, s);
    _es.setRange(0, nc, e);
    if (fastlottieTelemetryEnabled) _geometryCopyBytes += nv * 8 + nc * 8;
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
    if (nv <= 1024 &&
        nc <= 128 &&
        x1 - x0 <= 384 &&
        y1 - y0 <= 384 &&
        nv * (x1 - x0 + y1 - y0 + 4) + cells <= 196608) {
      final words = ((x1 - x0 + 63) ~/ 64) * (y1 - y0);
      final reserved = cells <= _borrowedCells && words <= _borrowedWords;
      if (reserved || _denseReserve(_state, x1 - x0, y1 - y0) != 0) {
        if (!reserved) {
          if (fastlottieTelemetryEnabled) _kernelCalls++;
          if (cells > _borrowedCells) _borrowedCells = cells;
          if (words > _borrowedWords) _borrowedWords = words;
        }
        int n;
        while (true) {
          n = _denseBorrowed(
            _state,
            vx.address,
            vy.address,
            s.address,
            e.address,
            nv,
            nc,
            x0,
            y0,
            x1,
            y1,
            odd ? 1 : 0,
            out.ptr!,
            out.typedList.length ~/ 2,
            _bounds,
          );
          if (fastlottieTelemetryEnabled) _kernelCalls++;
          if (n != -1) break;
          final len = out.typedList.length;
          out.reallocate(len < 32 ? 32 : len * 2, 0);
        }
        if (n >= 0) {
          if (fastlottieTelemetryEnabled) borrowedDraws++;
          return n;
        }
      }
    }
    if (!_uploadCopied(vx, vy, s, e, nv, nc)) return -2;
    int n;
    while (true) {
      n = _denseRaster(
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
        out.typedList.length ~/ 2,
        _bounds,
      );
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (n != -1) break;
      final len = out.typedList.length;
      out.reallocate(len < 32 ? 32 : len * 2, 0);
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
    final target = dst.ptr;
    if (target == null ||
        nv < 2 ||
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
        stride <= 0 ||
        x0 < originX ||
        y0 < originY ||
        (out != null && out.ptr == null)) {
      return -2;
    }
    final dstLen = dst.typedList.length;
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144 ||
        (y1 - 1 - originY) * stride + (x1 - originX) > dstLen) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    final words = ((x1 - x0 + 63) ~/ 64) * (y1 - y0);
    final reserved = cells <= _borrowedCells && words <= _borrowedWords;
    if (!reserved && _denseReserve(_state, x1 - x0, y1 - y0) == 0) {
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      return -2;
    }
    if (!reserved) {
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (cells > _borrowedCells) _borrowedCells = cells;
      if (words > _borrowedWords) _borrowedWords = words;
    }
    if (nv <= 1024 &&
        nc <= 128 &&
        x1 - x0 <= 384 &&
        y1 - y0 <= 384 &&
        nv * (x1 - x0 + y1 - y0 + 4) + cells <= 196608) {
      int n;
      while (true) {
        n = _denseSolidBorrowed(
          _state,
          vx.address,
          vy.address,
          s.address,
          e.address,
          nv,
          nc,
          x0,
          y0,
          x1,
          y1,
          odd ? 1 : 0,
          out?.ptr ?? ffi.nullptr,
          out == null ? 0 : out.typedList.length ~/ 2,
          _bounds,
          target,
          dstLen,
          originX,
          originY,
          stride,
          color,
        );
        if (fastlottieTelemetryEnabled) _kernelCalls++;
        if (out == null || n != -1) break;
        final len = out.typedList.length;
        out.reallocate(len < 32 ? 32 : len * 2, 0);
      }
      if (n >= 0) {
        if (fastlottieTelemetryEnabled) borrowedDraws++;
        return n;
      }
    }
    if (!_uploadCopied(vx, vy, s, e, nv, nc)) return -2;
    int n;
    while (true) {
      n = _denseSolid(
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
        out?.ptr ?? ffi.nullptr,
        out == null ? 0 : out.typedList.length ~/ 2,
        _bounds,
        target,
        dstLen,
        originX,
        originY,
        stride,
        color,
      );
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (out == null || n != -1) break;
      final len = out.typedList.length;
      out.reallocate(len < 32 ? 32 : len * 2, 0);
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
  ) {
    final target = dst.ptr;
    if (target == null ||
        nv < 2 ||
        nv > 1024 ||
        nc <= 0 ||
        nc > 128 ||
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
        x1 - x0 > 512 ||
        y1 - y0 > 512 ||
        stride <= 0 ||
        x0 < originX ||
        y0 < originY) {
      return -2;
    }
    final dstLen = dst.typedList.length;
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144 ||
        nv * (x1 - x0 + y1 - y0 + 4) + cells > 524288 ||
        (y1 - 1 - originY) * stride + (x1 - originX) > dstLen) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    final words = ((x1 - x0 + 63) ~/ 64) * (y1 - y0);
    final reserved = cells <= _borrowedCells && words <= _borrowedWords;
    if (!reserved) {
      if (_denseReserve(_state, x1 - x0, y1 - y0) == 0) {
        if (fastlottieTelemetryEnabled) _kernelCalls++;
        return -2;
      }
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (cells > _borrowedCells) _borrowedCells = cells;
      if (words > _borrowedWords) _borrowedWords = words;
    }
    final n = _denseSolidXformBorrowed(
      _state,
      vx.address,
      vy.address,
      s.address,
      e.address,
      nv,
      nc,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      x0,
      y0,
      x1,
      y1,
      odd ? 1 : 0,
      target,
      dstLen,
      originX,
      originY,
      stride,
      color,
    );
    if (fastlottieTelemetryEnabled) {
      _kernelCalls++;
      if (n >= 0) borrowedDraws++;
    }
    return n;
  }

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
    final target = dst.ptr;
    if (target == null ||
        count <= 0 ||
        count > 128 ||
        count > pts.length ~/ 6 ||
        x0 < 0 ||
        y0 < 0 ||
        x0 >= x1 ||
        y0 >= y1 ||
        x1 > 65535 ||
        y1 > 65535 ||
        stride <= 0 ||
        x0 < originX ||
        y0 < originY) {
      return -2;
    }
    final dstLen = dst.typedList.length;
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144 ||
        (y1 - 1 - originY) * stride + (x1 - originX) > dstLen) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    final words = ((x1 - x0 + 63) ~/ 64) * (y1 - y0);
    final reserved = cells <= _borrowedCells && words <= _borrowedWords;
    if (!reserved && _denseReserve(_state, x1 - x0, y1 - y0) == 0) {
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      return -2;
    }
    if (!reserved) {
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (cells > _borrowedCells) _borrowedCells = cells;
      if (words > _borrowedWords) _borrowedWords = words;
    }
    final int res;
    if (x1 - x0 <= 512 && y1 - y0 <= 512) {
      res = _bezierFillSolidLeaf(
        _state,
        pts.address,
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
        target,
        dstLen,
        originX,
        originY,
        stride,
        color,
      );
    } else {
      final needed = count * 6;
      _reservePointScratch(needed);
      _xs.setRange(0, needed, pts);
      res = _bezierFillSolid(
        _state,
        _x,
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
        target,
        dstLen,
        originX,
        originY,
        stride,
        color,
      );
    }
    if (fastlottieTelemetryEnabled) {
      _kernelCalls++;
      if (res >= 0) borrowedDraws++;
    }
    return res;
  }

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
  ) {
    final target = dst.ptr;
    if (target == null ||
        vertices <= 0 ||
        vertices > 1024 ||
        contours <= 0 ||
        contours > 128 ||
        vertices > sx.length ||
        vertices > sy.length ||
        contours > starts.length ||
        contours > ends.length ||
        contours > closed.length ||
        scratch.length < vertices * 4 ||
        vertexCapacity <= 0 ||
        vertexCapacity > 8192 ||
        vertexCapacity > outX.length ||
        vertexCapacity > outY.length ||
        contourCapacity <= 0 ||
        contourCapacity > 256 ||
        contourCapacity > outStarts.length ||
        contourCapacity > outEnds.length ||
        x0 < 0 ||
        y0 < 0 ||
        x0 >= x1 ||
        y0 >= y1 ||
        x1 > 65535 ||
        y1 > 65535 ||
        x1 - x0 > 512 ||
        y1 - y0 > 512 ||
        stride <= 0 ||
        x0 < originX ||
        y0 < originY) {
      return -2;
    }
    final dstLen = dst.typedList.length;
    final cells = (x1 - x0) * (y1 - y0);
    if (cells > 262144 ||
        (y1 - 1 - originY) * stride + (x1 - originX) > dstLen) {
      return -2;
    }
    if (cells > _peakCells) _peakCells = cells;
    final words = ((x1 - x0 + 63) ~/ 64) * (y1 - y0);
    final reserved = cells <= _borrowedCells && words <= _borrowedWords;
    if (!reserved) {
      if (_denseReserve(_state, x1 - x0, y1 - y0) == 0) {
        if (fastlottieTelemetryEnabled) _kernelCalls++;
        return -2;
      }
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      if (cells > _borrowedCells) _borrowedCells = cells;
      if (words > _borrowedWords) _borrowedWords = words;
    }
    final res = _strokeXformSolidBorrowed(
      _state,
      sx.address,
      sy.address,
      vertices,
      starts.address,
      ends.address,
      closed.address,
      contours,
      hw,
      cap,
      join,
      miter,
      flatness,
      scratch.address,
      outX.address,
      outY.address,
      vertexCapacity,
      outStarts.address,
      outEnds.address,
      contourCapacity,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      x0,
      y0,
      x1,
      y1,
      target,
      dstLen,
      originX,
      originY,
      stride,
      color,
    );
    if (fastlottieTelemetryEnabled) {
      _kernelCalls++;
      if (res >= 0) borrowedDraws++;
    }
    return res;
  }

  void trimIfOversized({bool aggressive = false}) {
    // Tile replay can grow the shared plane entirely inside the C kernel.
    // During an explicit purge the Dart high-water mark may still be zero.
    final softCells = aggressive ? 0 : 256 * 256;
    if (aggressive || _peakCells > softCells) {
      _denseTrim(_state, softCells);
      _peakCells = 0;
      _borrowedCells = _borrowedWords = 0;
    }
    final softPoints = aggressive ? 0 : 8192;
    if (_points > softPoints) {
      malloc.free(_x);
      malloc.free(_y);
      _points = 0;
      _x = ffi.nullptr;
      _y = ffi.nullptr;
    }
    final softContours = aggressive ? 0 : 512;
    if (_contours > softContours) {
      malloc.free(_s);
      malloc.free(_e);
      _contours = 0;
      _s = ffi.nullptr;
      _e = ffi.nullptr;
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

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (identical(_shared, this)) {
      _shared = null;
      _users = 0;
    }
    if (_profilePtr != ffi.nullptr) {
      _denseSetProfile(_state, ffi.nullptr);
      calloc.free(_profilePtr);
      _profilePtr = ffi.nullptr;
      _profileCounters = null;
    }
    _denseFree(_state);
    calloc.free(_bounds);
    if (_points > 0) {
      malloc.free(_x);
      malloc.free(_y);
      _points = 0;
      _x = ffi.nullptr;
      _y = ffi.nullptr;
    }
    if (_contours > 0) {
      malloc.free(_s);
      malloc.free(_e);
      _contours = 0;
      _s = ffi.nullptr;
      _e = ffi.nullptr;
    }
  }
}

@ffi.Native<ffi.Pointer<ffi.Void> Function()>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_new',
)
external ffi.Pointer<ffi.Void> _tileNew();

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_free',
)
external void _tileFree(ffi.Pointer<ffi.Void> state);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Int64>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_set_profile',
  isLeaf: true,
)
external void _tileSetProfile(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Int64> counters,
);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_invalidate_temporal',
  isLeaf: true,
)
external void _tileInvalidateTemporal(ffi.Pointer<ffi.Void> state);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_begin_frame',
  isLeaf: true,
)
external int _tileBeginFrame(
  ffi.Pointer<ffi.Void> state,
  int width,
  int height,
  int temporalMode,
  int dstHasPrev,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
    ffi.Uint64,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_push_poly_xform',
  isLeaf: true,
)
external int _tilePushPolyXform(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> start,
  ffi.Pointer<ffi.Int32> end,
  int vertices,
  int contours,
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
  int odd,
  int color,
  int geomId,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_push_poly',
  isLeaf: true,
)
external int _tilePushPoly(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> start,
  ffi.Pointer<ffi.Int32> end,
  int vertices,
  int contours,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_push_bezier',
  isLeaf: true,
)
external int _tilePushBezier(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> pts,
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
  int color,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_push_stroke',
  isLeaf: true,
)
external int _tilePushStroke(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> sx,
  ffi.Pointer<ffi.Float> sy,
  int vertices,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  ffi.Pointer<ffi.Uint8> closed,
  int contours,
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
);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Void>, ffi.Int32, ffi.Int32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_trim',
  isLeaf: true,
)
external void _tileTrim(
  ffi.Pointer<ffi.Void> state,
  int maxPixels,
  int aggressive,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Uint32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_push_gradient',
  isLeaf: true,
)
external int _tilePushGradient(
  ffi.Pointer<ffi.Void> state,
  ffi.Pointer<ffi.Float> vx,
  ffi.Pointer<ffi.Float> vy,
  ffi.Pointer<ffi.Int32> starts,
  ffi.Pointer<ffi.Int32> ends,
  int vertices,
  int contours,
  int x0,
  int y0,
  int x1,
  int y1,
  int odd,
  ffi.Pointer<ffi.Uint32> lut,
  int lutIsStatic,
  int opacity,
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

@ffi.Native<ffi.Pointer<ffi.Uint8> Function(ffi.Pointer<ffi.Void>, ffi.Uint32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_batch_ptr',
  isLeaf: true,
)
external ffi.Pointer<ffi.Uint8> _tileBatchPtr(
  ffi.Pointer<ffi.Void> state,
  int minBytes,
);

@ffi.Native<
  ffi.Int32 Function(
    ffi.Pointer<ffi.Void>,
    ffi.Uint64,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Float>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_register_static_geom',
  isLeaf: true,
)
external int _tileRegisterStaticGeom(
  ffi.Pointer<ffi.Void> state,
  int geomId,
  ffi.Pointer<ffi.Float> x,
  ffi.Pointer<ffi.Float> y,
  ffi.Pointer<ffi.Int32> start,
  ffi.Pointer<ffi.Int32> end,
  int vertices,
  int contours,
);

@ffi.Native<ffi.Int32 Function(ffi.Pointer<ffi.Void>, ffi.Uint32)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_submit_batch',
  isLeaf: true,
)
external int _tileSubmitBatch(ffi.Pointer<ffi.Void> state, int bytes);

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Void>,
    ffi.Uint32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fl_tile_submit_and_flush',
  isLeaf: true,
)
external void _tileSubmitAndFlush(
  ffi.Pointer<ffi.Void> denseState,
  ffi.Pointer<ffi.Void> state,
  int batchBytes,
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int originX,
  int originY,
  int stride,
  int loadBackdrop,
  int isFinal,
);

final class NativeTileEngine {
  NativeTileEngine._(this._denseState, this._state);

  static NativeTileEngine? tryCreate([NativeCoverageWorkspace? coverage]) {
    if (!isSimdSupported || coverage == null) return null;
    final state = _tileNew();
    return state != ffi.nullptr
        ? NativeTileEngine._(coverage._state, state)
        : null;
  }

  final ffi.Pointer<ffi.Void> _denseState;
  final ffi.Pointer<ffi.Void> _state;
  bool _disposed = false;

  // Shared native batch buffer views (allocated lazily, zero per-frame allocs).
  Uint8List? _batchU8;
  Uint32List? _batchU32;
  Int32List? _batchI32;
  Uint64List? _batchU64;
  Float32List? _batchF32;
  Float64List? _batchF64;
  int _batchCap = 0;
  int _batchPos = 0;
  final Set<int> _registeredGeoms = <int>{};

  bool _validContours(Int32List s, Int32List e, int nc, int nv) {
    for (var k = 0; k < nc; k++) {
      final a = s[k];
      final b = e[k];
      if (a < 0 || b < a || b > nv) return false;
    }
    return true;
  }

  bool _ensureBatchSpace(int need) {
    if (need > 0x40000000) return false;
    if (_batchPos + need <= _batchCap && _batchU8 != null) return true;
    if (_batchPos > 0) {
      final res = _tileSubmitBatch(_state, _batchPos);
      if (fastlottieTelemetryEnabled) _kernelCalls++;
      _batchPos = 0;
      if (res < 0) return false;
      if (need <= _batchCap && _batchU8 != null) return true;
    }
    var req = _batchCap == 0 ? 65536 : _batchCap;
    while (req < need) {
      req <<= 1;
    }
    final ptr = _tileBatchPtr(_state, req);
    if (ptr == ffi.nullptr) return false;
    _batchCap = req;
    _batchU8 = ptr.asTypedList(req);
    _batchU32 = ptr.cast<ffi.Uint32>().asTypedList(req >> 2);
    _batchI32 = ptr.cast<ffi.Int32>().asTypedList(req >> 2);
    _batchU64 = ptr.cast<ffi.Uint64>().asTypedList(req >> 3);
    _batchF32 = ptr.cast<ffi.Float>().asTypedList(req >> 2);
    _batchF64 = ptr.cast<ffi.Double>().asTypedList(req >> 3);
    return true;
  }

  void _flushBatchOnly() {
    if (_batchPos <= 0) return;
    _tileSubmitBatch(_state, _batchPos);
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    _batchPos = 0;
  }

  void attachProfileFrom(NativeCoverageWorkspace? coverage) {
    if (!fastlottieProfileEnabled) return;
    _tileSetProfile(_state, coverage?._profilePtr ?? ffi.nullptr);
  }

  void detachProfile() {
    if (!fastlottieProfileEnabled) return;
    _tileSetProfile(_state, ffi.nullptr);
  }

  void invalidateTemporal() {
    _batchPos = 0;
    _tileInvalidateTemporal(_state);
  }

  void trimIfOversized({bool aggressive = false}) {
    if (aggressive) {
      _batchPos = 0;
      _batchCap = 0;
      _batchU8 = null;
      _batchU32 = null;
      _batchI32 = null;
      _batchU64 = null;
      _batchF32 = null;
      _batchF64 = null;
      _registeredGeoms.clear();
    }
    _tileTrim(_state, 256 * 256, aggressive ? 1 : 0);
  }

  bool beginFrame(
    int width,
    int height, {
    required bool temporalMode,
    required bool dstHasPrev,
  }) {
    _batchPos = 0;
    final res = _tileBeginFrame(
      _state,
      width,
      height,
      temporalMode ? 1 : 0,
      dstHasPrev ? 1 : 0,
    );
    if (res == 2) {
      _registeredGeoms.clear();
    }
    return res != 0;
  }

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
  ]) {
    if (nv < 2 ||
        nc <= 0 ||
        nv > vx.length ||
        nv > vy.length ||
        nc > s.length ||
        nc > e.length ||
        !_validContours(s, e, nc, nv)) {
      return -2;
    }
    if (geomId != 0) {
      if (!_registeredGeoms.contains(geomId)) {
        final reg = _tileRegisterStaticGeom(
          _state,
          geomId,
          vx.address,
          vy.address,
          s.address,
          e.address,
          nv,
          nc,
        );
        if (fastlottieTelemetryEnabled) _kernelCalls++;
        if (reg == 2) {
          _registeredGeoms.clear();
          _registeredGeoms.add(geomId);
        } else if (reg == 1) {
          _registeredGeoms.add(geomId);
        } else {
          geomId = 0;
        }
      }
      if (geomId != 0 && _ensureBatchSpace(80)) {
        final pos = _batchPos;
        final w = pos >> 2;
        final d = pos >> 3;
        final u = _batchU32!;
        final i = _batchI32!;
        final f64 = _batchF64!;
        u[w] = 5 | (odd ? 0x100 : 0);
        u[w + 1] = color;
        i[w + 2] = x0;
        i[w + 3] = y0;
        i[w + 4] = x1;
        i[w + 5] = y1;
        _batchU64![d + 3] = geomId;
        f64[d + 4] = ma;
        f64[d + 5] = mb;
        f64[d + 6] = mc;
        f64[d + 7] = md;
        f64[d + 8] = mtx;
        f64[d + 9] = mty;
        _batchPos = pos + 80;
        return 0;
      }
    }
    _flushBatchOnly();
    final res = _tilePushPolyXform(
      _state,
      vx.address,
      vy.address,
      s.address,
      e.address,
      nv,
      nc,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      x0,
      y0,
      x1,
      y1,
      odd ? 1 : 0,
      color,
      geomId,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return res;
  }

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
  ) {
    if (nv < 2 ||
        nc <= 0 ||
        nv > vx.length ||
        nv > vy.length ||
        nc > s.length ||
        nc > e.length ||
        !_validContours(s, e, nc, nv)) {
      return -2;
    }
    final payloadBytes = nv * 8 + nc * 8;
    final recBytes = 32 + ((payloadBytes + 7) & ~7);
    if (_ensureBatchSpace(recBytes)) {
      final pos = _batchPos;
      final w = pos >> 2;
      final u = _batchU32!;
      final i = _batchI32!;
      final f32 = _batchF32!;
      u[w] = 1 | (odd ? 0x100 : 0);
      u[w + 1] = color;
      i[w + 2] = x0;
      i[w + 3] = y0;
      i[w + 4] = x1;
      i[w + 5] = y1;
      i[w + 6] = nv;
      i[w + 7] = nc;
      var fOff = (pos + 32) >> 2;
      f32.setRange(fOff, fOff + nv, vx);
      fOff += nv;
      f32.setRange(fOff, fOff + nv, vy);
      fOff += nv;
      i.setRange(fOff, fOff + nc, s);
      fOff += nc;
      i.setRange(fOff, fOff + nc, e);
      _batchPos = pos + recBytes;
      return 0;
    }
    _flushBatchOnly();
    final res = _tilePushPoly(
      _state,
      vx.address,
      vy.address,
      s.address,
      e.address,
      nv,
      nc,
      x0,
      y0,
      x1,
      y1,
      odd ? 1 : 0,
      color,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return res;
  }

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
  ) {
    if (count <= 0 || count > 128 || count > pts.length ~/ 6) return -2;
    final ptFloats = count * 6;
    final payloadBytes = ptFloats * 4;
    final recBytes = 88 + ((payloadBytes + 7) & ~7);
    if (_ensureBatchSpace(recBytes)) {
      final pos = _batchPos;
      final w = pos >> 2;
      final d = pos >> 3;
      final u = _batchU32!;
      final i = _batchI32!;
      final f64 = _batchF64!;
      u[w] = 2 | (odd ? 0x100 : 0) | (closingCurve ? 0x10000 : 0);
      u[w + 1] = color;
      i[w + 2] = x0;
      i[w + 3] = y0;
      i[w + 4] = x1;
      i[w + 5] = y1;
      i[w + 6] = count;
      i[w + 7] = 0;
      f64[d + 4] = ma;
      f64[d + 5] = mb;
      f64[d + 6] = mc;
      f64[d + 7] = md;
      f64[d + 8] = mtx;
      f64[d + 9] = mty;
      f64[d + 10] = flatnessSq;
      final fOff = (pos + 88) >> 2;
      _batchF32!.setRange(fOff, fOff + ptFloats, pts);
      _batchPos = pos + recBytes;
      return 0;
    }
    _flushBatchOnly();
    final res = _tilePushBezier(
      _state,
      pts.address,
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
      color,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return res;
  }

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
  ) {
    if (vertices <= 0 ||
        vertices > 1024 ||
        contours <= 0 ||
        contours > 128 ||
        vertices > sx.length ||
        vertices > sy.length ||
        contours > starts.length ||
        contours > ends.length ||
        contours > closed.length ||
        scratch.length < vertices * 4 ||
        vertexCapacity <= 0 ||
        vertexCapacity > 8192 ||
        vertexCapacity > outX.length ||
        vertexCapacity > outY.length ||
        contourCapacity <= 0 ||
        contourCapacity > 256 ||
        contourCapacity > outStarts.length ||
        contourCapacity > outEnds.length ||
        !_validContours(starts, ends, contours, vertices)) {
      return -2;
    }
    final payloadBytes = vertices * 8 + contours * 9;
    final recBytes = 104 + ((payloadBytes + 7) & ~7);
    if (_ensureBatchSpace(recBytes)) {
      final pos = _batchPos;
      final w = pos >> 2;
      final d = pos >> 3;
      final u = _batchU32!;
      final i = _batchI32!;
      final f32 = _batchF32!;
      final f64 = _batchF64!;
      final capJoin = (cap & 0xF) | ((join & 0xF) << 4);
      u[w] = 3 | (capJoin << 8);
      u[w + 1] = color;
      i[w + 2] = x0;
      i[w + 3] = y0;
      i[w + 4] = x1;
      i[w + 5] = y1;
      i[w + 6] = vertices;
      i[w + 7] = contours;
      f64[d + 4] = ma;
      f64[d + 5] = mb;
      f64[d + 6] = mc;
      f64[d + 7] = md;
      f64[d + 8] = mtx;
      f64[d + 9] = mty;
      f64[d + 10] = hw;
      f64[d + 11] = miter;
      f64[d + 12] = flatness;
      var fOff = (pos + 104) >> 2;
      f32.setRange(fOff, fOff + vertices, sx);
      fOff += vertices;
      f32.setRange(fOff, fOff + vertices, sy);
      fOff += vertices;
      i.setRange(fOff, fOff + contours, starts);
      fOff += contours;
      i.setRange(fOff, fOff + contours, ends);
      final bOff = (fOff + contours) << 2;
      _batchU8!.setRange(bOff, bOff + contours, closed);
      _batchPos = pos + recBytes;
      return 0;
    }
    _flushBatchOnly();
    final res = _tilePushStroke(
      _state,
      sx.address,
      sy.address,
      vertices,
      starts.address,
      ends.address,
      closed.address,
      contours,
      hw,
      cap,
      join,
      miter,
      flatness,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      x0,
      y0,
      x1,
      y1,
      color,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return res;
  }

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
  ) {
    if (count <= 0 || count > 128 || count > pts.length ~/ 6) return -2;
    final ptFloats = count * 6;
    final payloadBytes = ptFloats * 4;
    final recBytes = 104 + ((payloadBytes + 7) & ~7);
    if (_ensureBatchSpace(recBytes)) {
      final pos = _batchPos;
      final w = pos >> 2;
      final d = pos >> 3;
      final u = _batchU32!;
      final i = _batchI32!;
      final f64 = _batchF64!;
      final capJoin = (cap & 0xF) | ((join & 0xF) << 4);
      u[w] = 6 | (capJoin << 8) | (closingCurve ? 0x10000 : 0);
      u[w + 1] = color;
      i[w + 2] = x0;
      i[w + 3] = y0;
      i[w + 4] = x1;
      i[w + 5] = y1;
      i[w + 6] = count;
      i[w + 7] = 0;
      f64[d + 4] = ma;
      f64[d + 5] = mb;
      f64[d + 6] = mc;
      f64[d + 7] = md;
      f64[d + 8] = mtx;
      f64[d + 9] = mty;
      f64[d + 10] = hw;
      f64[d + 11] = miter;
      f64[d + 12] = flatness;
      final fOff = (pos + 104) >> 2;
      _batchF32!.setRange(fOff, fOff + ptFloats, pts);
      _batchPos = pos + recBytes;
      return 0;
    }
    return -2;
  }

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
  ) {
    final lutPtr = lut.ptr;
    if (lutPtr == null ||
        nv < 2 ||
        nc <= 0 ||
        nv > vx.length ||
        nv > vy.length ||
        nc > s.length ||
        nc > e.length ||
        lut.typedList.length < 1024 ||
        !_validContours(s, e, nc, nv)) {
      return -2;
    }
    if (lutIsStatic) {
      final payloadBytes = nv * 8 + nc * 8;
      final recBytes = 120 + ((payloadBytes + 7) & ~7);
      if (_ensureBatchSpace(recBytes)) {
        final pos = _batchPos;
        final w = pos >> 2;
        final d = pos >> 3;
        final u = _batchU32!;
        final i = _batchI32!;
        final f32 = _batchF32!;
        final f64 = _batchF64!;
        u[w] = 4 | (odd ? 0x100 : 0) | (radial ? 0x10000 : 0);
        u[w + 1] = opacity;
        i[w + 2] = x0;
        i[w + 3] = y0;
        i[w + 4] = x1;
        i[w + 5] = y1;
        i[w + 6] = nv;
        i[w + 7] = nc;
        _batchU64![d + 4] = lutPtr.address;
        f64[d + 5] = ia;
        f64[d + 6] = ib;
        f64[d + 7] = ic;
        f64[d + 8] = id;
        f64[d + 9] = itx;
        f64[d + 10] = ity;
        f64[d + 11] = sx;
        f64[d + 12] = sy;
        f64[d + 13] = ex;
        f64[d + 14] = ey;
        var fOff = (pos + 120) >> 2;
        f32.setRange(fOff, fOff + nv, vx);
        fOff += nv;
        f32.setRange(fOff, fOff + nv, vy);
        fOff += nv;
        i.setRange(fOff, fOff + nc, s);
        fOff += nc;
        i.setRange(fOff, fOff + nc, e);
        _batchPos = pos + recBytes;
        return 0;
      }
    }
    _flushBatchOnly();
    final res = _tilePushGradient(
      _state,
      vx.address,
      vy.address,
      s.address,
      e.address,
      nv,
      nc,
      x0,
      y0,
      x1,
      y1,
      odd ? 1 : 0,
      lutPtr,
      lutIsStatic ? 1 : 0,
      opacity,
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
    if (fastlottieTelemetryEnabled) _kernelCalls++;
    return res;
  }

  void flush(
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride, {
    required bool loadBackdrop,
    required bool isFinal,
  }) {
    final target = dst.ptr;
    if (target == null) {
      _batchPos = 0;
      return;
    }
    final batchBytes = _batchPos;
    _batchPos = 0;
    _tileSubmitAndFlush(
      _denseState,
      _state,
      batchBytes,
      target,
      dst.typedList.length,
      originX,
      originY,
      stride,
      loadBackdrop ? 1 : 0,
      isFinal ? 1 : 0,
    );
    if (fastlottieTelemetryEnabled) _kernelCalls++;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _batchPos = 0;
    _batchCap = 0;
    _batchU8 = null;
    _batchU32 = null;
    _batchI32 = null;
    _batchU64 = null;
    _batchF32 = null;
    _batchF64 = null;
    _registeredGeoms.clear();
    _tileFree(_state);
  }
}

@ffi.Native<
  ffi.Void Function(
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Int32,
    ffi.Pointer<ffi.Uint32>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Double,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Uint32,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastvector_image_spans_v2',
  isLeaf: true,
)
external void _nativeImageSpans(
  ffi.Pointer<ffi.Uint32> dst,
  int dstLen,
  int dstStride,
  ffi.Pointer<ffi.Int32> spans,
  int spanCount,
  ffi.Pointer<ffi.Uint32> src,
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
);

@ffi.Native<
  ffi.Pointer<ffi.Uint32> Function(
    ffi.Pointer<ffi.Uint8>,
    ffi.Int32,
    ffi.Int32,
    ffi.Int32,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
    ffi.Pointer<ffi.Int32>,
  )
>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastvector_decode_image',
  isLeaf: true,
)
external ffi.Pointer<ffi.Uint32> _nativeDecodeImage(
  ffi.Pointer<ffi.Uint8> bytes,
  int byteLen,
  int maxDimension,
  int maxPixels,
  ffi.Pointer<ffi.Int32> outW,
  ffi.Pointer<ffi.Int32> outH,
  ffi.Pointer<ffi.Int32> outOpaque,
);

@ffi.Native<ffi.Void Function(ffi.Pointer<ffi.Uint32>)>(
  assetId: 'package:fastvector/fastvector_simd.dart',
  symbol: 'fastvector_free_decoded_image',
  isLeaf: true,
)
external void _nativeFreeDecodedImage(ffi.Pointer<ffi.Uint32> pixels);

bool get isNativeImageSupported => isSimdSupported;

bool get isNativeImageDecodeSupported => isSimdSupported;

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
) {
  if (!isSimdSupported ||
      count <= 0 ||
      stride <= 0 ||
      srcW <= 0 ||
      srcH <= 0 ||
      srcStride < srcW ||
      count * 2 > spans.typedList.length ||
      (srcH - 1) * srcStride + srcW > src.typedList.length ||
      !ia.isFinite ||
      !ib.isFinite ||
      !ic.isFinite ||
      !id.isFinite ||
      !itx.isFinite ||
      !ity.isFinite) {
    return false;
  }
  final d = dst.ptr;
  final s = spans.ptr;
  final p = src.ptr;
  if (d == null || s == null || p == null) return false;
  _nativeImageSpans(
    d,
    dst.typedList.length,
    stride,
    s,
    count,
    p,
    srcW,
    srcH,
    srcStride,
    ia,
    ib,
    ic,
    id,
    itx,
    ity,
    tileX,
    tileY,
    filterMode,
    opacity,
  );
  if (fastlottieTelemetryEnabled) _kernelCalls++;
  return true;
}

(int width, int height, Uint32List pixels, bool isOpaque)? nativeDecodeImage(
  Uint8List bytes, {
  int maxDimension = 4096,
  int maxPixels = 16 * 1024 * 1024,
}) {
  if (!isSimdSupported || bytes.isEmpty) return null;
  final inBuf = malloc.allocate<ffi.Uint8>(bytes.length);
  final outMeta = malloc.allocate<ffi.Int32>(3 * ffi.sizeOf<ffi.Int32>());
  try {
    inBuf.asTypedList(bytes.length).setAll(0, bytes);
    final rawPtr = _nativeDecodeImage(
      inBuf,
      bytes.length,
      maxDimension,
      maxPixels,
      outMeta,
      outMeta + 1,
      outMeta + 2,
    );
    if (rawPtr == ffi.nullptr) return null;
    try {
      final w = outMeta[0];
      final h = outMeta[1];
      final opaque = outMeta[2] != 0;
      if (w <= 0 || h <= 0) return null;
      final count = w * h;
      final outPixels = Uint32List.fromList(rawPtr.asTypedList(count));
      return (w, h, outPixels, opaque);
    } finally {
      _nativeFreeDecodedImage(rawPtr);
    }
  } finally {
    malloc.free(inBuf);
    malloc.free(outMeta);
  }
}
