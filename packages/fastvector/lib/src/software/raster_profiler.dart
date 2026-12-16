import 'dart:math' as math;
import 'dart:typed_data';

import '../platform/geometry_kernel_stub.dart'
    if (dart.library.ffi) '../platform/geometry_kernel_io.dart';
import '../platform/simd_stub.dart'
    if (dart.library.ffi) '../platform/simd_io.dart'
    if (dart.library.js_interop) '../platform/simd_wasm.dart';
import 'software_workspace.dart';

/// Snapshot of a single drawn style in a frame, used to measure frame-to-frame
/// temporal coherence (integer shift, fractional shift, color-only, static geom).
final class _StyleFrameSnap {
  const _StyleFrameSnap({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.tx,
    required this.ty,
    required this.paintSig,
    required this.alpha,
    required this.isStaticGeom,
  });

  final double a, b, c, d, tx, ty;
  final int paintSig;
  final int alpha;
  final bool isStaticGeom;
}

/// Standardized opt-in profiler for software rasterizer stage timings,
/// draw-path / primitive census, raster sparsity, overdraw / tile occlusion,
/// and frame-to-frame temporal coherence.
///
/// Only active when compiled with `-DFASTLOTTIE_PROFILE=true` and attached to a
/// [SoftwareVectorWorkspace]. When [fastlottieProfileEnabled] is `false`, all call
/// sites are dead-code eliminated at compile time.
final class RasterProfiler {
  RasterProfiler({
    this.measureTiming = false,
    this.analyzeStructure = false,
    this.analyzePixels = false,
    this.analyzeTemporal = false,
  }) {
    if (measureTiming) {
      _clock.start();
    }
  }

  final bool measureTiming;
  final bool analyzeStructure;
  final bool analyzePixels;
  final bool analyzeTemporal;

  final Stopwatch _clock = Stopwatch();
  int get clockFrequency => _clock.frequency;
  int nowTicks() => _clock.elapsedTicks;

  // --- Disjoint Dart stage tick accumulators (Pass 2: measureTiming) ---
  int framesMeasured = 0;
  int totalFrameTicks = 0;
  int clearTicks = 0;
  int geoPrepTicks =
      0; // _prepareStylePolygon + _staticPolyline + _rasterBooleanSources
  int geoStrokeTicks = 0; // sub-bucket of geoPrepTicks
  int geoFlattenTicks = 0; // sub-bucket of geoPrepTicks
  int geoDashTicks = 0; // sub-bucket of geoPrepTicks
  int geoXformCopyTicks = 0; // sub-bucket of geoPrepTicks
  int gradLutTicks = 0;
  int ffiSolidXformTicks =
      0; // Dart wall time around _rasterizeSolidTransformed
  int ffiBezierSolidTicks = 0; // Dart wall time around _bezierFillSolid
  int ffiSolidTicks = 0; // Dart wall time around _rasterizeSolid
  int dartSolidTicks = 0; // Dart wall time around _rasterizeSolidDart
  int rasterSpansTicks = 0; // Dart wall time around _rasterize (native or Dart)
  int rleIntersectTicks = 0; // Dart wall time around RleSpans.intersect
  int solidBlendTicks = 0; // fillSolidSpans / blendSolidSpans
  int gradBlendTicks = 0; // nativeGradientSpans / SwarBlender gradient
  int complexCompositeTicks =
      0; // matte/blendMode/mask offscreen clear & composite

  // --- C-side sub-stage counters (populated from NativeCoverageWorkspace) ---
  Int64List? _cCounters;
  int cEdgeNs = 0;
  int cSweepNs = 0;
  int cCallsXformSolid = 0;
  int cCallsBezierSolid = 0;
  int cCallsSolidBorrowed = 0;
  int cCallsSolidUnbounded = 0;
  int cCallsSpansBorrowed = 0;
  int cCallsSpansUnbounded = 0;
  int cBboxCells = 0;
  int cTouchedRows = 0;
  int cTouchedCells = 0;
  int cOpaqueSweepCalls = 0;
  int cTranslucentSweepCalls = 0;
  int cInteriorPixels = 0;
  int cInteriorRuns = 0;
  int cTiles4x4Edge = 0;
  int cTiles4x4Solid = 0;
  int cSpansEmitted = 0;

  // --- Structural / Draw-path / Primitive / FFI counters (Pass 3) ---
  int stylesVisited = 0;
  int stylesCulledOpacity = 0;
  int stylesCulledBounds = 0;
  int stylesDrawn = 0;

