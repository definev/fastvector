import 'dart:typed_data';

import '../geometry/raster_geometry.dart';
import '../platform/geometry_kernel_stub.dart'
    if (dart.library.ffi) '../platform/geometry_kernel_io.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import '../platform/telemetry.dart';
import 'raster_profiler.dart';
import 'scanline_rasterizer.dart';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Reuses native coverage, tile and Dart scanline storage across draws.
final class SoftwareVectorWorkspace {
  SoftwareVectorWorkspace({
    this.initialHeight = 256,
    bool preferNative = true,
    bool nativeStroke = true,
    bool temporalTiles = true,
  }) : preferNative = preferNative && isSimdSupported,
       temporalTiles =
           temporalTiles && preferNative && isSimdSupported && !_isWeb,
       nativeStroke =
           nativeStroke && preferNative && isSimdSupported && !_isWeb;

  final int initialHeight;
  final bool preferNative;
  final bool temporalTiles;
  final bool nativeStroke;
  RasterProfiler? profiler;
  int borrowedCoverageDraws = 0;
  int copiedCoverageDraws = 0;
  int fusedFillDraws = 0;
  int fusedNativeSolidDraws = 0;
  int nativeMatteComposites = 0;
  bool usedLargeNativeGeometry = false;

  bool _triedNative = false;
  bool _triedTile = false;
  NativeCoverageWorkspace? _coverage;
  NativeTileEngine? _tiles;
  FtScanlineRasterizer? _scanline;
  Float64Scratch? _strokeNativeScratch;

  @pragma('vm:prefer-inline')
  Float64Scratch get strokeNativeScratch =>
      _strokeNativeScratch ??= Float64Scratch();

  @pragma('vm:prefer-inline')
  NativeCoverageWorkspace? get nativeCoverage {
    if (!_triedNative && preferNative) {
      _triedNative = true;
      _coverage = NativeCoverageWorkspace.acquire();
    }
    return _coverage;
  }

  @pragma('vm:prefer-inline')
  NativeTileEngine? get tileEngine {
    if (!_triedTile && temporalTiles) {
      _triedTile = true;
      _tiles = NativeTileEngine.tryCreate(nativeCoverage);
    }
    return _tiles;
  }

  @pragma('vm:prefer-inline')
  NativeTileEngine? get activeTileEngine => _tiles;

  void trimScratch({bool aggressive = false}) {
    final native = _coverage;
    if (native != null && (aggressive || native.hasOversizedScratch)) {
      native.trimIfOversized(aggressive: aggressive);
    }
    _tiles?.trimIfOversized(aggressive: aggressive);
    if (aggressive) {
      _scanline = null;
      _strokeNativeScratch = null;
    } else {
      _scanline?.trimIfOversized();
      _strokeNativeScratch?.trimIfOversized();
    }
  }

  void dispose() {
    _tiles?.dispose();
    _tiles = null;
    _coverage?.release();
    _coverage = null;
    _triedTile = true;
    _triedNative = true;
    _scanline = null;
    _strokeNativeScratch = null;
  }

  @pragma('vm:prefer-inline')
  void rasterize(
    PolyPath path,
    bool evenOdd,
    RleSpans out,
    int x0,
    int y0,
    int x1,
    int y1,
  ) {
    final native = nativeCoverage;
    if (native != null) {
      if (path.vertexCount > 4096 || path.contourCount > 256) {
        usedLargeNativeGeometry = true;
      }
      final borrowed = fastlottieTelemetryEnabled ? native.borrowedDraws : 0;
      final copied = fastlottieTelemetryEnabled ? native.copiedDraws : 0;
      final n = native.raster(
        path.vx,
        path.vy,
        path.contourStart,
        path.contourEnd,
        path.vertexCount,
        path.contourCount,
        evenOdd,
        x0,
        y0,
        x1,
        y1,
        out.buffer,
      );
      if (fastlottieTelemetryEnabled) {
        borrowedCoverageDraws += native.borrowedDraws - borrowed;
        copiedCoverageDraws += native.copiedDraws - copied;
      }
      if (n >= 0) {
        final bounds = native.bounds;
        out
          ..spanCount = n
          ..minX = bounds[0]
          ..minY = bounds[1]
          ..maxX = bounds[2]
          ..maxY = bounds[3];
        return;
      }
    }
    if (fastlottieProfileEnabled) {
      final p = profiler;
      if (p != null && p.analyzeStructure) p.dartScanlineFallbacks++;
    }
    (_scanline ??= FtScanlineRasterizer(
      initialHeight,
    )).rasterizePolyPath(path, evenOdd, out, x0, y0, x1, y1);
  }