  int pathStaticXformFused = 0;
  int pathDynBezierFused = 0;
  int pathSolidFused = 0;
  int pathSolidSpans = 0;
  int pathGradLinear = 0;
  int pathGradRadial = 0;
  int pathGradFocal = 0;
  int pathStroke = 0;
  int pathBooleanFill = 0;
  int pathClippedMask = 0;
  int pathNonNormalBlend = 0;
  int complexMatteLayers = 0;
  int complexBlendLayers = 0;

  int primBezier = 0;
  int primRectAxisAligned = 0;
  int primRectRotated = 0;
  int primEllipse = 0;
  int primPolyStar = 0;
  int primTrim = 0;
  int primDash = 0;

  int ffiCoverageCalls = 0;
  int ffiSimdCalls = 0;
  int ffiGeometryCalls = 0;
  int ffiStrokeCalls = 0;
  int nativeBorrowedDraws = 0;
  int nativeCopiedDraws = 0;
  int dartScanlineFallbacks = 0;

  // --- Pixel Overdraw & 16x16 Tile Occlusion (Pass 3, analyzePixels) ---
  NativePixelBuffer? _rootDst;
  int _rootW = 0;
  int _rootH = 0;
  Uint32List? _shadowPixels;
  Uint16List? _liveWrites;
  Int32List? _tileLiveDraws;
  int _tilesX16 = 0;
  int _tilesY16 = 0;

  int totalCanvasPixels = 0;
  int finalNonZeroPixels = 0;
  int totalPixelWrites = 0;
  int occludedPixelWrites = 0;
  int tile16DrawEvents = 0;
  int tile16OccludedDrawEvents = 0;

  // --- Temporal Coherence across consecutive frames f -> f+1 ---
  Map<Object, List<_StyleFrameSnap>>? _prevStyleSnaps;
  Map<Object, List<_StyleFrameSnap>> _curStyleSnaps = {};
  Uint32List? _prevFramePixels;
  int _prevFrameW = 0;
  int _prevFrameH = 0;

  int temporalFramePairs = 0;
  int temporalStyleTotal = 0;
  int temporalStyleExactSame = 0;
  int temporalStyleColorAlphaOnly = 0;
  int temporalStyleIntTranslate = 0;
  int temporalStyleFracTranslate = 0;
  int temporalStyleAffineStaticGeom = 0;
  int temporalStyleDynamicGeom = 0;
  int temporalStyleNewOrAppeared = 0;

  int temporalTotalPixels = 0;
  int temporalUnchangedPixels = 0;
  int temporalTiles16Total = 0;
  int temporalTiles16Empty = 0;
  int temporalTiles16Clean = 0;
  int temporalTiles16Dirty = 0;
  int temporalTiles32Total = 0;
  int temporalTiles32Empty = 0;
  int temporalTiles32Clean = 0;
  int temporalTiles32Dirty = 0;

  // Snapshot baselines for FFI telemetry deltas per frame.
  int _frameStartSimdCalls = 0;
  int _frameStartGeomCalls = 0;
  int _frameStartStrokeCalls = 0;
  int _frameStartBorrowed = 0;
  int _frameStartCopied = 0;

  void resetAll() {
    framesMeasured = 0;
    totalFrameTicks = 0;
    clearTicks = 0;
    geoPrepTicks = 0;
    geoStrokeTicks = 0;
    geoFlattenTicks = 0;
    geoDashTicks = 0;
    geoXformCopyTicks = 0;
    gradLutTicks = 0;
    ffiSolidXformTicks = 0;
    ffiBezierSolidTicks = 0;
    ffiSolidTicks = 0;
    dartSolidTicks = 0;
    rasterSpansTicks = 0;
    rleIntersectTicks = 0;
    solidBlendTicks = 0;
    gradBlendTicks = 0;
    complexCompositeTicks = 0;
    cEdgeNs = 0;
    cSweepNs = 0;
    cCallsXformSolid = 0;
    cCallsBezierSolid = 0;
    cCallsSolidBorrowed = 0;
    cCallsSolidUnbounded = 0;
    cCallsSpansBorrowed = 0;
    cCallsSpansUnbounded = 0;
    cBboxCells = 0;
    cTouchedRows = 0;
    cTouchedCells = 0;
    cOpaqueSweepCalls = 0;
    cTranslucentSweepCalls = 0;
    cInteriorPixels = 0;
    cInteriorRuns = 0;
    cTiles4x4Edge = 0;
    cTiles4x4Solid = 0;
    cSpansEmitted = 0;
    stylesVisited = 0;
    stylesCulledOpacity = 0;
    stylesCulledBounds = 0;
    stylesDrawn = 0;
    pathStaticXformFused = 0;
    pathDynBezierFused = 0;
    pathSolidFused = 0;
    pathSolidSpans = 0;
    pathGradLinear = 0;
    pathGradRadial = 0;
    pathGradFocal = 0;
    pathStroke = 0;
    pathBooleanFill = 0;
    pathClippedMask = 0;
    pathNonNormalBlend = 0;
    complexMatteLayers = 0;
    complexBlendLayers = 0;
    primBezier = 0;
    primRectAxisAligned = 0;
    primRectRotated = 0;
    primEllipse = 0;
    primPolyStar = 0;
    primTrim = 0;
    primDash = 0;
    ffiCoverageCalls = 0;
    ffiSimdCalls = 0;
    ffiGeometryCalls = 0;
    ffiStrokeCalls = 0;
    nativeBorrowedDraws = 0;
    nativeCopiedDraws = 0;
    dartScanlineFallbacks = 0;
    totalCanvasPixels = 0;
    finalNonZeroPixels = 0;
    totalPixelWrites = 0;
    occludedPixelWrites = 0;
    tile16DrawEvents = 0;
    tile16OccludedDrawEvents = 0;
    resetTemporalState();
    temporalFramePairs = 0;
    temporalStyleTotal = 0;
    temporalStyleExactSame = 0;
    temporalStyleColorAlphaOnly = 0;
    temporalStyleIntTranslate = 0;
    temporalStyleFracTranslate = 0;
    temporalStyleAffineStaticGeom = 0;
    temporalStyleDynamicGeom = 0;
    temporalStyleNewOrAppeared = 0;
    temporalTotalPixels = 0;
    temporalUnchangedPixels = 0;
    temporalTiles16Total = 0;
    temporalTiles16Empty = 0;
    temporalTiles16Clean = 0;
    temporalTiles16Dirty = 0;
    temporalTiles32Total = 0;
    temporalTiles32Empty = 0;
    temporalTiles32Clean = 0;
    temporalTiles32Dirty = 0;
  }

  void resetTemporalState() {
    _prevStyleSnaps = null;
    _curStyleSnaps = {};
    _prevFramePixels = null;
    _prevFrameW = 0;
    _prevFrameH = 0;
  }

  void beginFrame(
    SoftwareVectorWorkspace ws,
    NativePixelBuffer dst,
    int width,
    int height,
    int stride,
  ) {
    final native = ws.nativeCoverage;
    if (native != null) {
      _cCounters = native.enableProfile(
        timing: measureTiming,
        stats: analyzeStructure,
      );
      ws.activeTileEngine?.attachProfileFrom(native);
    } else {
      _cCounters = null;
    }

    if (analyzeStructure) {
      _frameStartSimdCalls = readNativeKernelTelemetry().calls;
      _frameStartGeomCalls = nativeGeometryKernelCalls;
      _frameStartStrokeCalls = nativeStrokeCalls;
      _frameStartBorrowed = ws.borrowedCoverageDraws;
      _frameStartCopied = ws.copiedCoverageDraws;
    }

    if (analyzePixels || analyzeTemporal) {
      _rootDst = dst;
    } else {
      _rootDst = null;
    }

    if (analyzePixels) {
      _rootW = width;
      _rootH = height;
      final n = width * height;
      if (_shadowPixels == null || _shadowPixels!.length != n) {
        _shadowPixels = Uint32List(n);
        _liveWrites = Uint16List(n);
      } else {
        _shadowPixels!.fillRange(0, n, 0);
        _liveWrites!.fillRange(0, n, 0);
      }
      _tilesX16 = (width + 15) >> 4;
      _tilesY16 = (height + 15) >> 4;
      final nt = _tilesX16 * _tilesY16;
      if (_tileLiveDraws == null || _tileLiveDraws!.length != nt) {
        _tileLiveDraws = Int32List(nt);
      } else {
        _tileLiveDraws!.fillRange(0, nt, 0);
      }
    }

    if (analyzeTemporal) {
      _curStyleSnaps = {};
    }
  }