  @pragma('vm:prefer-inline')
  bool rasterizeSolid(
    PolyPath path,
    bool evenOdd,
    RleSpans? out,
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
    final native = nativeCoverage;
    if (native == null || color == 0) {
      return false;
    }
    if (path.vertexCount > 4096 || path.contourCount > 256) {
      usedLargeNativeGeometry = true;
    }
    final borrowed = fastlottieTelemetryEnabled ? native.borrowedDraws : 0;
    final copied = fastlottieTelemetryEnabled ? native.copiedDraws : 0;
    final n = native.rasterSolid(
      path.vx,
      path.vy,
      path.contourStart,
      path.contourEnd,
      path.vertexCount,
      path.contourCount,
      evenOdd,
      x0,
      y0,
      x1,
      y1,
      out?.buffer,
      dst,
      originX,
      originY,
      stride,
      color,
    );
    if (fastlottieTelemetryEnabled) {
      borrowedCoverageDraws += native.borrowedDraws - borrowed;
      copiedCoverageDraws += native.copiedDraws - copied;
    }
    if (n < 0) return false;
    if (out != null) {
      final bounds = native.bounds;
      out
        ..spanCount = n
        ..minX = bounds[0]
        ..minY = bounds[1]
        ..maxX = bounds[2]
        ..maxY = bounds[3];
    }
    if (fastlottieTelemetryEnabled) fusedNativeSolidDraws++;
    return true;
  }

  @pragma('vm:prefer-inline')
  bool rasterizeSolidTransformed(
    PolyPath localPath,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    bool evenOdd,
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
    final native = nativeCoverage;
    if (native == null || localPath.contourCount == 0 || color == 0) {
      return false;
    }
    final borrowed = fastlottieTelemetryEnabled ? native.borrowedDraws : 0;
    final n = native.rasterSolidTransformed(
      localPath.vx,
      localPath.vy,
      localPath.contourStart,
      localPath.contourEnd,
      localPath.vertexCount,
      localPath.contourCount,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      evenOdd,
      x0,
      y0,
      x1,
      y1,
      dst,
      originX,
      originY,
      stride,
      color,
    );
    if (fastlottieTelemetryEnabled) {
      borrowedCoverageDraws += native.borrowedDraws - borrowed;
    }
    if (n < 0) return false;
    if (fastlottieTelemetryEnabled) fusedNativeSolidDraws++;
    return true;
  }

  @pragma('vm:prefer-inline')
  bool bezierFillSolid(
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
    bool evenOdd,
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
    final native = nativeCoverage;
    if (native == null || color == 0) return false;
    final borrowed = fastlottieTelemetryEnabled ? native.borrowedDraws : 0;
    final n = native.bezierFillSolid(
      pts,
      count,
      closingCurve,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      flatnessSq,
      evenOdd,
      x0,
      y0,
      x1,
      y1,
      dst,
      originX,
      originY,
      stride,
      color,
    );
    if (fastlottieTelemetryEnabled) {
      borrowedCoverageDraws += native.borrowedDraws - borrowed;
    }
    if (n < 0) return false;
    if (fastlottieTelemetryEnabled) {
      fusedFillDraws++;
      fusedNativeSolidDraws++;
    }
    return true;
  }

  @pragma('vm:prefer-inline')
  bool strokeFillSolid(
    PolyPath localPath,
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
    NativePixelBuffer dst,
    int originX,
    int originY,
    int stride,
    int color,
    PolyPath strokeOutput,
  ) {
    final native = nativeCoverage;
    if (native == null ||
        !nativeStroke ||
        color == 0 ||
        localPath.vertexCount == 0 ||
        localPath.vertexCount > nativeStrokePointLimit ||
        localPath.contourCount == 0 ||
        localPath.contourCount > nativeStrokeContourLimit) {
      return false;
    }
    final scratch = (_strokeNativeScratch ??= Float64Scratch()).ensure(
      localPath.vertexCount * 4,
    );
    final out = strokeOutput..clear();
    out.ensureContourCapacity(localPath.contourCount * 2);
    final borrowed = fastlottieTelemetryEnabled ? native.borrowedDraws : 0;
    while (true) {
      final vCap = out.vx.length < nativeStrokeOutputLimit
          ? out.vx.length
          : nativeStrokeOutputLimit;
      final cCap = out.contourStart.length < 256
          ? out.contourStart.length
          : 256;
      final res = native.strokeFillSolid(
        localPath.vx,
        localPath.vy,
        localPath.vertexCount,
        localPath.contourStart,
        localPath.contourEnd,
        localPath.contourClosed,
        localPath.contourCount,
        hw,
        cap,
        join,
        miter,
        flatness,
        scratch,
        out.vx,
        out.vy,
        vCap,
        out.contourStart,
        out.contourEnd,
        cCap,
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
        dst,
        originX,
        originY,
        stride,
        color,
      );
      if (res >= 0) {
        if (fastlottieTelemetryEnabled) {
          borrowedCoverageDraws += native.borrowedDraws - borrowed;
          fusedNativeSolidDraws++;
        }
        return true;
      }
      if (res != -1 || out.vx.length >= nativeStrokeOutputLimit) {
        return false;
      }
      out.ensureVertexCapacity(out.vx.length + 1);
    }
  }

  @pragma('vm:prefer-inline')
  bool rasterizeSolidDart(
    PolyPath path,
    bool evenOdd,
    int x0,
    int y0,
    int x1,
    int y1,
    Uint32List dst,
    int originX,
    int originY,
    int stride,
    int color,
  ) => (_scanline ??= FtScanlineRasterizer(initialHeight))
      .rasterizePolyPathSolid(
        path,
        evenOdd,
        x0,
        y0,
        x1,
        y1,
        dst,
        originX,
        originY,
        stride,
        color,
      );
}