  void endFrame(
    SoftwareVectorWorkspace ws,
    NativePixelBuffer dst,
    int width,
    int height,
    int stride,
    int elapsedFrameTicks,
  ) {
    framesMeasured++;
    if (measureTiming) {
      totalFrameTicks += elapsedFrameTicks;
    }

    final c = _cCounters;
    if (c != null) {
      cEdgeNs += c[1];
      cSweepNs += c[2];
      cCallsXformSolid += c[3];
      cCallsBezierSolid += c[4];
      cCallsSolidBorrowed += c[5];
      cCallsSolidUnbounded += c[6];
      cCallsSpansBorrowed += c[7];
      cCallsSpansUnbounded += c[8];
      cBboxCells += c[9];
      cTouchedRows += c[10];
      cTouchedCells += c[11];
      cOpaqueSweepCalls += c[12];
      cTranslucentSweepCalls += c[13];
      cInteriorPixels += c[14];
      cInteriorRuns += c[15];
      cTiles4x4Edge += c[16];
      cTiles4x4Solid += c[17];
      cSpansEmitted += c[18];
      ws.nativeCoverage?.disableProfile();
      ws.activeTileEngine?.detachProfile();
      _cCounters = null;
    }

    if (analyzeStructure) {
      final totalSimd =
          readNativeKernelTelemetry().calls - _frameStartSimdCalls;
      final covCalls = (c != null
          ? (c[3] + c[4] + c[5] + c[6] + c[7] + c[8])
          : 0);
      ffiCoverageCalls += covCalls;
      ffiSimdCalls += math.max(0, totalSimd - covCalls);
      ffiGeometryCalls += nativeGeometryKernelCalls - _frameStartGeomCalls;
      ffiStrokeCalls += nativeStrokeCalls - _frameStartStrokeCalls;
      nativeBorrowedDraws += ws.borrowedCoverageDraws - _frameStartBorrowed;
      nativeCopiedDraws += ws.copiedCoverageDraws - _frameStartCopied;
    }

    if (analyzePixels) {
      final pixels = dst.typedList;
      totalCanvasPixels += width * height;
      var nz = 0;
      for (var y = 0; y < height; y++) {
        final rowOff = y * stride;
        for (var x = 0; x < width; x++) {
          if (pixels[rowOff + x] != 0) nz++;
        }
      }
      finalNonZeroPixels += nz;
      _rootDst = null;
    }

    if (analyzeTemporal) {
      _finishTemporalFrame(dst.typedList, width, height, stride);
    }
  }

  /// Records a drawn style's primitives, temporal state, and optional pixel
  /// overdraw after it has been rasterized into [dst].
  void recordDraw(
    Object style,
    int paintSig,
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
    required bool stroke,
    required bool dashed,
    required bool isStaticGeometry,
  }) {
    if (analyzeStructure) {
      stylesDrawn++;
      if (stroke) pathStroke++;
      if (hasClipMask) pathClippedMask++;
      if (blendMode != 0) pathNonNormalBlend++;
      if (dashed) primDash++;
    }

    if (analyzeTemporal && identical(dst, _rootDst)) {
      final snap = _StyleFrameSnap(
        a: ma,
        b: mb,
        c: mc,
        d: md,
        tx: mtx,
        ty: mty,
        paintSig: paintSig,
        alpha: alpha,
        isStaticGeom: isStaticGeometry,
      );
      (_curStyleSnaps[style] ??= <_StyleFrameSnap>[]).add(snap);
    }

    if (analyzePixels && identical(dst, _rootDst)) {
      _diffRootPixels(
        dst.typedList,
        dstOriginX,
        dstOriginY,
        dstStride,
        bx0,
        by0,
        bx1,
        by1,
        isOpaqueSolid: isOpaqueSolid,
        solidColor: solidColor,
      );
    }
  }

  /// Syncs pixel overdraw tracking after a complex layer (matte / blend mode)
  /// composites directly onto the root framebuffer.
  void recordRootComposite(
    NativePixelBuffer dst,
    int dstOriginX,
    int dstOriginY,
    int dstStride,
    int bx0,
    int by0,
    int bx1,
    int by1,
  ) {
    if (analyzePixels && identical(dst, _rootDst)) {
      _diffRootPixels(
        dst.typedList,
        dstOriginX,
        dstOriginY,
        dstStride,
        bx0,
        by0,
        bx1,
        by1,
        isOpaqueSolid: false,
        solidColor: 0,
      );
    }
  }

  void _diffRootPixels(
    Uint32List pixels,
    int dstOriginX,
    int dstOriginY,
    int dstStride,
    int bx0,
    int by0,
    int bx1,
    int by1, {
    required bool isOpaqueSolid,
    required int solidColor,
  }) {
    final shadow = _shadowPixels;
    final live = _liveWrites;
    final tileLive = _tileLiveDraws;
    if (shadow == null || live == null || tileLive == null) return;

    final x0 = (bx0 - dstOriginX).clamp(0, _rootW);
    final y0 = (by0 - dstOriginY).clamp(0, _rootH);
    final x1 = (bx1 - dstOriginX).clamp(0, _rootW);
    final y1 = (by1 - dstOriginY).clamp(0, _rootH);
    if (x0 >= x1 || y0 >= y1) return;

    final tx0 = x0 >> 4;
    final ty0 = y0 >> 4;
    final tx1 = (x1 - 1) >> 4;
    final ty1 = (y1 - 1) >> 4;

    for (var ty = ty0; ty <= ty1; ty++) {
      final py0 = ty << 4;
      final py1 = math.min(py0 + 16, _rootH);
      final sy0 = math.max(py0, y0);
      final sy1 = math.min(py1, y1);
      for (var tx = tx0; tx <= tx1; tx++) {
        final px0 = tx << 4;
        final px1 = math.min(px0 + 16, _rootW);
        final sx0 = math.max(px0, x0);
        final sx1 = math.min(px1, x1);

        var tileTouched = false;
        var tileAllOpaqueColor =
            isOpaqueSolid &&
            solidColor != 0 &&
            (solidColor >>> 24) == 255 &&
            sx0 == px0 &&
            sx1 == px1 &&
            sy0 == py0 &&
            sy1 == py1;

        for (var y = sy0; y < sy1; y++) {
          final dstRow = y * dstStride;
          final shRow = y * _rootW;
          for (var x = sx0; x < sx1; x++) {
            final p = pixels[dstRow + x];
            final idx = shRow + x;
            final prev = shadow[idx];
            if (p != prev) {
              tileTouched = true;
              totalPixelWrites++;
              if (isOpaqueSolid && (p >>> 24) == 255) {
                occludedPixelWrites += live[idx];
                live[idx] = 1;
              } else {
                live[idx]++;
              }
              shadow[idx] = p;
            }
            if (tileAllOpaqueColor && p != solidColor) {
              tileAllOpaqueColor = false;
            }
          }
        }

        if (tileTouched || tileAllOpaqueColor) {
          final tIdx = ty * _tilesX16 + tx;
          tile16DrawEvents++;
          if (tileAllOpaqueColor) {
            if (tileLive[tIdx] > 0) {
              tile16OccludedDrawEvents += tileLive[tIdx];
            }
            tileLive[tIdx] = 1;
          } else {
            tileLive[tIdx]++;
          }
        }
      }
    }
  }

  void _finishTemporalFrame(
    Uint32List pixels,
    int width,
    int height,
    int stride,
  ) {
    final prevStyles = _prevStyleSnaps;
    final prevPixels = _prevFramePixels;
    if (prevStyles != null &&
        prevPixels != null &&
        _prevFrameW == width &&
        _prevFrameH == height) {
      temporalFramePairs++;

      // 1. Style-level temporal transform/geometry coherence.
      for (final entry in _curStyleSnaps.entries) {
        final curList = entry.value;
        final prevList = prevStyles[entry.key];
        for (var i = 0; i < curList.length; i++) {
          temporalStyleTotal++;
          if (prevList == null || i >= prevList.length) {
            temporalStyleNewOrAppeared++;
            continue;
          }
          final cur = curList[i];
          final prev = prevList[i];
          if (!cur.isStaticGeom) {
            temporalStyleDynamicGeom++;
            continue;
          }
          final sameLinear =
              (cur.a - prev.a).abs() < 1e-6 &&
              (cur.b - prev.b).abs() < 1e-6 &&
              (cur.c - prev.c).abs() < 1e-6 &&
              (cur.d - prev.d).abs() < 1e-6;
          if (!sameLinear) {
            temporalStyleAffineStaticGeom++;
            continue;
          }
          final dtx = (cur.tx - prev.tx).abs();
          final dty = (cur.ty - prev.ty).abs();
          if (dtx < 1e-6 && dty < 1e-6) {
            if (cur.paintSig == prev.paintSig && cur.alpha == prev.alpha) {
              temporalStyleExactSame++;
            } else {
              temporalStyleColorAlphaOnly++;
            }
          } else {
            final fracX =
                (cur.tx - cur.tx.floorToDouble()) -
                (prev.tx - prev.tx.floorToDouble());
            final fracY =
                (cur.ty - cur.ty.floorToDouble()) -
                (prev.ty - prev.ty.floorToDouble());
            if (fracX.abs() < 1e-3 && fracY.abs() < 1e-3) {
              temporalStyleIntTranslate++;
            } else {
              temporalStyleFracTranslate++;
            }
          }
        }
      }

      // 2. Pixel & Tile-level temporal coherence (16x16 and 32x32).
      final totalPx = width * height;
      temporalTotalPixels += totalPx;
      var unchanged = 0;
      for (var y = 0; y < height; y++) {
        final r1 = y * stride;
        final r0 = y * width;
        for (var x = 0; x < width; x++) {
          if (pixels[r1 + x] == prevPixels[r0 + x]) unchanged++;
        }
      }
      temporalUnchangedPixels += unchanged;

      void measureTiles(int tileSize, bool is16) {
        final nx = (width + tileSize - 1) ~/ tileSize;
        final ny = (height + tileSize - 1) ~/ tileSize;
        var empty = 0, clean = 0, dirty = 0;
        for (var ty = 0; ty < ny; ty++) {
          final py0 = ty * tileSize;
          final py1 = math.min(py0 + tileSize, height);
          for (var tx = 0; tx < nx; tx++) {
            final px0 = tx * tileSize;
            final px1 = math.min(px0 + tileSize, width);
            var isDirty = false;
            var isNonZero = false;
            for (var y = py0; y < py1 && !isDirty; y++) {
              final r1 = y * stride;
              final r0 = y * width;
              for (var x = px0; x < px1; x++) {
                final a = pixels[r1 + x];
                final b = prevPixels[r0 + x];
                if (a != b) {
                  isDirty = true;
                  break;
                }
                if (a != 0) isNonZero = true;
              }
            }
            if (isDirty) {
              dirty++;
            } else if (!isNonZero) {
              empty++;
            } else {
              clean++;
            }
          }
        }
        if (is16) {
          temporalTiles16Total += nx * ny;
          temporalTiles16Empty += empty;
          temporalTiles16Clean += clean;
          temporalTiles16Dirty += dirty;
        } else {
          temporalTiles32Total += nx * ny;
          temporalTiles32Empty += empty;
          temporalTiles32Clean += clean;
          temporalTiles32Dirty += dirty;
        }
      }

      measureTiles(16, true);
      measureTiles(32, false);
    }

    // Save current frame as previous for next consecutive frame.
    _prevStyleSnaps = _curStyleSnaps;
    final n = width * height;
    if (_prevFramePixels == null || _prevFramePixels!.length != n) {
      _prevFramePixels = Uint32List(n);
    }
    final dstCopy = _prevFramePixels!;
    for (var y = 0; y < height; y++) {
      final srcOff = y * stride;
      final dstOff = y * width;
      for (var x = 0; x < width; x++) {
        dstCopy[dstOff + x] = pixels[srcOff + x];
      }
    }
    _prevFrameW = width;
    _prevFrameH = height;
  }

  /// Converts accumulated stage timings into a normalized per-frame microsecond
  /// breakdown whose primary buckets sum to 100% of total measured frame time.
  Map<String, Object?> toTimingJson() {
    final n = framesMeasured > 0 ? framesMeasured : 1;
    final ticksToUs = 1e6 / clockFrequency;
    double us(int ticks) => (ticks * ticksToUs) / n;

    final totalUs = us(totalFrameTicks);
    final clearUs = us(clearTicks);
    final geoPrepUs = us(geoPrepTicks);
    final geoStrokeUs = us(geoStrokeTicks);
    final geoFlattenUs = us(geoFlattenTicks);
    final geoDashUs = us(geoDashTicks);
    final geoXformCopyUs = us(geoXformCopyTicks);
    final gradLutUs = us(gradLutTicks);

    final ffiSolidXformUs = us(ffiSolidXformTicks);
    final ffiBezierSolidUs = us(ffiBezierSolidTicks);
    final ffiSolidUs = us(ffiSolidTicks);
    final dartSolidUs = us(dartSolidTicks);
    final rasterSpansUs = us(rasterSpansTicks);
    final rleIntersectUs = us(rleIntersectTicks);
    final solidBlendUs = us(solidBlendTicks);
    final gradBlendUs = us(gradBlendTicks);
    final complexCompUs = us(complexCompositeTicks);

    final cEdgeUs = (cEdgeNs / 1000.0) / n;
    final cSweepUs = (cSweepNs / 1000.0) / n;

    // Total Dart-side wall time spent inside native+Dart coverage calls.
    final coverageWallUs =
        ffiSolidXformUs + ffiBezierSolidUs + ffiSolidUs + rasterSpansUs;
    final cTotalUs = cEdgeUs + cSweepUs;
    // Residual between Dart wall time and C internal clocks = FFI call +
    // wrapper validation + Dart scanline fallback time.
    final ffiAndWrapperUs = math.max(0.0, coverageWallUs - cTotalUs);

    // Primary 6 mutually-exclusive buckets that sum to totalUs:
    final accountedUs =
        clearUs +
        geoPrepUs +
        gradLutUs +
        coverageWallUs +
        dartSolidUs +
        rleIntersectUs +
        solidBlendUs +
        gradBlendUs +
        complexCompUs;
    final sceneEvalUs = math.max(0.0, totalUs - accountedUs);

    final geometryTotalUs = geoPrepUs + gradLutUs;
    final rasterEdgeTotalUs = cEdgeUs + rleIntersectUs;
    final compositeTotalUs =
        cSweepUs + dartSolidUs + solidBlendUs + gradBlendUs + complexCompUs;

    double r3(double v) => double.parse(v.toStringAsFixed(3));
    return {
      'frames_measured': framesMeasured,
      'total_us': r3(totalUs),
      'buckets_us': {
        'clear': r3(clearUs),
        'scene_eval_dart': r3(sceneEvalUs),
        'geometry_prep': r3(geometryTotalUs),
        'raster_edge_c': r3(rasterEdgeTotalUs),
        'composite_blend': r3(compositeTotalUs),
        'ffi_wrapper_overhead': r3(ffiAndWrapperUs),
      },
      'sub_buckets_us': {
        'geo_stroke': r3(geoStrokeUs),
        'geo_flatten': r3(geoFlattenUs),
        'geo_dash': r3(geoDashUs),
        'geo_xform_copy': r3(geoXformCopyUs),
        'grad_lut': r3(gradLutUs),
        'ffi_solid_xform': r3(ffiSolidXformUs),
        'ffi_bezier_solid': r3(ffiBezierSolidUs),
        'ffi_solid': r3(ffiSolidUs),
        'raster_spans': r3(rasterSpansUs),
        'rle_intersect': r3(rleIntersectUs),
        'c_edge': r3(cEdgeUs),
        'c_sweep': r3(cSweepUs),
        'solid_blend': r3(solidBlendUs),
        'grad_blend': r3(gradBlendUs),
        'complex_composite': r3(complexCompUs),
      },
    };
  }

  Map<String, Object?> toAnalysisJson() {
    final n = framesMeasured > 0 ? framesMeasured : 1;
    double perFrame(int v) => double.parse((v / n).toStringAsFixed(2));
    double pct(int num, int den) =>
        den <= 0 ? 0.0 : double.parse((100.0 * num / den).toStringAsFixed(2));
    double ratio(int num, int den) =>
        den <= 0 ? 0.0 : double.parse((num / den).toStringAsFixed(3));

    final total4x4Active = cTiles4x4Edge + cTiles4x4Solid;
    final totalSweepCalls = cOpaqueSweepCalls + cTranslucentSweepCalls;
    final totalFfiCalls = ffiCoverageCalls + ffiSimdCalls + ffiGeometryCalls;

    return {
      'frames_analyzed': framesMeasured,
      'styles_per_frame': {
        'visited': perFrame(stylesVisited),
        'culled_opacity': perFrame(stylesCulledOpacity),
        'culled_bounds': perFrame(stylesCulledBounds),
        'drawn': perFrame(stylesDrawn),
      },
      'draw_paths_per_frame': {
        'static_xform_fused': perFrame(pathStaticXformFused),
        'dyn_bezier_fused': perFrame(pathDynBezierFused),
        'solid_fused': perFrame(pathSolidFused),
        'solid_spans': perFrame(pathSolidSpans),
        'grad_linear': perFrame(pathGradLinear),
        'grad_radial': perFrame(pathGradRadial),
        'grad_focal': perFrame(pathGradFocal),
        'stroke': perFrame(pathStroke),
        'boolean_fill': perFrame(pathBooleanFill),
        'clipped_mask': perFrame(pathClippedMask),
        'non_normal_blend': perFrame(pathNonNormalBlend),
        'complex_matte_layers': perFrame(complexMatteLayers),
        'complex_blend_layers': perFrame(complexBlendLayers),
      },
      'primitives_per_frame': {
        'bezier': perFrame(primBezier),
        'rect_axis_aligned': perFrame(primRectAxisAligned),
        'rect_rotated': perFrame(primRectRotated),
        'ellipse': perFrame(primEllipse),
        'polystar': perFrame(primPolyStar),
        'trim': perFrame(primTrim),
        'dash': perFrame(primDash),
      },
      'ffi_per_frame': {
        'total_calls': perFrame(totalFfiCalls),
        'coverage_calls': perFrame(ffiCoverageCalls),
        'simd_calls': perFrame(ffiSimdCalls),
        'geometry_calls': perFrame(ffiGeometryCalls),
        'stroke_calls': perFrame(ffiStrokeCalls),
        'borrowed_draws': perFrame(nativeBorrowedDraws),
        'copied_draws': perFrame(nativeCopiedDraws),
        'dart_scanline_fallbacks': perFrame(dartScanlineFallbacks),
        'c_calls_xform_solid': perFrame(cCallsXformSolid),
        'c_calls_bezier_solid': perFrame(cCallsBezierSolid),
        'c_calls_solid_borrowed': perFrame(cCallsSolidBorrowed),
        'c_calls_solid_unbounded': perFrame(cCallsSolidUnbounded),
        'c_calls_spans_borrowed': perFrame(cCallsSpansBorrowed),
        'c_calls_spans_unbounded': perFrame(cCallsSpansUnbounded),
      },
      'raster_sparsity': {
        'bbox_cells_per_frame': perFrame(cBboxCells),
        'touched_rows_per_frame': perFrame(cTouchedRows),
        'touched_edge_cells_per_frame': perFrame(cTouchedCells),
        'cell_density_pct': pct(cTouchedCells, cBboxCells),
        'interior_pixels_per_frame': perFrame(cInteriorPixels),
        'interior_runs_per_frame': perFrame(cInteriorRuns),
        'avg_interior_run_px': ratio(cInteriorPixels, cInteriorRuns),
        'spans_emitted_per_frame': perFrame(cSpansEmitted),
        'opaque_sweep_pct': pct(cOpaqueSweepCalls, totalSweepCalls),
        'tiles_4x4_edge_per_frame': perFrame(cTiles4x4Edge),
        'tiles_4x4_solid_per_frame': perFrame(cTiles4x4Solid),
        'tiles_4x4_solid_pct': pct(cTiles4x4Solid, total4x4Active),
      },
      'overdraw_and_occlusion': {
        'active_canvas_pct': pct(finalNonZeroPixels, totalCanvasPixels),
        'overdraw_ratio': ratio(totalPixelWrites, finalNonZeroPixels),
        'pixel_writes_per_frame': perFrame(totalPixelWrites),
        'occluded_pixel_writes_pct': pct(occludedPixelWrites, totalPixelWrites),
        'tile16_draw_events_per_frame': perFrame(tile16DrawEvents),
        'tile16_occluded_draws_pct': pct(
          tile16OccludedDrawEvents,
          tile16DrawEvents,
        ),
      },
      'temporal_coherence': {
        'frame_pairs': temporalFramePairs,
        'unchanged_pixels_pct': pct(
          temporalUnchangedPixels,
          temporalTotalPixels,
        ),
        'tiles16_empty_pct': pct(temporalTiles16Empty, temporalTiles16Total),
        'tiles16_clean_pct': pct(temporalTiles16Clean, temporalTiles16Total),
        'tiles16_dirty_pct': pct(temporalTiles16Dirty, temporalTiles16Total),
        'tiles32_empty_pct': pct(temporalTiles32Empty, temporalTiles32Total),
        'tiles32_clean_pct': pct(temporalTiles32Clean, temporalTiles32Total),
        'tiles32_dirty_pct': pct(temporalTiles32Dirty, temporalTiles32Total),
        'style_exact_same_pct': pct(temporalStyleExactSame, temporalStyleTotal),
        'style_color_alpha_only_pct': pct(
          temporalStyleColorAlphaOnly,
          temporalStyleTotal,
        ),
        'style_int_translate_pct': pct(
          temporalStyleIntTranslate,
          temporalStyleTotal,
        ),
        'style_frac_translate_pct': pct(
          temporalStyleFracTranslate,
          temporalStyleTotal,
        ),
        'style_affine_static_geom_pct': pct(
          temporalStyleAffineStaticGeom,
          temporalStyleTotal,
        ),
        'style_dynamic_geom_pct': pct(
          temporalStyleDynamicGeom,
          temporalStyleTotal,
        ),
        'style_new_pct': pct(temporalStyleNewOrAppeared, temporalStyleTotal),
      },
    };
  }
}
