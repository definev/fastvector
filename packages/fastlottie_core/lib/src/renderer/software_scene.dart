part of 'raster_core.dart';

const int _maxSoftwareDimension = 65535;

/// Renders [scene] into premultiplied BGRA8888. [rowStride] is measured in
/// pixels, including padding; defaults to [pixelWidth]. No `dart:ui` calls.
void _renderSceneSoftware(
  _Compiler scene,
  double frame,
  NativePixelBuffer outBgra8888,
  int pixelWidth,
  int pixelHeight,
  RasterWorkspace ws, {
  int? rowStride,
}) {
  if (pixelWidth < 0 ||
      pixelHeight < 0 ||
      pixelWidth > _maxSoftwareDimension ||
      pixelHeight > _maxSoftwareDimension) {
    throw ArgumentError(
      'Raster dimensions ${pixelWidth}x$pixelHeight must be in 0..$_maxSoftwareDimension',
    );
  }
  final stride = rowStride ?? pixelWidth;
  final total = pixelWidth * pixelHeight;
  if (stride < pixelWidth ||
      (pixelHeight > 0 &&
          stride > outBgra8888.typedList.length ~/ pixelHeight)) {
    throw ArgumentError('Raster output is too small');
  }
  final allocated = stride * pixelHeight;
  if (allocated > outBgra8888.typedList.length) {
    throw ArgumentError('Raster output is too small');
  }
  final prof = fastlottieProfileEnabled ? ws.profiler : null;
  final profFrameStart =
      fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  if (fastlottieProfileEnabled && prof != null) {
    prof.beginFrame(ws._backend, outBgra8888, pixelWidth, pixelHeight, stride);
  }
  final sameScene =
      identical(scene, ws._lastTileScene) &&
      pixelWidth == ws._lastTileW &&
      pixelHeight == ws._lastTileH;
  // A NativePixelBuffer can be reallocated without changing its identity.
  final sameTarget =
      ws.temporalReuseDst &&
      sameScene &&
      identical(outBgra8888.typedList, ws._lastTileDst) &&
      stride == ws._lastTileStride;
  if (sameTarget &&
      prof == null &&
      scene.sameSourceSample(ws._lastFrame, frame)) {
    ws._reusedFrames++;
    return;
  }
  // Commit the frame only after a successful flush. Never keep a view of
  // worker-owned strip storage when the caller did not opt into reuse.
  ws._lastFrame = double.nan;
  final trackTiles =
      ws.temporalReuseDst || sameScene || ws._lastTileScene == null;
  if (!sameScene || (ws.temporalReuseDst && !sameTarget)) {
    ws._tileEngine?.invalidateTemporal();
  }
  ws._lastTileScene = scene;
  ws._lastTileW = pixelWidth;
  ws._lastTileH = pixelHeight;
  ws._lastTileDst = ws.temporalReuseDst ? outBgra8888.typedList : null;
  ws._lastTileStride = stride;
  var tileStarted = false;
  if (ws.temporalTiles &&
      ws.preferNative &&
      pixelWidth > 0 &&
      pixelHeight > 0 &&
      pixelWidth <= 4096 &&
      pixelHeight <= 4096 &&
      scene.width > 0 &&
      scene.height > 0) {
    final tile = ws._tile;
    if (tile != null) {
      if (tile.beginFrame(
        pixelWidth,
        pixelHeight,
        temporalMode: trackTiles,
        dstHasPrev: ws.temporalReuseDst,
      )) {
        tileStarted = true;
        ws._tileActive = true;
        ws._tileDst = outBgra8888;
        ws._tileStride = stride;
        ws._tileW = pixelWidth;
        ws._tileH = pixelHeight;
        ws._tileHasBackdrop = false;
        ws._tileDirtyMid = false;
      }
    }
  }
  if (!tileStarted) {
    final tClear0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    if (ws.preferNative) {
      simdClearPixels(outBgra8888, allocated);
    } else {
      SwarBlender.clearPixels(outBgra8888.typedList, allocated);
    }
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.clearTicks += prof.nowTicks() - tClear0;
    }
  }
  if (pixelWidth <= 0 ||
      pixelHeight <= 0 ||
      scene.width <= 0 ||
      scene.height <= 0) {
    if (fastlottieProfileEnabled && prof != null) {
      prof.endFrame(
        ws._backend,
        outBgra8888,
        pixelWidth,
        pixelHeight,
        stride,
        prof.measureTiming ? prof.nowTicks() - profFrameStart : 0,
      );
    }
    return;
  }
  final sx = pixelWidth / scene.width;
  final sy = pixelHeight / scene.height;
  final previousScene = ws._renderingScene;
  ws._renderingScene = scene;
  ws._configureLoopCoverageBudget(total);
  try {
    _renderCompilerInto(
      scene,
      frame,
      255,
      outBgra8888,
      0,
      0,
      stride,
      0,
      0,
      pixelWidth,
      pixelHeight,
      sx,
      0.0,
      0.0,
      sy,
      0.0,
      0.0,
      null,
      ws,
      0,
      true,
      ws.preferNative,
    );
    if (ws._tileActive) {
      ws._flushTilesFinal();
    }
    if (fastlottieProfileEnabled && prof != null) {
      prof.endFrame(
        ws._backend,
        outBgra8888,
        pixelWidth,
        pixelHeight,
        stride,
        prof.measureTiming ? prof.nowTicks() - profFrameStart : 0,
      );
    }
    ws.maybeTrimAfterFrame(total);
    if (ws.temporalReuseDst) ws._lastFrame = frame;
  } catch (_) {
    ws._invalidateTileTemporal();
    rethrow;
  } finally {
    if (ws._tileActive) {
      ws._tileActive = false;
      ws._tileDst = null;
    }
    ws._renderingScene = previousScene;
    if (previousScene == null) {
      ws._drainRetiredCoverageSpans();
    }
  }
}

void _renderCompilerInto(
  _Compiler comp,
  double frame,
  int alpha,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws,
  int depth,
  bool stableTransform, [
  bool useNative = true,
]) {
  if (clipX0 >= clipX1 || clipY0 >= clipY1 || alpha <= 0) return;

  final flat = comp.flatScene;
  final nOps = flat.opCount;
  if (nOps == 0) return;

  final nativeDst = useNative ? dst : null;

  // Ultra-rare case: this sub-comp has inlined precomps AND is being rendered
  // under a rotated/skewed parent precomp. Use per-layer fallback so inner
  // precomp clip quads remain rotated.
  if ((mb.abs() >= 1e-9 || mc.abs() >= 1e-9) &&
      flat.precompOpacityTracks.isNotEmpty) {
    final prevMats = ws._activeParentMats;
    final useParentCache = comp.hasSharedParents;
    if (useParentCache) {
      ws._activeParentMats = ws._pushMatSlab(comp.layers.length);
    } else {
      ws._activeParentMats = null;
    }
    try {
      final layers = comp.layers;
      for (var i = layers.length - 1; i >= 0; i--) {
        final layer = layers[i];
        if (layer.isMatteSource || !layer.visible(frame)) continue;
        _renderComplexLayerInto(
          layer,
          frame,
          alpha,
          dst,
          nativeDst,
          dstOriginX,
          dstOriginY,
          dstStride,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          clipMask,
          ws,
          depth,
          stableTransform,
          useNative,
        );
      }
    } finally {
      if (useParentCache) ws._popMatSlab();
      ws._activeParentMats = prevMats;
    }
    return;
  }

  final hasTransforms = flat.transformCount > 0;
  final flatSlab = hasTransforms ? ws._pushMatSlab(flat.transformCount) : null;
  final prevMats = ws._activeParentMats;
  final useParentCache = flat.hasComplexLayers && comp.hasSharedParents;
  final parentMats = useParentCache
      ? ws._pushMatSlab(comp.layers.length)
      : null;

  final args = flat.args;
  final layerIp = flat.layerIp;
  final layerOp = flat.layerOp;
  final layerOpacityTracks = flat.layerOpacityTracks;
  final groupOpacityTracks = flat.groupOpacityTracks;
  final precompMeta = flat.precompMeta;
  final precompOpacityTracks = flat.precompOpacityTracks;
  final styles = flat.styles;
  final images = flat.images;
  final complexLayers = flat.complexLayers;
  final complexParentXf = flat.complexParentXf;
  final alphaStack = ws._alphaStack;
  final pcFrameStack = ws._precompFrameStack;
  final pcAlphaStack = ws._precompAlphaStack;
  final pcClipStack = ws._precompClipStack;

  // Walk visible ranges directly so the interpreter does not capture the
  // render arguments and scratch tables in a closure on every frame.
  try {
    final interval = flat.hasIntervalIndex ? flat.findInterval(frame) : -1;
    // A missing interval visits the whole stream once. An indexed
    // interval with no visible layers must skip the stream entirely.
    final ranges = flat.activeRanges;
    final start = interval < 0 ? 0 : flat.intervalRangeOffset[interval];
    final end = interval < 0 ? 2 : flat.intervalRangeOffset[interval + 1];
    for (var r = start; r < end; r += 2) {
      final pcStart = interval < 0 ? 0 : ranges[r];
      final pcEnd = interval < 0 ? nOps : ranges[r + 1];
      var curFrame = frame;
      var compAlpha = alpha;
      var curAlpha = alpha;
      var cx0 = clipX0, cy0 = clipY0, cx1 = clipX1, cy1 = clipY1;
      var pc = pcStart;

      while (pc < pcEnd) {
        final aBase = pc * 4;
        final header = args[aBase + 3];
        switch (header & 7) {
          case _opLayerSimple:
            final metaIdx = args[aBase];
            if (curFrame < layerIp[metaIdx] || curFrame >= layerOp[metaIdx]) {
              pc = args[aBase + 1];
              continue;
            }
            final flags = header >>> 3;
            if ((flags & _layerFlagDynamicOpacity) != 0) {
              final pct = _clampOpacityPercent(
                layerOpacityTracks[metaIdx]!.scalar(curFrame),
              );
              curAlpha = (compAlpha * pct / 100).toInt().clamp(0, 255);
            } else {
              final staticAlpha = args[aBase + 2];
              curAlpha = staticAlpha == 255
                  ? compAlpha
                  : (compAlpha * staticAlpha / 255).toInt().clamp(0, 255);
            }
            if (curAlpha == 0) {
              pc = args[aBase + 1];
              continue;
            }
            pc++;

          case _opGroupOpacity:
            final stackDepth = args[aBase + 2];
            alphaStack[stackDepth] = curAlpha;
            final pct = _clampOpacityPercent(
              groupOpacityTracks[args[aBase]].scalar(curFrame),
            );
            curAlpha = (curAlpha * pct / 100).round().clamp(0, 255);
            if (curAlpha == 0) {
              curAlpha = alphaStack[stackDepth];
              pc = args[aBase + 1];
              continue;
            }
            pc++;

          case _opGroupOpacityPop:
            curAlpha = alphaStack[args[aBase]];
            pc++;

          case _opDrawStyle:
            final staticAlpha = args[aBase + 2];
            final drawAlpha = staticAlpha == 255
                ? curAlpha
                : SwarBlender.div255(curAlpha * staticAlpha);
            if (drawAlpha != 0) {
              final xfIdx = args[aBase + 1];
              final double sa, sb, sc, sd, stx, sty;
              if (xfIdx < 0) {
                sa = ma;
                sb = mb;
                sc = mc;
                sd = md;
                stx = mtx;
                sty = mty;
              } else {
                final base = flat._ensureWorldMatrix(
                  xfIdx,
                  frame,
                  ma,
                  mb,
                  mc,
                  md,
                  mtx,
                  mty,
                  flatSlab!,
                );
                final mats = flatSlab.mats;
                sa = mats[base];
                sb = mats[base + 1];
                sc = mats[base + 2];
                sd = mats[base + 3];
                stx = mats[base + 4];
                sty = mats[base + 5];
              }
              final styleStable =
                  stableTransform &&
                  ((header >>> 3) & _styleFlagStableTransform) != 0;
              _renderStyleInto(
                styles[args[aBase]],
                curFrame,
                drawAlpha,
                dst,
                dstOriginX,
                dstOriginY,
                dstStride,
                cx0,
                cy0,
                cx1,
                cy1,
                sa,
                sb,
                sc,
                sd,
                stx,
                sty,
                clipMask,
                ws,
                styleStable,
                useNative,
              );
            }
            pc++;

          case _opDrawImage:
            if (curAlpha != 0) {
              final xfIdx = args[aBase + 1];
              final double sa, sb, sc, sd, stx, sty;
              if (xfIdx < 0) {
                sa = ma;
                sb = mb;
                sc = mc;
                sd = md;
                stx = mtx;
                sty = mty;
              } else {
                final base = flat._ensureWorldMatrix(
                  xfIdx,
                  frame,
                  ma,
                  mb,
                  mc,
                  md,
                  mtx,
                  mty,
                  flatSlab!,
                );
                final mats = flatSlab.mats;
                sa = mats[base];
                sb = mats[base + 1];
                sc = mats[base + 2];
                sd = mats[base + 3];
                stx = mats[base + 4];
                sty = mats[base + 5];
              }
              _renderImageInto(
                images[args[aBase]],
                curAlpha,
                dst,
                dstOriginX,
                dstOriginY,
                dstStride,
                cx0,
                cy0,
                cx1,
                cy1,
                sa,
                sb,
                sc,
                sd,
                stx,
                sty,
                clipMask,
                ws,
                useNative,
              );
            }
            pc++;

          case _opPushPrecomp:
            final metaIdx = args[aBase];
            final mBase = metaIdx * _precompMetaStride;
            final ip = precompMeta[mBase];
            final opEnd = precompMeta[mBase + 1];
            if (curFrame < ip || curFrame >= opEnd) {
              pc = args[aBase + 1];
              continue;
            }
            final packed = header >>> 3;
            final hasDyn = (packed & 1) != 0;
            final pDepth = (packed >>> 1) & 0x7F;
            final staticAlpha = packed >>> 8;
            final int nextCompAlpha;
            if (hasDyn) {
              final pct = _clampOpacityPercent(
                precompOpacityTracks[metaIdx]!.scalar(curFrame),
              );
              nextCompAlpha = (compAlpha * pct / 100).toInt().clamp(0, 255);
            } else {
              nextCompAlpha = staticAlpha == 255
                  ? compAlpha
                  : (compAlpha * staticAlpha / 255).toInt().clamp(0, 255);
            }
            if (nextCompAlpha == 0) {
              pc = args[aBase + 1];
              continue;
            }
            final cw = precompMeta[mBase + 4];
            final ch = precompMeta[mBase + 5];
            final xfIdx = args[aBase + 2];
            final double pa, pd, ptx, pty;
            if (xfIdx < 0) {
              pa = ma;
              pd = md;
              ptx = mtx;
              pty = mty;
            } else {
              final base = flat._ensureWorldMatrix(
                xfIdx,
                frame,
                ma,
                mb,
                mc,
                md,
                mtx,
                mty,
                flatSlab!,
              );
              final mats = flatSlab.mats;
              pa = mats[base];
              pd = mats[base + 3];
              ptx = mats[base + 4];
              pty = mats[base + 5];
            }
            final x0f = pa >= 0 ? ptx : pa * cw + ptx;
            final x1f = pa >= 0 ? pa * cw + ptx : ptx;
            final y0f = pd >= 0 ? pty : pd * ch + pty;
            final y1f = pd >= 0 ? pd * ch + pty : pty;
            final nx0 = _clampFloor(x0f, cx0, cx1);
            final nx1 = _clampCeil(x1f, cx0, cx1);
            final ny0 = _clampFloor(y0f, cy0, cy1);
            final ny1 = _clampCeil(y1f, cy0, cy1);
            if (nx0 >= nx1 || ny0 >= ny1) {
              pc = args[aBase + 1];
              continue;
            }
            pcFrameStack[pDepth] = curFrame;
            pcAlphaStack[pDepth] = compAlpha;
            final cBase = pDepth * 4;
            pcClipStack[cBase] = cx0;
            pcClipStack[cBase + 1] = cy0;
            pcClipStack[cBase + 2] = cx1;
            pcClipStack[cBase + 3] = cy1;
            cx0 = nx0;
            cy0 = ny0;
            cx1 = nx1;
            cy1 = ny1;
            curFrame =
                (curFrame - precompMeta[mBase + 2]) * precompMeta[mBase + 3];
            compAlpha = nextCompAlpha;
            curAlpha = nextCompAlpha;
            pc++;

          case _opPopPrecomp:
            final pDepth = args[aBase];
            curFrame = pcFrameStack[pDepth];
            compAlpha = pcAlphaStack[pDepth];
            curAlpha = compAlpha;
            final cBase = pDepth * 4;
            cx0 = pcClipStack[cBase];
            cy0 = pcClipStack[cBase + 1];
            cx1 = pcClipStack[cBase + 2];
            cy1 = pcClipStack[cBase + 3];
            pc++;

          case _opLayerComplex:
            final cIdx = args[aBase];
            final pXf = complexParentXf[cIdx];
            if (pXf >= 0) {
              final base = flat._ensureWorldMatrix(
                pXf,
                frame,
                ma,
                mb,
                mc,
                md,
                mtx,
                mty,
                flatSlab!,
              );
              final mats = flatSlab.mats;
              ws._activeParentMats = null;
              _renderComplexLayerInto(
                complexLayers[cIdx],
                curFrame,
                compAlpha,
                dst,
                nativeDst,
                dstOriginX,
                dstOriginY,
                dstStride,
                cx0,
                cy0,
                cx1,
                cy1,
                mats[base],
                mats[base + 1],
                mats[base + 2],
                mats[base + 3],
                mats[base + 4],
                mats[base + 5],
                clipMask,
                ws,
                depth + 1,
                stableTransform && (flat.xfInfo[pXf] & _xfStaticChain) != 0,
                useNative,
              );
            } else {
              // Inlined children with an identity transform still have
              // their own layer indices. Only root layers share this slab.
              ws._activeParentMats =
                  parentMats != null &&
                      identical(flat.complexOwners[cIdx], comp)
                  ? parentMats
                  : null;
              _renderComplexLayerInto(
                complexLayers[cIdx],
                curFrame,
                compAlpha,
                dst,
                nativeDst,
                dstOriginX,
                dstOriginY,
                dstStride,
                cx0,
                cy0,
                cx1,
                cy1,
                ma,
                mb,
                mc,
                md,
                mtx,
                mty,
                clipMask,
                ws,
                depth,
                stableTransform,
                useNative,
              );
            }
            pc++;

          default:
            pc++;
        }
      }
    }
  } finally {
    if (useParentCache) ws._popMatSlab();
    if (hasTransforms) ws._popMatSlab();
    ws._activeParentMats = prevMats;
  }
}

void _renderComplexLayerInto(
  _Layer layer,
  double frame,
  int alpha,
  NativePixelBuffer dst,
  NativePixelBuffer? nativeDst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws,
  int depth,
  bool stableTransform,
  bool useNative,
) {
  if (!layer.visible(frame)) return;
  if (ws._tileActive && identical(dst, ws._tileDst)) {
    ws._flushTilesMidFrame();
  }
  final layerAlpha = layer.effectiveAlpha(frame, alpha);
  if (layerAlpha == 0) return;

  final matte = layer.matte;
  final bm = layer.blendMode;
  final isDstOut = layer.matteType == 2 || layer.matteType == 4;
  final matteParentAlpha = layer.usesSetMatte ? 255 : alpha;
  final matteActive =
      matte != null &&
      matte.visible(frame) &&
      matte.effectiveAlpha(frame, matteParentAlpha) > 0;
  if (matte != null && !matteActive && !isDstOut) return;
  if (!matteActive) {
    if (bm == 0) {
      _renderLayerInto(
        layer,
        frame,
        alpha,
        dst,
        dstOriginX,
        dstOriginY,
        dstStride,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        ma,
        mb,
        mc,
        md,
        mtx,
        mty,
        clipMask,
        ws,
        depth,
        stableTransform,
        useNative,
      );
    } else {
      final bounds = ws._bounds4;
      if (layer.writeWorldBounds(frame, bounds, ws._tmpBounds4)) {
        final bx0 = _clampFloor(
          _transformedMinX4(bounds, ma, mc, mtx),
          clipX0,
          clipX1,
          -1,
        );
        final by0 = _clampFloor(
          _transformedMinY4(bounds, mb, md, mty),
          clipY0,
          clipY1,
          -1,
        );
        final bx1 = _clampCeil(
          _transformedMaxX4(bounds, ma, mc, mtx),
          clipX0,
          clipX1,
          1,
        );
        final by1 = _clampCeil(
          _transformedMaxY4(bounds, mb, md, mty),
          clipY0,
          clipY1,
          1,
        );
        final bw = bx1 - bx0;
        final bh = by1 - by0;
        if (bw > 0 && bh > 0) {
          final paint = layer.child == null ? layer.group?.singlePaint : null;
          if (paint != null &&
              (paint.gradient == null ||
                  (nativeDst != null &&
                      isNativeGradientSupported &&
                      !paint.gradient!.hasFocalPoint))) {
            _renderLayerInto(
              layer,
              frame,
              alpha,
              dst,
              dstOriginX,
              dstOriginY,
              dstStride,
              bx0,
              by0,
              bx1,
              by1,
              ma,
              mb,
              mc,
              md,
              mtx,
              mty,
              clipMask,
              ws,
              depth,
              stableTransform,
              useNative,
              bm,
            );
            return;
          }
          final prof = fastlottieProfileEnabled ? ws.profiler : null;
          if (fastlottieProfileEnabled &&
              prof != null &&
              prof.analyzeStructure) {
            prof.complexBlendLayers++;
          }
          final tBlendClear0 =
              fastlottieProfileEnabled && prof != null && prof.measureTiming
              ? prof.nowTicks()
              : 0;
          final layerBufPlane = ws._acquireScratch(depth * 2, bw * bh);
          if (useNative) {
            simdClearPixels(layerBufPlane, bw * bh);
          } else {
            SwarBlender.clearPixels(layerBufPlane.typedList, bw * bh);
          }
          if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
            prof.complexCompositeTicks += prof.nowTicks() - tBlendClear0;
          }

          _renderLayerInto(
            layer,
            frame,
            alpha,
            layerBufPlane,
            bx0,
            by0,
            bw,
            bx0,
            by0,
            bx1,
            by1,
            ma,
            mb,
            mc,
            md,
            mtx,
            mty,
            clipMask,
            ws,
            depth + 1,
            stableTransform,
            useNative,
            0,
            true,
            true,
          );

          final tBlendComp0 =
              fastlottieProfileEnabled && prof != null && prof.measureTiming
              ? prof.nowTicks()
              : 0;
          final nativeComposited =
              nativeDst != null &&
              nativeBlendRect(
                nativeDst,
                (by0 - dstOriginY) * dstStride + bx0 - dstOriginX,
                dstStride,
                layerBufPlane,
                bw,
                bh,
                bm,
              );
          if (!nativeComposited) {
            SwarBlender.compositeBlended(
              dst.typedList,
              bx0 - dstOriginX,
              by0 - dstOriginY,
              dstStride,
              layerBufPlane.typedList,
              0,
              0,
              bw,
              bw,
              bh,
              bm,
            );
          }
          if (fastlottieProfileEnabled && prof != null) {
            if (prof.measureTiming) {
              prof.complexCompositeTicks += prof.nowTicks() - tBlendComp0;
            }
            prof.recordRootComposite(
              dst,
              dstOriginX,
              dstOriginY,
              dstStride,
              bx0,
              by0,
              bx1,
              by1,
            );
          }
        }
      }
    }
    return;
  }

  final isLuma = layer.matteType == 3 || layer.matteType == 4;

  // Tight world-to-device pixel box for target layer (+ 1px padding for AA).
  final targetBounds = ws._bounds4;
  if (!layer.writeWorldBounds(frame, targetBounds, ws._tmpBounds4)) return;
  final tx0 = _clampFloor(
    _transformedMinX4(targetBounds, ma, mc, mtx),
    clipX0,
    clipX1,
    -1,
  );
  final ty0 = _clampFloor(
    _transformedMinY4(targetBounds, mb, md, mty),
    clipY0,
    clipY1,
    -1,
  );
  final tx1 = _clampCeil(
    _transformedMaxX4(targetBounds, ma, mc, mtx),
    clipX0,
    clipX1,
    1,
  );
  final ty1 = _clampCeil(
    _transformedMaxY4(targetBounds, mb, md, mty),
    clipY0,
    clipY1,
    1,
  );
  if (tx0 >= tx1 || ty0 >= ty1) return;

  var mx0 = clipX0, my0 = clipY0, mx1 = clipX0, my1 = clipY0;
  if (matte.writeWorldBounds(frame, targetBounds, ws._tmpBounds4)) {
    mx0 = _clampFloor(
      _transformedMinX4(targetBounds, ma, mc, mtx),
      tx0,
      tx1,
      -1,
    );
    my0 = _clampFloor(
      _transformedMinY4(targetBounds, mb, md, mty),
      ty0,
      ty1,
      -1,
    );
    mx1 = _clampCeil(_transformedMaxX4(targetBounds, ma, mc, mtx), tx0, tx1, 1);
    my1 = _clampCeil(_transformedMaxY4(targetBounds, mb, md, mty), ty0, ty1, 1);
  }
  final overlap = mx0 < mx1 && my0 < my1;
  if (!isDstOut && !overlap) return;
  if (isDstOut && !overlap && bm == 0 && clipMask == null) {
    _renderLayerInto(
      layer,
      frame,
      alpha,
      dst,
      dstOriginX,
      dstOriginY,
      dstStride,
      tx0,
      ty0,
      tx1,
      ty1,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      clipMask,
      ws,
      depth,
      stableTransform,
      useNative,
    );
    return;
  }

  // For dstIn: only rasterize target within overlap bbox!
  final bx0 = isDstOut ? tx0 : mx0;
  final by0 = isDstOut ? ty0 : my0;
  final bx1 = isDstOut ? tx1 : mx1;
  final by1 = isDstOut ? ty1 : my1;
  final bw = bx1 - bx0;
  final bh = by1 - by0;
  final boxPixels = bw * bh;

  final prof = fastlottieProfileEnabled ? ws.profiler : null;
  if (fastlottieProfileEnabled && prof != null && prof.analyzeStructure) {
    prof.complexMatteLayers++;
  }
  final tMatteClear0 =
      fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  final layerBufPlane = ws._acquireScratch(depth * 2, boxPixels);
  if (useNative) {
    simdClearPixels(layerBufPlane, boxPixels);
  } else {
    SwarBlender.clearPixels(layerBufPlane.typedList, boxPixels);
  }
  if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
    prof.complexCompositeTicks += prof.nowTicks() - tMatteClear0;
  }
  _renderLayerInto(
    layer,
    frame,
    alpha,
    layerBufPlane,
    bx0,
    by0,
    bw,
    bx0,
    by0,
    bx1,
    by1,
    ma,
    mb,
    mc,
    md,
    mtx,
    mty,
    null,
    ws,
    depth + 1,
    stableTransform,
    useNative,
    0,
    true,
    true,
  );

  final tMatteClear1 =
      fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  final matteBufPlane = ws._acquireScratch(depth * 2 + 1, boxPixels);
  if (useNative) {
    simdClearPixels(matteBufPlane, boxPixels);
  } else {
    SwarBlender.clearPixels(matteBufPlane.typedList, boxPixels);
  }
  if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
    prof.complexCompositeTicks += prof.nowTicks() - tMatteClear1;
  }
  if (overlap) {
    _renderLayerInto(
      matte,
      frame,
      matteParentAlpha,
      matteBufPlane,
      bx0,
      by0,
      bw,
      mx0,
      my0,
      mx1,
      my1,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      null,
      ws,
      depth + 1,
      stableTransform,
      useNative,
      0,
      true,
      true,
      !isLuma,
    );
  }

  // Composite matte into layerBuf, and blend layerBuf onto dst.
  final tMatteComp0 =
      fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  if (clipMask != null) {
    compositeMatteWithClipMaskDart(
      dst.typedList,
      dstOriginX,
      dstOriginY,
      dstStride,
      layerBufPlane.typedList,
      matteBufPlane.typedList,
      bw,
      bh,
      bx0,
      by0,
      isDstOut,
      isLuma,
      bm,
      clipMask,
    );
  } else if (bm == 0 &&
      useNative &&
      nativeCompositeMatte(
        dst,
        dstOriginX,
        dstOriginY,
        dstStride,
        layerBufPlane,
        matteBufPlane,
        bw,
        bh,
        bx0,
        by0,
        isDstOut,
        isLuma,
      )) {
    if (fastlottieTelemetryEnabled) ws._backend.nativeMatteComposites++;
  } else {
    compositeMatteDart(
      dst.typedList,
      dstOriginX,
      dstOriginY,
      dstStride,
      layerBufPlane.typedList,
      matteBufPlane.typedList,
      bw,
      bh,
      bx0,
      by0,
      isDstOut,
      isLuma,
      bm,
    );
  }
  if (fastlottieProfileEnabled && prof != null) {
    if (prof.measureTiming) {
      prof.complexCompositeTicks += prof.nowTicks() - tMatteComp0;
    }
    prof.recordRootComposite(
      dst,
      dstOriginX,
      dstOriginY,
      dstStride,
      bx0,
      by0,
      bx1,
      by1,
    );
  }
}

@pragma('vm:prefer-inline')
double _transformedMinX4(Float64List b, double ma, double mc, double mtx) =>
    (ma * (ma >= 0 ? b[0] : b[2])) + (mc * (mc >= 0 ? b[1] : b[3])) + mtx;

@pragma('vm:prefer-inline')
double _transformedMinY4(Float64List b, double mb, double md, double mty) =>
    (mb * (mb >= 0 ? b[0] : b[2])) + (md * (md >= 0 ? b[1] : b[3])) + mty;

@pragma('vm:prefer-inline')
double _transformedMaxX4(Float64List b, double ma, double mc, double mtx) =>
    (ma * (ma >= 0 ? b[2] : b[0])) + (mc * (mc >= 0 ? b[3] : b[1])) + mtx;

@pragma('vm:prefer-inline')
double _transformedMaxY4(Float64List b, double mb, double md, double mty) =>
    (mb * (mb >= 0 ? b[2] : b[0])) + (md * (md >= 0 ? b[3] : b[1])) + mty;

@pragma('vm:prefer-inline')
int _clampFloor(double v, int lo, int hi, [int pad = 0]) {
  if (v.isNaN || v <= lo - pad) return lo;
  if (v >= hi - pad) return hi;
  final f = v.floor() + pad;
  return f < lo ? lo : (f > hi ? hi : f);
}

@pragma('vm:prefer-inline')
int _clampCeil(double v, int lo, int hi, [int pad = 0]) {
  if (v.isNaN || v <= lo - pad) return lo;
  if (v >= hi - pad) return hi;
  final c = v.ceil() + pad;
  return c < lo ? lo : (c > hi ? hi : c);
}

void _composeAffine(
  _Transform t,
  double frame,
  double pa,
  double pb,
  double pc,
  double pd,
  double ptx,
  double pty,
  Float64List out, [
  int base = 0,
]) {
  if (t.isSpatialIdentity) {
    out[base] = pa;
    out[base + 1] = pb;
    out[base + 2] = pc;
    out[base + 3] = pd;
    out[base + 4] = ptx;
    out[base + 5] = pty;
    return;
  }
  if (t.isTranslationOnly) {
    t._evalTranslation(frame);
    final dx = t._dx, dy = t._dy;
    out[base] = pa;
    out[base + 1] = pb;
    out[base + 2] = pc;
    out[base + 3] = pd;
    out[base + 4] = ptx + pa * dx + pc * dy;
    out[base + 5] = pty + pb * dx + pd * dy;
    return;
  }
  final m = t.matrix(frame);
  final la = m[0], lb = m[1], lc = m[2], ld = m[3], ltx = m[4], lty = m[5];
  out[base] = pa * la + pc * lb;
  out[base + 1] = pb * la + pd * lb;
  out[base + 2] = pa * lc + pc * ld;
  out[base + 3] = pb * lc + pd * ld;
  out[base + 4] = pa * ltx + pc * lty + ptx;
  out[base + 5] = pb * ltx + pd * lty + pty;
}

// Evaluate an uncached parent prefix in reverse traversal order. Shared
// parents stop the walk at their first live matrix in this generation.
void _composeLayerChain(
  _Layer layer,
  double frame,
  double a,
  double b,
  double c,
  double d,
  double tx,
  double ty,
  RasterWorkspace ws,
  Float64List out,
) {
  final slab = ws._activeParentMats;
  final chain = ws._layerChain;
  var n = 0;
  for (var p = layer.parent; p != null; p = p.parent) {
    if (slab != null && slab.stamp[p.index] == slab.gen) {
      final base = p.index * 6;
      final mats = slab.mats;
      a = mats[base];
      b = mats[base + 1];
      c = mats[base + 2];
      d = mats[base + 3];
      tx = mats[base + 4];
      ty = mats[base + 5];
      break;
    }
    if (n == chain.length) chain.add(null);
    chain[n++] = p;
  }
  while (n > 0) {
    final p = chain[--n]!;
    chain[n] = null;
    _composeAffine(p.transform, frame, a, b, c, d, tx, ty, out);
    a = out[0];
    b = out[1];
    c = out[2];
    d = out[3];
    tx = out[4];
    ty = out[5];
    if (slab != null) {
      final base = p.index * 6;
      final mats = slab.mats;
      mats[base] = a;
      mats[base + 1] = b;
      mats[base + 2] = c;
      mats[base + 3] = d;
      mats[base + 4] = tx;
      mats[base + 5] = ty;
      slab.stamp[p.index] = slab.gen;
    }
  }
  _composeAffine(layer.transform, frame, a, b, c, d, tx, ty, out);
}

void _renderLayerInto(
  _Layer layer,
  double frame,
  int parentAlpha,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws,
  int depth,
  bool stableTransform, [
  bool useNative = true,
  int blendMode = 0,
  bool applyMaskAlpha = true,
  bool isolated = false,
  bool alphaOnly = false,
  bool rawShadowContent = false,
  bool applyFill = true,
  bool applyDropShadow = true,
  bool applyBlur = true,
]) {
  if (!layer.visible(frame)) return;
  final nativeDst = useNative ? dst : null;
  final alpha = rawShadowContent ? 255 : layer.layerAlpha(frame, parentAlpha);
  final maskAlpha = applyMaskAlpha ? layer.singleMaskAlpha(frame) : 255;
  if (alpha == 0 || maskAlpha == 0) return;

  final dropShadow = applyDropShadow && !rawShadowContent && !alphaOnly
      ? layer.dropShadow
      : null;
  if (dropShadow != null) {
    final (dx, dy, sigma, argb) = dropShadow.evaluate(frame);
    final shadowAlpha = SwarBlender.div255(
      (argb >>> 24) * SwarBlender.div255(alpha * maskAlpha),
    );
    if (shadowAlpha > 0) {
      final bounds = ws._bounds4;
      if (layer.writeWorldBounds(frame, bounds, ws._tmpBounds4)) {
        final devDx = ma * dx + mc * dy;
        final devDy = mb * dx + md * dy;
        final scaleX = math.sqrt(ma * ma + mb * mb);
        final scaleY = math.sqrt(mc * mc + md * md);
        final devSigmaX = sigma * scaleX;
        final devSigmaY = sigma * scaleY;
        final padX = blurRadius(devSigmaX, 512);
        final padY = blurRadius(devSigmaY, 512);
        final ox0 = _clampFloor(
          _transformedMinX4(bounds, ma, mc, mtx),
          clipX0,
          clipX1,
          -1,
        );
        final oy0 = _clampFloor(
          _transformedMinY4(bounds, mb, md, mty),
          clipY0,
          clipY1,
          -1,
        );
        final ox1 = _clampCeil(
          _transformedMaxX4(bounds, ma, mc, mtx),
          clipX0,
          clipX1,
          1,
        );
        final oy1 = _clampCeil(
          _transformedMaxY4(bounds, mb, md, mty),
          clipY0,
          clipY1,
          1,
        );
        if (ox0 < ox1 && oy0 < oy1) {
          final bx0 = math.max(0, ox0 - padX);
          final by0 = math.max(0, oy0 - padY);
          final bx1 = ox1 + padX;
          final by1 = oy1 + padY;
          final bw = bx1 - bx0;
          final bh = by1 - by0;
          if (bw > 0 && bh > 0 && bw * bh <= 16 * 1024 * 1024) {
            final shadowPlane = ws._acquireScratch(depth * 2 + 1, bw * bh);
            if (useNative) {
              simdClearPixels(shadowPlane, bw * bh);
            } else {
              SwarBlender.clearPixels(shadowPlane.typedList, bw * bh);
            }
            _renderLayerInto(
              layer,
              frame,
              255,
              shadowPlane,
              bx0,
              by0,
              bw,
              bx0,
              by0,
              bx1,
              by1,
              ma,
              mb,
              mc,
              md,
              mtx + devDx,
              mty + devDy,
              null,
              ws,
              depth + 1,
              stableTransform,
              useNative,
              0,
              true,
              true,
              true,
              false,
              applyFill,
              false,
              applyBlur,
            );
            // Tint silhouette alpha with premultiplied drop-shadow color.
            final sr = (argb >>> 16) & 0xFF;
            final sg = (argb >>> 8) & 0xFF;
            final sb = argb & 0xFF;
            final px = shadowPlane.typedList;
            final totalPx = bw * bh;
            for (var i = 0; i < totalPx; i++) {
              final pa = px[i] >>> 24;
              if (pa == 0) continue;
              final sa = SwarBlender.div255(pa * shadowAlpha);
              if (sa == 0) {
                px[i] = 0;
              } else {
                px[i] =
                    (sa << 24) |
                    (SwarBlender.div255(sr * sa) << 16) |
                    (SwarBlender.div255(sg * sa) << 8) |
                    SwarBlender.div255(sb * sa);
              }
            }
            var hasPixels = true;
            if (devSigmaX > 0.0 || devSigmaY > 0.0) {
              final surf = PixelBufferSurface.borrowed(
                bw,
                bh,
                shadowPlane,
                rowStride: bw,
              );
              hasPixels = blurSurfaceInto(
                surf,
                devSigmaX,
                devSigmaY,
                math.max(bw, clipX1),
                math.max(bh, clipY1),
                ws._acquireBlurTemp,
                ws._blurOutRect,
                preferNative: useNative,
                weightScratch: ws._blurWeights,
              );
            }
            if (hasPixels) {
              if (ws._tileActive && identical(dst, ws._tileDst)) {
                ws._flushTilesMidFrame();
              }
              final effectiveBlend = blendMode == 0
                  ? layer.blendMode
                  : blendMode;
              _compositeScratchRegion(
                dst,
                dstOriginX,
                dstOriginY,
                dstStride,
                shadowPlane,
                bx0,
                by0,
                bw,
                ox0,
                oy0,
                ox1,
                oy1,
                clipMask,
                effectiveBlend,
              );
            }
          }
        }
      }
    }
    if (dropShadow.shadowOnly) return;
    _renderLayerInto(
      layer,
      frame,
      parentAlpha,
      dst,
      dstOriginX,
      dstOriginY,
      dstStride,
      clipX0,
      clipY0,
      clipX1,
      clipY1,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      clipMask,
      ws,
      depth,
      stableTransform,
      useNative,
      blendMode,
      applyMaskAlpha,
      isolated,
      alphaOnly,
      rawShadowContent,
      applyFill,
      false,
      applyBlur,
    );
    return;
  }

  final blur = applyBlur && !rawShadowContent ? layer.blurEffect : null;
  if (blur != null) {
    final (lsx, lsy) = blur.sigmas(frame);
    final sigmaX = lsx * math.sqrt(ma * ma + mb * mb);
    final sigmaY = lsy * math.sqrt(mc * mc + md * md);
    if (sigmaX > 0.0 || sigmaY > 0.0) {
      final bounds = ws._bounds4;
      if (!layer.writeWorldBounds(frame, bounds, ws._tmpBounds4)) return;
      final ox0 = _clampFloor(
        _transformedMinX4(bounds, ma, mc, mtx),
        clipX0,
        clipX1,
        -1,
      );
      final oy0 = _clampFloor(
        _transformedMinY4(bounds, mb, md, mty),
        clipY0,
        clipY1,
        -1,
      );
      final ox1 = _clampCeil(
        _transformedMaxX4(bounds, ma, mc, mtx),
        clipX0,
        clipX1,
        1,
      );
      final oy1 = _clampCeil(
        _transformedMaxY4(bounds, mb, md, mty),
        clipY0,
        clipY1,
        1,
      );
      if (ox0 >= ox1 || oy0 >= oy1) return;
      final padX = blurRadius(sigmaX, 512);
      final padY = blurRadius(sigmaY, 512);
      final bx0 = math.max(0, ox0 - padX);
      final by0 = math.max(0, oy0 - padY);
      final bx1 = ox1 + padX;
      final by1 = oy1 + padY;
      final bw = bx1 - bx0;
      final bh = by1 - by0;
      if (bw > 0 && bh > 0 && bw * bh <= 16 * 1024 * 1024) {
        final blurPlane = ws._acquireScratch(depth * 2, bw * bh);
        if (useNative) {
          simdClearPixels(blurPlane, bw * bh);
        } else {
          SwarBlender.clearPixels(blurPlane.typedList, bw * bh);
        }
        _renderLayerInto(
          layer,
          frame,
          parentAlpha,
          blurPlane,
          bx0,
          by0,
          bw,
          bx0,
          by0,
          bx1,
          by1,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          null,
          ws,
          depth + 1,
          stableTransform,
          useNative,
          0,
          applyMaskAlpha,
          true,
          alphaOnly,
          rawShadowContent,
          applyFill,
          false,
          false,
        );
        final surf = PixelBufferSurface.borrowed(
          bw,
          bh,
          blurPlane,
          rowStride: bw,
        );
        if (blurSurfaceInto(
          surf,
          sigmaX,
          sigmaY,
          math.max(bw, clipX1),
          math.max(bh, clipY1),
          ws._acquireBlurTemp,
          ws._blurOutRect,
          preferNative: useNative,
          weightScratch: ws._blurWeights,
        )) {
          if (ws._tileActive && identical(dst, ws._tileDst)) {
            ws._flushTilesMidFrame();
          }
          final effectiveBlend = blendMode == 0 ? layer.blendMode : blendMode;
          _compositeScratchRegion(
            dst,
            dstOriginX,
            dstOriginY,
            dstStride,
            blurPlane,
            bx0,
            by0,
            bw,
            ox0,
            oy0,
            ox1,
            oy1,
            clipMask,
            effectiveBlend,
          );
        }
        return;
      }
    }
  }
  final shadow =
      rawShadowContent || alphaOnly && alpha == 255 && maskAlpha == 255
      ? null
      : layer.innerShadow;
  if (shadow != null) {
    final bounds = ws._bounds4;
    if (!layer.writeWorldBounds(frame, bounds, ws._tmpBounds4)) return;
    const shadowBoundPad = 65537;
    final left = _clampFloor(
      _transformedMinX4(bounds, ma, mc, mtx),
      clipX0 - shadowBoundPad,
      clipX1 + shadowBoundPad,
      -1,
    );
    final top = _clampFloor(
      _transformedMinY4(bounds, mb, md, mty),
      clipY0 - shadowBoundPad,
      clipY1 + shadowBoundPad,
      -1,
    );
    final right = _clampCeil(
      _transformedMaxX4(bounds, ma, mc, mtx),
      clipX0 - shadowBoundPad,
      clipX1 + shadowBoundPad,
      1,
    );
    final bottom = _clampCeil(
      _transformedMaxY4(bounds, mb, md, mty),
      clipY0 - shadowBoundPad,
      clipY1 + shadowBoundPad,
      1,
    );
    final x0 = math.max(left, clipX0), y0 = math.max(top, clipY0);
    final x1 = math.min(right, clipX1), y1 = math.min(bottom, clipY1);
    if (x0 >= x1 || y0 >= y1) return;
    // The style follows the layer transform, but still scales with the
    // composition (including any enclosing precomp). Clamp to the maximum
    // software viewport + 2 so fixed-point shifts cannot wrap dart2js 32-bit
    // bitwise ops or trigger signed int32 overflow UB in native kernels.
    const maxShadowOffset = 65537.0;
    final rawDx = ma * shadow.dx + mc * shadow.dy;
    final rawDy = mb * shadow.dx + md * shadow.dy;
    final dx = rawDx.isFinite
        ? rawDx.clamp(-maxShadowOffset, maxShadowOffset)
        : 0.0;
    final dy = rawDy.isFinite
        ? rawDy.clamp(-maxShadowOffset, maxShadowOffset)
        : 0.0;
    final shiftX = (dx * 256).round();
    final shiftY = (dy * 256).round();
    // dart2js `>>` returns an unsigned uint32 on negative operands; recover the
    // signed 32-bit floor quotient so positive shadow offsets do not wrap to +4e9.
    final stepX = (-shiftX >> 8).toSigned(32);
    final stepY = (-shiftY >> 8).toSigned(32);
    final weightX = -shiftX & 255, weightY = -shiftY & 255;
    // Include alpha just outside the output clip when the shifted sample
    // needs it. Shift negative sample coordinates into non-negative scratch
    // space so 16-bit RleSpans never clip the output window or forge x=0/y=0 edges.
    final reqSx0 = math.min(x0, x0 + stepX);
    final reqSy0 = math.min(y0, y0 + stepY);
    final reqSx1 = math.max(x1, x1 + stepX + (weightX == 0 ? 0 : 1));
    final reqSy1 = math.max(y1, y1 + stepY + (weightY == 0 ? 0 : 1));
    var rawSx0 = math.min(x0, math.max(left, reqSx0));
    var rawSy0 = math.min(y0, math.max(top, reqSy0));
    var rawSx1 = math.max(x1, math.min(right, reqSx1));
    var rawSy1 = math.max(y1, math.min(bottom, reqSy1));
    if (rawSx1 - rawSx0 > 65535) {
      rawSx0 = math.max(rawSx0, x1 - 65535);
      rawSx1 = math.min(rawSx1, rawSx0 + 65535);
    }
    if (rawSy1 - rawSy0 > 65535) {
      rawSy0 = math.max(rawSy0, y1 - 65535);
      rawSy1 = math.min(rawSy1, rawSy0 + 65535);
    }
    if (rawSx0 >= 0 && rawSx1 > 65535) rawSx1 = 65535;
    if (rawSy0 >= 0 && rawSy1 > 65535) rawSy1 = 65535;
    const maxShadowScratchPixels = 16 * 1024 * 1024;
    if ((rawSx1 - rawSx0) * (rawSy1 - rawSy0) > maxShadowScratchPixels) {
      rawSx0 = x0;
      rawSy0 = y0;
      rawSx1 = x1;
      rawSy1 = y1;
    }
    final shiftOffX = rawSx0 < 0 ? -rawSx0 : 0;
    final shiftOffY = rawSy0 < 0 ? -rawSy0 : 0;
    final renderSx0 = rawSx0 + shiftOffX;
    final renderSy0 = rawSy0 + shiftOffY;
    final renderSx1 = rawSx1 + shiftOffX;
    final renderSy1 = rawSy1 + shiftOffY;
    final reuse =
        isolated &&
        clipMask == null &&
        shiftOffX == 0 &&
        shiftOffY == 0 &&
        rawSx0 == x0 &&
        rawSy0 == y0 &&
        rawSx1 == x1 &&
        rawSy1 == y1;
    final w = renderSx1 - renderSx0, h = renderSy1 - renderSy0;
    final plane = reuse ? dst : ws._acquireScratch(depth * 2, w * h);
    final renderOx = reuse ? dstOriginX : renderSx0;
    final renderOy = reuse ? dstOriginY : renderSy0;
    final srcOx = reuse ? dstOriginX : rawSx0;
    final srcOy = reuse ? dstOriginY : rawSy0;
    final stride = reuse ? dstStride : w;
    if (!reuse) {
      if (ws.preferNative) {
        simdClearPixels(plane, w * h);
      } else {
        SwarBlender.clearPixels(plane.typedList, w * h);
      }
    }
    // Render the unclipped silhouette (clipMask: null) so enclosing parent
    // masks do not carve false inner-shadow borders; apply clipMask once on composite.
    final prevMatsShadow = ws._activeParentMats;
    ws._activeParentMats = null;
    try {
      _renderLayerInto(
        layer,
        frame,
        255,
        plane,
        renderOx,
        renderOy,
        stride,
        renderSx0,
        renderSy0,
        renderSx1,
        renderSy1,
        ma,
        mb,
        mc,
        md,
        mtx + shiftOffX,
        mty + shiftOffY,
        null,
        ws,
        reuse ? depth : depth + 1,
        stableTransform,
        reuse ? useNative : ws.preferNative,
        0,
        false,
        false,
        false,
        true,
      );
    } finally {
      ws._activeParentMats = prevMatsShadow;
    }
    final opacity = SwarBlender.div255(alpha * maskAlpha);
    final skipTint = alphaOnly || (shiftX == 0 && shiftY == 0);
    if (!skipTint &&
        clipMask == null &&
        blendMode == 0 &&
        nativeDst != null &&
        stride == w &&
        srcOx == rawSx0 &&
        srcOy == rawSy0 &&
        (!reuse || opacity == 255) &&
        nativeInnerShadow(
          nativeDst,
          (y0 - dstOriginY) * dstStride + x0 - dstOriginX,
          dstStride,
          plane,
          w,
          h,
          x0 - rawSx0,
          y0 - rawSy0,
          x1 - x0,
          y1 - y0,
          stepX,
          stepY,
          weightX,
          weightY,
          ((255 - shadow.channel(16)) << 16) |
              ((255 - shadow.channel(8)) << 8) |
              (255 - shadow.channel(0)),
          opacity,
        )) {
      return;
    }
    compositeInnerShadow(
      shadow.argb,
      opacity,
      blendMode,
      plane.typedList,
      srcOx,
      srcOy,
      stride,
      (rawSx0, rawSy0, rawSx1, rawSy1),
      dst.typedList,
      dstOriginX,
      dstOriginY,
      dstStride,
      (x0, y0, x1, y1),
      stepX,
      stepY,
      weightX,
      weightY,
      reuse,
      skipTint,
      clipMask,
    );
    return;
  }
  final fill = applyFill ? layer.fillEffect : null;
  final color = fill?.argb(frame);
  final argb = alphaOnly && color != null && color >>> 24 == 255 ? null : color;
  if (maskAlpha != 255 || argb != null) {
    final opacity = argb == null
        ? maskAlpha
        : SwarBlender.div255((argb >>> 24) * maskAlpha);
    if (opacity == 0) return;
    final bounds = ws._bounds4;
    if (!layer.writeWorldBounds(frame, bounds, ws._tmpBounds4)) return;
    final x0 = _clampFloor(
      _transformedMinX4(bounds, ma, mc, mtx),
      clipX0,
      clipX1,
      -1,
    );
    final y0 = _clampFloor(
      _transformedMinY4(bounds, mb, md, mty),
      clipY0,
      clipY1,
      -1,
    );
    final x1 = _clampCeil(
      _transformedMaxX4(bounds, ma, mc, mtx),
      clipX0,
      clipX1,
      1,
    );
    final y1 = _clampCeil(
      _transformedMaxY4(bounds, mb, md, mty),
      clipY0,
      clipY1,
      1,
    );
    final w = x1 - x0, h = y1 - y0;
    if (w <= 0 || h <= 0) return;
    final plane = ws._acquireScratch(depth * 2, w * h);
    if (useNative) {
      simdClearPixels(plane, w * h);
    } else {
      SwarBlender.clearPixels(plane.typedList, w * h);
    }
    _renderLayerInto(
      layer,
      frame,
      parentAlpha,
      plane,
      x0,
      y0,
      w,
      x0,
      y0,
      x1,
      y1,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
      clipMask,
      ws,
      depth + 1,
      stableTransform,
      useNative,
      0,
      false,
      false,
      alphaOnly,
      false,
      false,
    );
    final pixels = plane.typedList;
    final target = dst.typedList;
    var row = (y0 - dstOriginY) * dstStride + x0 - dstOriginX;
    for (var y = 0; y < h; y++, row += dstStride) {
      for (var x = 0; x < w; x++) {
        final p = pixels[y * w + x];
        if (p == 0) continue;
        final src = argb == null
            ? SwarBlender.scalePremul255(p, opacity)
            : SwarBlender.scalePremul255(
                0xff000000 | (argb & 0xffffff),
                SwarBlender.div255((p >>> 24) * opacity),
              );
        final i = row + x;
        target[i] = blendMode == 0
            ? SwarBlender.blendSrcOver(src, target[i])
            : SwarBlender.blendPixel(src, target[i], blendMode);
      }
    }
    return;
  }

  // Build parent->child transform chain iteratively into affine matrix.
  var ca = ma, cb = mb, cc = mc, cd = md, ctx = mtx, cty = mty;
  if (layer.hasAnySpatialTransform) {
    final parent = layer.parent;
    final m = ws._stackMatrix(depth);
    if (parent == null) {
      _composeAffine(layer.transform, frame, ca, cb, cc, cd, ctx, cty, m);
    } else {
      _composeLayerChain(layer, frame, ca, cb, cc, cd, ctx, cty, ws, m);
    }
    ca = m[0];
    cb = m[1];
    cc = m[2];
    cd = m[3];
    ctx = m[4];
    cty = m[5];
  }

  final stable = stableTransform && layer.hasStaticSpatialChain;
  RleSpans? effectiveClipMask = clipMask;
  var effClipX0 = clipX0,
      effClipY0 = clipY0,
      effClipX1 = clipX1,
      effClipY1 = clipY1;
  final masks = layer.masks;
  if (masks != null && layer.hasActiveMasks) {
    // Retain the mask before intersecting any ancestor coverage. An ancestor's
    // animated mask can change even while this transform and clip box are fixed.
    final retainMask =
        ws.retainCoverage && stable && layer.hasStaticMaskCoverage;
    final retained = retainMask
        ? ws._retained(
            layer,
            ca,
            cb,
            cc,
            cd,
            ctx,
            cty,
            clipX0,
            clipY0,
            clipX1,
            clipY1,
          )
        : null;
    RleSpans layerMaskSpans;
    if (retained == null) {
      layerMaskSpans = ws._acquireMaskSpans(depth);
      _rasterLayerMask(
        masks,
        frame,
        ca,
        cb,
        cc,
        cd,
        ctx,
        cty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        layerMaskSpans,
        ws,
      );
      if (retainMask) {
        ws._retain(
          layer,
          ca,
          cb,
          cc,
          cd,
          ctx,
          cty,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
          layerMaskSpans,
        );
      }
    } else {
      layerMaskSpans = retained;
    }
    if (layerMaskSpans.spanCount == 0) return;
    if (clipMask != null) {
      final intersected = ws._acquireMaskSpans(depth, intersect: true);
      RleSpans.intersect(layerMaskSpans, clipMask, intersected);
      if (intersected.spanCount == 0) return;
      effectiveClipMask = intersected;
    } else {
      effectiveClipMask = layerMaskSpans;
    }
    effClipX0 = math.max(effClipX0, effectiveClipMask.minX);
    effClipY0 = math.max(effClipY0, effectiveClipMask.minY);
    effClipX1 = math.min(effClipX1, effectiveClipMask.maxX);
    effClipY1 = math.min(effClipY1, effectiveClipMask.maxY);
    if (effClipX0 >= effClipX1 || effClipY0 >= effClipY1) return;
  }

  final group = layer.group;
  final child = layer.child;
  final layerImage = layer.image;
  // Isolate layers carrying complex fractional-opacity masks (multi-mask,
  // subtract, or inverted mask with < 100% opacity) so overlapping paints and
  // precomp children are masked once as a unit, matching VectorCanvas saveLayer(dstIn).
  final isRotatedPrecompOnly =
      group == null &&
      layerImage == null &&
      child != null &&
      !(cb.abs() < 1e-9 && cc.abs() < 1e-9);
  final isolateComplexMask =
      !isRotatedPrecompOnly &&
      effectiveClipMask != null &&
      masks != null &&
      layer.hasActiveMasks &&
      layer._hasComplexMaskOpacity(frame);
  final NativePixelBuffer renderDst;
  final int renderOx, renderOy, renderStride, renderBlend;
  final RleSpans? renderClipMask;
  if (isolateComplexMask) {
    final w = effClipX1 - effClipX0;
    final h = effClipY1 - effClipY0;
    renderDst = ws._acquireScratch(depth * 2, w * h);
    if (useNative) {
      simdClearPixels(renderDst, w * h);
    } else {
      SwarBlender.clearPixels(renderDst.typedList, w * h);
    }
    renderOx = effClipX0;
    renderOy = effClipY0;
    renderStride = w;
    renderBlend = 0;
    renderClipMask = null;
  } else {
    renderDst = dst;
    renderOx = dstOriginX;
    renderOy = dstOriginY;
    renderStride = dstStride;
    renderBlend = blendMode;
    renderClipMask = effectiveClipMask;
  }
  if (group != null) {
    _renderGroupInto(
      group,
      frame,
      alpha,
      renderDst,
      renderOx,
      renderOy,
      renderStride,
      effClipX0,
      effClipY0,
      effClipX1,
      effClipY1,
      ca,
      cb,
      cc,
      cd,
      ctx,
      cty,
      renderClipMask,
      ws,
      depth + 1,
      stable,
      useNative,
      renderBlend,
    );
  }

  if (layerImage != null) {
    _renderImageInto(
      layerImage,
      alpha,
      renderDst,
      renderOx,
      renderOy,
      renderStride,
      effClipX0,
      effClipY0,
      effClipX1,
      effClipY1,
      ca,
      cb,
      cc,
      cd,
      ctx,
      cty,
      renderClipMask,
      ws,
      useNative,
      renderBlend,
    );
  }

  if (child != null) {
    final childFrame = layer.childFrame(frame);
    final cw = child.width, ch = child.height;
    // Precomps containing non-normal blend modes must always isolate against a
    // clean transparent backdrop (matching VectorCanvas `_Compiler.draw` and Lottie/AE
    // precomp semantics), regardless of whether the precomp is axis-aligned or
    // rotated.
    final isolateChildBlend = child.hasNonNormalBlend;
    // Axis-aligned clip rect when no rotation/skew (cb == 0 && cc == 0), else precomp scratch.
    if (cb.abs() < 1e-9 && cc.abs() < 1e-9) {
      final childBounds = ws._bounds4;
      final bool hasChildBounds;
      if (isolateChildBlend) {
        hasChildBounds = child.writeWorldBounds(
          childFrame,
          childBounds,
          ws._tmpBounds4,
        );
      } else {
        childBounds[0] = 0.0;
        childBounds[1] = 0.0;
        childBounds[2] = cw;
        childBounds[3] = ch;
        hasChildBounds = true;
      }
      if (hasChildBounds) {
        final pad = isolateChildBlend ? 1 : 0;
        final nx0 = _clampFloor(
          _transformedMinX4(childBounds, ca, cc, ctx),
          effClipX0,
          effClipX1,
          -pad,
        );
        final nx1 = _clampCeil(
          _transformedMaxX4(childBounds, ca, cc, ctx),
          effClipX0,
          effClipX1,
          pad,
        );
        final ny0 = _clampFloor(
          _transformedMinY4(childBounds, cb, cd, cty),
          effClipY0,
          effClipY1,
          -pad,
        );
        final ny1 = _clampCeil(
          _transformedMaxY4(childBounds, cb, cd, cty),
          effClipY0,
          effClipY1,
          pad,
        );
        if (nx0 < nx1 && ny0 < ny1) {
          if (!isolateChildBlend) {
            _renderCompilerInto(
              child,
              childFrame,
              alpha,
              renderDst,
              renderOx,
              renderOy,
              renderStride,
              nx0,
              ny0,
              nx1,
              ny1,
              ca,
              cb,
              cc,
              cd,
              ctx,
              cty,
              renderClipMask,
              ws,
              depth + 1,
              stable,
              useNative,
            );
          } else {
            final bw = nx1 - nx0, bh = ny1 - ny0;
            final preDepth = isolateComplexMask ? depth + 1 : depth;
            final preBufPlane = ws._acquireScratch(preDepth * 2, bw * bh);
            if (useNative) {
              simdClearPixels(preBufPlane, bw * bh);
            } else {
              SwarBlender.clearPixels(preBufPlane.typedList, bw * bh);
            }
            _renderCompilerInto(
              child,
              childFrame,
              255,
              preBufPlane,
              nx0,
              ny0,
              bw,
              nx0,
              ny0,
              nx1,
              ny1,
              ca,
              cb,
              cc,
              cd,
              ctx,
              cty,
              null,
              ws,
              preDepth + 1,
              stable,
              useNative,
            );
            if (renderClipMask != null) {
              final preBuf = preBufPlane.typedList;
              final target = renderDst.typedList;
              final count = renderClipMask.spanCount * 2;
              final sdata = renderClipMask.data;
              for (var k = 0; k < count; k += 2) {
                final w0 = sdata[k], w1 = sdata[k + 1];
                final y = w0 >>> 16;
                if (y < ny0 || y >= ny1) continue;
                final x = w0 & 0xFFFF;
                final len = w1 >>> 8;
                final sx0 = x < nx0 ? nx0 : x;
                final sx1 = (x + len) > nx1 ? nx1 : (x + len);
                if (sx0 >= sx1) continue;
                final cov = (w1 & 0xFF) + 1;
                final sRow = (y - ny0) * bw - nx0;
                final dRow = (y - renderOy) * renderStride - renderOx;
                for (var cx = sx0; cx < sx1; cx++) {
                  final p = preBuf[sRow + cx];
                  if (p == 0) continue;
                  var scaled = cov == 256 ? p : SwarBlender.scalePremul(p, cov);
                  if (alpha != 255) {
                    scaled = SwarBlender.scalePremul255(scaled, alpha);
                  }
                  if (scaled == 0) continue;
                  final i = dRow + cx;
                  target[i] = renderBlend == 0
                      ? SwarBlender.blendSrcOver(scaled, target[i])
                      : SwarBlender.blendPixel(scaled, target[i], renderBlend);
                }
              }
            } else if (!useNative ||
                !nativeBlendRectAlpha(
                  renderDst,
                  (ny0 - renderOy) * renderStride + (nx0 - renderOx),
                  renderStride,
                  preBufPlane,
                  bw,
                  bh,
                  renderBlend,
                  alpha,
                )) {
              SwarBlender.compositeBlended(
                renderDst.typedList,
                nx0 - renderOx,
                ny0 - renderOy,
                renderStride,
                preBufPlane.typedList,
                0,
                0,
                bw,
                bw,
                bh,
                renderBlend,
                alpha: alpha,
              );
            }
          }
        }
      }
    } else {
      // Rotated/skewed precomp: when there is no blend isolation and all child
      // content fits strictly inside [0, 0, cw, ch], the precomp rect clips
      // nothing — render directly into renderDst with zero scratch allocation.
      final childBounds = ws._bounds4;
      if (child.writeWorldBounds(
        childFrame,
        childBounds,
        ws._tmpBounds4,
        clipToBounds: false,
      )) {
        final fitsInside =
            childBounds[0] >= 0.0 &&
            childBounds[1] >= 0.0 &&
            childBounds[2] <= cw &&
            childBounds[3] <= ch;
        if (fitsInside && !isolateChildBlend) {
          final rx0 = _clampFloor(
            _transformedMinX4(childBounds, ca, cc, ctx),
            effClipX0,
            effClipX1,
            -1,
          );
          final ry0 = _clampFloor(
            _transformedMinY4(childBounds, cb, cd, cty),
            effClipY0,
            effClipY1,
            -1,
          );
          final rx1 = _clampCeil(
            _transformedMaxX4(childBounds, ca, cc, ctx),
            effClipX0,
            effClipX1,
            1,
          );
          final ry1 = _clampCeil(
            _transformedMaxY4(childBounds, cb, cd, cty),
            effClipY0,
            effClipY1,
            1,
          );
          if (rx0 < rx1 && ry0 < ry1) {
            _renderCompilerInto(
              child,
              childFrame,
              alpha,
              renderDst,
              renderOx,
              renderOy,
              renderStride,
              rx0,
              ry0,
              rx1,
              ry1,
              ca,
              cb,
              cc,
              cd,
              ctx,
              cty,
              renderClipMask,
              ws,
              depth + 1,
              stable,
              useNative,
            );
          }
        } else {
          // Clamp child bounds to precomp rect before sizing the scratch plane.
          if (childBounds[0] < 0.0) childBounds[0] = 0.0;
          if (childBounds[1] < 0.0) childBounds[1] = 0.0;
          if (childBounds[2] > cw) childBounds[2] = cw;
          if (childBounds[3] > ch) childBounds[3] = ch;
          if (childBounds[0] < childBounds[2] &&
              childBounds[1] < childBounds[3]) {
            final rx0 = _clampFloor(
              _transformedMinX4(childBounds, ca, cc, ctx),
              effClipX0,
              effClipX1,
              -1,
            );
            final ry0 = _clampFloor(
              _transformedMinY4(childBounds, cb, cd, cty),
              effClipY0,
              effClipY1,
              -1,
            );
            final rx1 = _clampCeil(
              _transformedMaxX4(childBounds, ca, cc, ctx),
              effClipX0,
              effClipX1,
              1,
            );
            final ry1 = _clampCeil(
              _transformedMaxY4(childBounds, cb, cd, cty),
              effClipY0,
              effClipY1,
              1,
            );
            if (rx0 < rx1 && ry0 < ry1) {
              final bw = rx1 - rx0, bh = ry1 - ry0;
              final preDepth = isolateComplexMask ? depth + 1 : depth;
              final preBufPlane = ws._acquireScratch(preDepth * 2, bw * bh);
              if (useNative) {
                simdClearPixels(preBufPlane, bw * bh);
              } else {
                SwarBlender.clearPixels(preBufPlane.typedList, bw * bh);
              }
              final childAlpha = isolateChildBlend ? 255 : alpha;
              final childCompositeAlpha = isolateChildBlend ? alpha : 255;
              _renderCompilerInto(
                child,
                childFrame,
                childAlpha,
                preBufPlane,
                rx0,
                ry0,
                bw,
                rx0,
                ry0,
                rx1,
                ry1,
                ca,
                cb,
                cc,
                cd,
                ctx,
                cty,
                null,
                ws,
                preDepth + 1,
                stable,
                useNative,
              );
              // Rasterize transformed precomp clip rect into ws._clipSpans.
              ws._polyPath
                ..clear()
                ..beginContour(true)
                ..addVertex(ctx, cty)
                ..addVertex(ca * cw + ctx, cb * cw + cty)
                ..addVertex(ca * cw + cc * ch + ctx, cb * cw + cd * ch + cty)
                ..addVertex(cc * ch + ctx, cd * ch + cty)
                ..endContour();
              ws._backend.rasterize(
                ws._polyPath,
                false,
                ws._clipSpans,
                rx0,
                ry0,
                rx1,
                ry1,
              );
              var spansToBlend = ws._clipSpans;
              if (renderClipMask != null) {
                RleSpans.intersect(
                  ws._clipSpans,
                  renderClipMask,
                  ws._intersectSpans,
                );
                spansToBlend = ws._intersectSpans;
              }
              final count = spansToBlend.spanCount * 2;
              final sdata = spansToBlend.data;
              final preBuf = preBufPlane.typedList;
              final target = renderDst.typedList;
              for (var k = 0; k < count; k += 2) {
                final w0 = sdata[k], w1 = sdata[k + 1];
                final y = w0 >>> 16,
                    x = w0 & 0xFFFF,
                    len = w1 >>> 8,
                    cov = (w1 & 0xFF) + 1;
                final sRow = (y - ry0) * bw + (x - rx0);
                final dRow = (y - renderOy) * renderStride + (x - renderOx);
                for (var c = 0; c < len; c++) {
                  final p = preBuf[sRow + c];
                  if (p != 0) {
                    var scaled = cov == 256
                        ? p
                        : SwarBlender.scalePremul(p, cov);
                    if (childCompositeAlpha != 255) {
                      scaled = SwarBlender.scalePremul255(
                        scaled,
                        childCompositeAlpha,
                      );
                    }
                    if (scaled == 0) continue;
                    final i = dRow + c;
                    target[i] = renderBlend == 0
                        ? SwarBlender.blendSrcOver(scaled, target[i])
                        : SwarBlender.blendPixel(
                            scaled,
                            target[i],
                            renderBlend,
                          );
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  if (isolateComplexMask) {
    final sdata = effectiveClipMask.data;
    final count = effectiveClipMask.spanCount * 2;
    final srcPx = renderDst.typedList;
    final target = dst.typedList;
    for (var k = 0; k < count; k += 2) {
      final w0 = sdata[k], w1 = sdata[k + 1];
      final y = w0 >>> 16,
          x = w0 & 0xFFFF,
          len = w1 >>> 8,
          cov = (w1 & 0xFF) + 1;
      final sRow = (y - renderOy) * renderStride + (x - renderOx);
      final dRow = (y - dstOriginY) * dstStride + (x - dstOriginX);
      for (var c = 0; c < len; c++) {
        final p = srcPx[sRow + c];
        if (p == 0) continue;
        final scaled = cov == 256 ? p : SwarBlender.scalePremul(p, cov);
        final i = dRow + c;
        target[i] = blendMode == 0
            ? SwarBlender.blendSrcOver(scaled, target[i])
            : SwarBlender.blendPixel(scaled, target[i], blendMode);
      }
    }
  }
}

@pragma('vm:prefer-inline')
double _localFlatness(double maxScale) {
  if (maxScale <= 1e-6) return 0.25;
  final tolerance = 0.25 / maxScale;
  if (tolerance < 0.005) return 0.005;
  return tolerance < 1.5 ? tolerance : 1.5;
}

void _rasterLayerMask(
  List<_Mask> masks,
  double frame,
  double ca,
  double cb,
  double cc,
  double cd,
  double ctx,
  double cty,
  int x0,
  int y0,
  int x1,
  int y1,
  RleSpans out,
  RasterWorkspace ws,
) {
  // Only the resulting spans survive descent into a child layer. Finish
  // all geometry work here, before any nested masks reuse these paths.
  final maskPoly = ws._maskPoly ??= PolyPath();
  final scaleX = math.sqrt(ca * ca + cb * cb);
  final scaleY = math.sqrt(cc * cc + cd * cd);
  final maxScale = math.max(scaleX, scaleY);
  final localFlatness = _localFlatness(maxScale);
  final flatnessSq = localFlatness * localFlatness;
  final localPoly = ws._maskLocalPoly ??= PolyPath();

  void rasterMask(_Mask mask, RleSpans target) {
    localPoly.clear();
    maskPoly.clear();
    _flattenLeaf(mask.geometry, frame, flatnessSq, localPoly);
    maskPoly.appendTransformed(localPoly, ca, cb, cc, cd, ctx, cty);
    ws._backend.rasterize(maskPoly, false, target, x0, y0, x1, y1);
    final amount = mask.expand?.scalar(frame) ?? 0;
    if (amount == 0 || target.spanCount == 0 && amount < 0) return;
    final band = ws._strokePoly..clear();
    _expandMaskBand(localPoly, amount, localFlatness, band, ws._strokeScratch);
    maskPoly.clear();
    maskPoly.appendTransformed(band, ca, cb, cc, cd, ctx, cty);
    final edge = ws._acquireBooleanSpans(3);
    final original = ws._acquireBooleanSpans(4);
    ws._backend.rasterize(maskPoly, false, edge, x0, y0, x1, y1);
    target.swap(original);
    RleSpans.combine(original, edge, target, amount > 0 ? 2 : 3);
  }

  if (masks.length == 1 && masks.single.clipsToPathAlone) {
    // Single-mask opacity is applied when compositing the rendered layer.
    rasterMask(masks.single, out);
  } else {
    final operand = ws._acquireBooleanSpans(0);
    final previous = ws._acquireBooleanSpans(1);
    final full = ws._acquireBooleanSpans(2);
    var started = false;
    for (final mask in masks) {
      if (mask.mode == 'n') continue;
      final op = switch (mask.mode) {
        's' => 3,
        'i' => 4,
        'f' => 5,
        _ => 2,
      };
      rasterMask(mask, operand);
      final opacity = (_clampPercent(mask.opacity.scalar(frame)) * 2.56)
          .round()
          .clamp(0, 256);
      if (opacity != 256) operand.scaleCoverage(opacity);
      if (mask.inverted || (!started && op == 3)) {
        if (full.spanCount == 0) {
          for (var y = y0; y < y1; y++) {
            full.addSpan(y, x0, x1 - x0, 256);
          }
        }
        if (mask.inverted) {
          operand.swap(previous);
          RleSpans.combine(full, previous, operand, 3);
        }
      }
      if (!started && op != 3) {
        out.swap(operand);
      } else if (!started) {
        RleSpans.combine(full, operand, out, op);
      } else {
        out.swap(previous);
        RleSpans.combine(previous, operand, out, op);
      }
      started = true;
    }
  }
}

void _expandMaskBand(
  PolyPath outline,
  double amount,
  double flatness,
  PolyPath band,
  StrokeScratch scratch,
) {
  // Filled mask contours are implicitly closed. Add or remove a round band
  // in mask space so nonuniform transforms also scale the expansion.
  for (var i = 0; i < outline.contourCount; i++) {
    outline.contourClosed[i] = 1;
  }
  expandStroke(outline, amount.abs(), 2, 2, 4, flatness, band, scratch);
}

void _renderGroupInto(
  _Group group,
  double frame,
  int alpha,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws,
  int depth,
  bool stableTransform, [
  bool useNative = true,
  int blendMode = 0,
]) {
  final transform = group.transform;
  final nextAlpha = transform.isFullyOpaque
      ? alpha
      : (alpha * _clampOpacityPercent(transform.opacity.scalar(frame)) / 100)
            .round()
            .clamp(0, 255);
  if (nextAlpha == 0) return;

  var ga = ma, gb = mb, gc = mc, gd = md, gtx = mtx, gty = mty;
  if (!transform.isSpatialIdentity) {
    final m = ws._stackMatrix(depth);
    _composeAffine(transform, frame, ma, mb, mc, md, mtx, mty, m);
    ga = m[0];
    gb = m[1];
    gc = m[2];
    gd = m[3];
    gtx = m[4];
    gty = m[5];
  }

  final stable = stableTransform && transform.isSpatialStatic;
  final draws = group.softwareDraws;
  for (var i = draws.length - 1; i >= 0; i--) {
    final d = draws[i];
    if (d is _Group) {
      _renderGroupInto(
        d,
        frame,
        nextAlpha,
        dst,
        dstOriginX,
        dstOriginY,
        dstStride,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        ga,
        gb,
        gc,
        gd,
        gtx,
        gty,
        clipMask,
        ws,
        depth + 1,
        stable,
        useNative,
        blendMode,
      );
    } else if (d is _RepeaterDraw) {
      final n = d.copyCount(frame);
      if (n > 0) {
        final shift = d.offset.scalar(frame);
        final cm = d._mat6;
        final repStable = stable && d.isStatic;
        for (var c = n - 1; c >= 0; c--) {
          final a = d.copyAlpha(frame, nextAlpha, c, n);
          if (a == 0) continue;
          final t = (d.mode == 1 ? c : n - 1 - c) + shift;
          d.writeCopyMatrix(frame, t, cm);
          final ca = ga * cm[0] + gc * cm[1];
          final cb = gb * cm[0] + gd * cm[1];
          final cc = ga * cm[2] + gc * cm[3];
          final cd = gb * cm[2] + gd * cm[3];
          final ctx = ga * cm[4] + gc * cm[5] + gtx;
          final cty = gb * cm[4] + gd * cm[5] + gty;
          _renderGroupInto(
            d.content,
            frame,
            a,
            dst,
            dstOriginX,
            dstOriginY,
            dstStride,
            clipX0,
            clipY0,
            clipX1,
            clipY1,
            ca,
            cb,
            cc,
            cd,
            ctx,
            cty,
            clipMask,
            ws,
            depth + 1,
            repStable,
            useNative,
            blendMode,
          );
        }
      }
    } else if (d is _Style) {
      _renderStyleInto(
        d,
        frame,
        nextAlpha,
        dst,
        dstOriginX,
        dstOriginY,
        dstStride,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        ga,
        gb,
        gc,
        gd,
        gtx,
        gty,
        clipMask,
        ws,
        stable,
        useNative,
        blendMode,
      );
    }
  }
}

void _renderImageInto(
  LottieImageAsset asset,
  int alpha,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws, [
  bool useNative = true,
  int blendMode = 0,
]) {
  if (alpha <= 0) return;
  final px = asset.pixelImage;
  if (px == null) return;
  final iw = asset.effectiveWidth;
  final ih = asset.effectiveHeight;
  if (iw <= 0 || ih <= 0) return;

  final det = ma * md - mb * mc;
  if (!det.isFinite || det.abs() < 1e-12) return;

  // Trim completely transparent outer borders (padded by 1 texel for bilinear
  // filtering) so shadows/glows with large empty margins skip rasterization.
  final trim = px.nonZeroBounds;
  if (trim.right <= trim.left || trim.bottom <= trim.top) return;
  final invPw = iw / px.width;
  final invPh = ih / px.height;
  final qx0 = (trim.left > 0 ? trim.left - 1 : 0) * invPw;
  final qy0 = (trim.top > 0 ? trim.top - 1 : 0) * invPh;
  final qx1 = (trim.right < px.width ? trim.right + 1 : px.width) * invPw;
  final qy1 = (trim.bottom < px.height ? trim.bottom + 1 : px.height) * invPh;

  // Compute transformed quad corners (qx0,qy0), (qx1,qy0), (qx1,qy1), (qx0,qy1).
  final x00 = ma * qx0 + mc * qy0 + mtx;
  final y00 = mb * qx0 + md * qy0 + mty;
  final x10 = ma * qx1 + mc * qy0 + mtx;
  final y10 = mb * qx1 + md * qy0 + mty;
  final x11 = ma * qx1 + mc * qy1 + mtx;
  final y11 = mb * qx1 + md * qy1 + mty;
  final x01 = ma * qx0 + mc * qy1 + mtx;
  final y01 = mb * qx0 + md * qy1 + mty;

  var minX = x00;
  var maxX = x00;
  if (x10 < minX) minX = x10;
  if (x10 > maxX) maxX = x10;
  if (x11 < minX) minX = x11;
  if (x11 > maxX) maxX = x11;
  if (x01 < minX) minX = x01;
  if (x01 > maxX) maxX = x01;

  var minY = y00;
  var maxY = y00;
  if (y10 < minY) minY = y10;
  if (y10 > maxY) maxY = y10;
  if (y11 < minY) minY = y11;
  if (y11 > maxY) maxY = y11;
  if (y01 < minY) minY = y01;
  if (y01 > maxY) maxY = y01;

  final x0 = _clampFloor(minX, clipX0, clipX1);
  final y0 = _clampFloor(minY, clipY0, clipY1);
  final x1 = _clampCeil(maxX, clipX0, clipX1);
  final y1 = _clampCeil(maxY, clipY0, clipY1);
  if (x0 >= x1 || y0 >= y1) return;

  final poly = ws._workPolyB
    ..clear()
    ..beginContour(true)
    ..addVertex(x00, y00)
    ..addVertex(x10, y10)
    ..addVertex(x11, y11)
    ..addVertex(x01, y01)
    ..endContour();

  ws._backend.rasterize(poly, false, ws._spans, x0, y0, x1, y1);
  RleSpans spans = ws._spans;
  if (clipMask != null) {
    RleSpans.intersect(spans, clipMask, ws._intersectSpans);
    spans = ws._intersectSpans;
  }
  if (spans.spanCount == 0) return;

  if (ws._tileActive && identical(dst, ws._tileDst)) {
    ws._flushTilesMidFrame();
  }

  final invDet = 1.0 / det;
  final la = md * invDet;
  final lb = -mb * invDet;
  final lc = -mc * invDet;
  final ld = ma * invDet;
  final ltx = -(la * mtx + lc * mty);
  final lty = -(lb * mtx + ld * mty);
  final sx = px.width / iw;
  final sy = px.height / ih;
  final deviceToImage = Affine2D(
    la * sx,
    lb * sy,
    lc * sx,
    ld * sy,
    ltx * sx,
    lty * sy,
  );

  final sampler = SoftwareImageSampler(
    px,
    tileX: TileMode2D.clamp,
    tileY: TileMode2D.clamp,
    filterQuality: FilterQuality2D.medium,
    deviceToImage: deviceToImage,
  );

  if (useNative &&
      isNativeImageSupported &&
      blendMode == 0 &&
      sampler.supportsSingleMipSpans) {
    final mip = sampler.primaryMip;
    final srcBuf = ws._obtainNativeImage(mip);
    if (srcBuf != null) {
      final mipInv = sampler.mipInverse(deviceToImage);
      RleSpans nativeSpans = spans;
      var invTx = mipInv.tx;
      var invTy = mipInv.ty;
      if (dstOriginX != 0 || dstOriginY != 0) {
        final shifted = ws._imageShiftedSpans..clear();
        final srcWords = spans.data;
        final spanCount = spans.spanCount;
        for (var i = 0; i < spanCount * 2; i += 2) {
          final xy = srcWords[i];
          final run = srcWords[i + 1];
          final sy = ((xy >>> 16) & 65535) - dstOriginY;
          final sx = (xy & 65535) - dstOriginX;
          if (sy >= 0 && sx >= 0) {
            shifted.addSpan(sy, sx, run >>> 8, (run & 255) + 1);
          }
        }
        nativeSpans = shifted;
        invTx += mipInv.a * dstOriginX + mipInv.c * dstOriginY;
        invTy += mipInv.b * dstOriginX + mipInv.d * dstOriginY;
      }
      if (nativeSpans.spanCount == 0) return;
      if (nativeImageSpans(
        dst,
        dstStride,
        nativeSpans.buffer,
        nativeSpans.spanCount,
        srcBuf,
        mip.width,
        mip.height,
        mip.width,
        mipInv.a,
        mipInv.b,
        mipInv.c,
        mipInv.d,
        invTx,
        invTy,
        TileMode2D.clamp.index,
        TileMode2D.clamp.index,
        1, // bilinear
        alpha,
      )) {
        return;
      }
    }
  }

  final dstPx = dst.typedList;
  final words = spans.data;
  final a = deviceToImage.a;
  final b = deviceToImage.b;
  final c = deviceToImage.c;
  final d = deviceToImage.d;
  final tx = deviceToImage.tx;
  final ty = deviceToImage.ty;

  for (var i = 0; i < spans.spanCount * 2; i += 2) {
    final xy = words[i];
    final run = words[i + 1];
    final y = (xy >>> 16) & 65535;
    final x = xy & 65535;
    final len = run >>> 8;
    final coverage = (run & 255) + 1;
    final row = (y - dstOriginY) * dstStride - dstOriginX;
    final py = y + 0.5;
    var u = a * (x + 0.5) + c * py + tx;
    var v = b * (x + 0.5) + d * py + ty;
    final end = x + len;

    if (blendMode == 0) {
      if (coverage == 256 && alpha == 255) {
        for (var col = x; col < end; col++) {
          final s = sampler.sample(u, v);
          if (s != 0) {
            final sa = s >>> 24;
            dstPx[row + col] = sa == 255
                ? s
                : SwarBlender.blendSrcOver(s, dstPx[row + col]);
          }
          u += a;
          v += b;
        }
      } else {
        final alphaScale = (alpha * coverage + 128) >> 8;
        if (alphaScale == 0) continue;
        for (var col = x; col < end; col++) {
          final raw = sampler.sample(u, v);
          if (raw != 0) {
            final s = alphaScale == 255
                ? raw
                : SwarBlender.scalePremul255(raw, alphaScale);
            if (s != 0) {
              dstPx[row + col] = SwarBlender.blendSrcOver(s, dstPx[row + col]);
            }
          }
          u += a;
          v += b;
        }
      }
    } else {
      final alphaScale = coverage == 256
          ? alpha
          : ((alpha * coverage + 128) >> 8);
      if (alphaScale == 0) continue;
      for (var col = x; col < end; col++) {
        final raw = sampler.sample(u, v);
        if (raw != 0) {
          final s = alphaScale == 255
              ? raw
              : SwarBlender.scalePremul255(raw, alphaScale);
          if (s != 0) {
            final idx = row + col;
            dstPx[idx] = SwarBlender.blendPixel(s, dstPx[idx], blendMode);
          }
        }
        u += a;
        v += b;
      }
    }
  }
}

void _renderStyleInto(
  _Style style,
  double frame,
  int alpha,
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RleSpans? clipMask,
  RasterWorkspace ws,
  bool stableTransform, [
  bool useNative = true,
  int blendMode = 0,
]) {
  final prof = fastlottieProfileEnabled ? ws.profiler : null;
  if (fastlottieProfileEnabled && prof != null && prof.analyzeStructure) {
    prof.stylesVisited++;
  }
  final a = (alpha * _clampOpacityPercent(style.opacity.scalar(frame)) / 100)
      .round()
      .clamp(0, 255);
  if (a == 0) {
    if (fastlottieProfileEnabled && prof != null && prof.analyzeStructure) {
      prof.stylesCulledOpacity++;
    }
    return;
  }
  final canFuseSolid =
      clipMask == null && style.gradient == null && blendMode == 0;
  final canTileGradient =
      clipMask == null &&
      style.gradient != null &&
      !style.gradient!.hasFocalPoint &&
      blendMode == 0 &&
      isNativeGradientSupported;
  final tileEligible =
      ws._tileActive &&
      (canFuseSolid || canTileGradient) &&
      useNative &&
      !ws.retainLoopCoverage &&
      identical(dst, ws._tileDst) &&
      dstOriginX == 0 &&
      dstOriginY == 0 &&
      clipX0 >= 0 &&
      clipY0 >= 0 &&
      clipX1 <= ws._tileW &&
      clipY1 <= ws._tileH;
  final retainStyle =
      ws.retainCoverage &&
      !tileEligible &&
      stableTransform &&
      style.hasStaticCoverage;
  final retainLoop = ws.retainLoopCoverage && !retainStyle;
  final loopFrameKey = style.hasStaticCoverage ? 0.0 : frame;
  var spans = retainStyle
      ? ws._retained(
          style,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
        )
      : (retainLoop
            ? ws._retainedLoop(
                style,
                loopFrameKey,
                ma,
                mb,
                mc,
                md,
                mtx,
                mty,
                clipX0,
                clipY0,
                clipX1,
                clipY1,
              )
            : null);
  final captureLoop = retainLoop && spans == null && ws._canInsertLoopCoverage;
  final captureAny = retainStyle || captureLoop;
  if (spans == null) {
    if (!style.stroke && style.hasBooleanFill) {
      if (ws._tileActive && identical(dst, ws._tileDst)) {
        ws._flushTilesMidFrame();
      }
      final bounds4 = ws._bounds4;
      if (!style.writeDrawBounds(frame, bounds4, ws._tmpBounds4)) return;
      final bx0 = _clampFloor(
        _transformedMinX4(bounds4, ma, mc, mtx),
        clipX0,
        clipX1,
        -2,
      );
      final by0 = _clampFloor(
        _transformedMinY4(bounds4, mb, md, mty),
        clipY0,
        clipY1,
        -2,
      );
      final bx1 = _clampCeil(
        _transformedMaxX4(bounds4, ma, mc, mtx),
        clipX0,
        clipX1,
        2,
      );
      final by1 = _clampCeil(
        _transformedMaxY4(bounds4, mb, md, mty),
        clipY0,
        clipY1,
        2,
      );
      if (bx0 >= bx1 || by0 >= by1) {
        if (fastlottieProfileEnabled && prof != null && prof.analyzeStructure) {
          prof.stylesCulledBounds++;
        }
        return;
      }
      if (fastlottieProfileEnabled && prof != null && prof.analyzeStructure) {
        prof.pathBooleanFill++;
      }
      spans = ws._spans;
      final tBool0 =
          fastlottieProfileEnabled && prof != null && prof.measureTiming
          ? prof.nowTicks()
          : 0;
      if (style.sourceCount == 1) {
        _rasterBooleanSource(
          style.sourceAt(0),
          frame,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          bx0,
          by0,
          bx1,
          by1,
          style.evenOdd,
          spans,
          ws,
          0,
        );
      } else {
        _rasterBooleanSources(
          style.sources,
          0,
          style.sourceCount,
          frame,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          bx0,
          by0,
          bx1,
          by1,
          style.evenOdd,
          spans,
          ws,
          0,
        );
      }
      if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
        prof.geoPrepTicks += prof.nowTicks() - tBool0;
      }
    } else {
      final useTile = tileEligible && !captureAny;
      if (ws._tileActive && !useTile && identical(dst, ws._tileDst)) {
        ws._flushTilesMidFrame();
      }
      if (canFuseSolid && useNative && !captureAny) {
        final staticLeaf = style.staticFillLeaf;
        if (staticLeaf != null) {
          final bounds4 = ws._bounds4;
          if (!style.writeDrawBounds(frame, bounds4, ws._tmpBounds4)) return;
          final x0 = _clampFloor(
            _transformedMinX4(bounds4, ma, mc, mtx),
            clipX0,
            clipX1,
            -2,
          );
          final y0 = _clampFloor(
            _transformedMinY4(bounds4, mb, md, mty),
            clipY0,
            clipY1,
            -2,
          );
          final x1 = _clampCeil(
            _transformedMaxX4(bounds4, ma, mc, mtx),
            clipX0,
            clipX1,
            2,
          );
          final y1 = _clampCeil(
            _transformedMaxY4(bounds4, mb, md, mty),
            clipY0,
            clipY1,
            2,
          );
          if (x0 >= x1 || y0 >= y1) {
            if (fastlottieProfileEnabled &&
                prof != null &&
                prof.analyzeStructure) {
              prof.stylesCulledBounds++;
            }
            return;
          }
          final tStaticPoly0 =
              fastlottieProfileEnabled && prof != null && prof.measureTiming
              ? prof.nowTicks()
              : 0;
          final cached = ws._staticPolyline(staticLeaf, frame);
          if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
            prof.geoPrepTicks += prof.nowTicks() - tStaticPoly0;
          }
          if (cached.contourCount == 0) return;
          final color = _stylePremul(style, frame, a);
          final tXformFfi0 =
              fastlottieProfileEnabled && prof != null && prof.measureTiming
              ? prof.nowTicks()
              : 0;
          final okXform = useTile
              ? ws._tilePushPolyXform(
                  cached,
                  ma,
                  mb,
                  mc,
                  md,
                  mtx,
                  mty,
                  style.evenOdd,
                  x0,
                  y0,
                  x1,
                  y1,
                  color,
                )
              : ws._backend.rasterizeSolidTransformed(
                  cached,
                  ma,
                  mb,
                  mc,
                  md,
                  mtx,
                  mty,
                  style.evenOdd,
                  x0,
                  y0,
                  x1,
                  y1,
                  dst,
                  dstOriginX,
                  dstOriginY,
                  dstStride,
                  color,
                );
          if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
            prof.ffiSolidXformTicks += prof.nowTicks() - tXformFfi0;
          }
          if (okXform) {
            if (fastlottieProfileEnabled && prof != null) {
              if (prof.analyzeStructure) prof.pathStaticXformFused++;
              _recordStyleDrawn(
                prof,
                style,
                frame,
                a,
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
                x0,
                y0,
                x1,
                y1,
                isOpaqueSolid: (color >>> 24) == 255,
                solidColor: color,
                blendMode: 0,
                hasClipMask: false,
              );
            }
            return;
          }
          if (useTile) ws._flushTilesMidFrame();
        }
      }
      final source = style.dynamicBezierFillLeaf;
      if (source != null &&
          canFuseSolid &&
          useNative &&
          !captureAny &&
          ws.fuseFillTransforms) {
        {
          final pts = source.track.at(frame);
          final count = pts.length ~/ 6;
          if (count >= 1 &&
              count <= 128 &&
              style.writeDrawBounds(frame, ws._bounds4, ws._tmpBounds4)) {
            final bounds4 = ws._bounds4;
            final x0 = _clampFloor(
              _transformedMinX4(bounds4, ma, mc, mtx),
              clipX0,
              clipX1,
              -2,
            );
            final y0 = _clampFloor(
              _transformedMinY4(bounds4, mb, md, mty),
              clipY0,
              clipY1,
              -2,
            );
            final x1 = _clampCeil(
              _transformedMaxX4(bounds4, ma, mc, mtx),
              clipX0,
              clipX1,
              2,
            );
            final y1 = _clampCeil(
              _transformedMaxY4(bounds4, mb, md, mty),
              clipY0,
              clipY1,
              2,
            );
            if (x0 >= x1 || y0 >= y1) {
              if (fastlottieProfileEnabled &&
                  prof != null &&
                  prof.analyzeStructure) {
                prof.stylesCulledBounds++;
              }
              return;
            }
            var closingCurve = source.closed;
            if (source.closures.isNotEmpty) {
              final kf = source.track.keyframes!;
              if (frame <= kf.firstTime) {
                closingCurve = source.closures.first.$1;
              } else if (frame >= kf.lastTime) {
                closingCurve = source.closures.last.$1;
              } else {
                final (startClosed, endClosed) =
                    source.closures[source.track.segmentIndex];
                closingCurve = startClosed && endClosed;
              }
            }
            final color = _stylePremul(style, frame, a);
            final tBezFfi0 =
                fastlottieProfileEnabled && prof != null && prof.measureTiming
                ? prof.nowTicks()
                : 0;
            final okBez = useTile
                ? ws._tilePushBezier(
                    pts,
                    count,
                    closingCurve,
                    ma,
                    mb,
                    mc,
                    md,
                    mtx,
                    mty,
                    0.0625,
                    style.evenOdd,
                    x0,
                    y0,
                    x1,
                    y1,
                    color,
                  )
                : ws._backend.bezierFillSolid(
                    pts,
                    count,
                    closingCurve,
                    ma,
                    mb,
                    mc,
                    md,
                    mtx,
                    mty,
                    0.0625,
                    style.evenOdd,
                    x0,
                    y0,
                    x1,
                    y1,
                    dst,
                    dstOriginX,
                    dstOriginY,
                    dstStride,
                    color,
                  );
            if (fastlottieProfileEnabled &&
                prof != null &&
                prof.measureTiming) {
              prof.ffiBezierSolidTicks += prof.nowTicks() - tBezFfi0;
            }
            if (okBez) {
              if (fastlottieProfileEnabled && prof != null) {
                if (prof.analyzeStructure) prof.pathDynBezierFused++;
                _recordStyleDrawn(
                  prof,
                  style,
                  frame,
                  a,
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
                  x0,
                  y0,
                  x1,
                  y1,
                  isOpaqueSolid: (color >>> 24) == 255,
                  solidColor: color,
                  blendMode: 0,
                  hasClipMask: false,
                );
              }
              return;
            }
            if (useTile) ws._flushTilesMidFrame();
          }
        }
      }
      if (style.stroke &&
          canFuseSolid &&
          useNative &&
          !captureAny &&
          ws._nativeStroke) {
        final strokeWidth = style.width.scalar(frame);
        if (strokeWidth <= 0) return;
        final localBounds = ws._bounds4;
        if (!style.writeDrawBounds(frame, localBounds, ws._tmpBounds4)) return;
        final x0 = _clampFloor(
          _transformedMinX4(localBounds, ma, mc, mtx),
          clipX0,
          clipX1,
          -2,
        );
        final y0 = _clampFloor(
          _transformedMinY4(localBounds, mb, md, mty),
          clipY0,
          clipY1,
          -2,
        );
        final x1 = _clampCeil(
          _transformedMaxX4(localBounds, ma, mc, mtx),
          clipX0,
          clipX1,
          2,
        );
        final y1 = _clampCeil(
          _transformedMaxY4(localBounds, mb, md, mty),
          clipY0,
          clipY1,
          2,
        );
        if (x0 >= x1 || y0 >= y1) {
          if (fastlottieProfileEnabled &&
              prof != null &&
              prof.analyzeStructure) {
            prof.stylesCulledBounds++;
          }
          return;
        }
        final scaleX = math.sqrt(ma * ma + mb * mb);
        final scaleY = math.sqrt(mc * mc + md * md);
        final maxScale = math.max(scaleX, scaleY);
        final localFlatness = _localFlatness(maxScale);
        final bezStroke = style.bezierStrokeLeaf;
        // The tile command carries a single closed flag for both the
        // contour and the final cubic. A morph can need a straight close.
        if (useTile && bezStroke != null) {
          final pts = bezStroke.track.at(frame);
          final count = pts.length ~/ 6;
          var closed = bezStroke.closed;
          var closingCurve = closed;
          if (bezStroke.closures.isNotEmpty) {
            final kf = bezStroke.track.keyframes!;
            if (frame <= kf.firstTime) {
              closed = closingCurve = bezStroke.closures.first.$1;
            } else if (frame >= kf.lastTime) {
              closed = closingCurve = bezStroke.closures.last.$1;
            } else {
              final (startClosed, endClosed) =
                  bezStroke.closures[bezStroke.track.segmentIndex];
              closed = startClosed;
              closingCurve = startClosed && endClosed;
            }
          }
          if (closed == closingCurve && count >= 1 && count <= 128) {
            final color = _stylePremul(style, frame, a);
            final tStrokeFfi0 =
                fastlottieProfileEnabled && prof != null && prof.measureTiming
                ? prof.nowTicks()
                : 0;
            final okBezStroke = ws._tilePushBezierStroke(
              pts,
              count,
              closingCurve,
              strokeWidth * 0.5,
              style.cap,
              style.join,
              style.miter,
              localFlatness,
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
            if (fastlottieProfileEnabled &&
                prof != null &&
                prof.measureTiming) {
              prof.ffiSolidTicks += prof.nowTicks() - tStrokeFfi0;
            }
            if (okBezStroke) {
              if (fastlottieProfileEnabled && prof != null) {
                if (prof.analyzeStructure) prof.pathSolidFused++;
                _recordStyleDrawn(
                  prof,
                  style,
                  frame,
                  a,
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
                  x0,
                  y0,
                  x1,
                  y1,
                  isOpaqueSolid: (color >>> 24) == 255,
                  solidColor: color,
                  blendMode: 0,
                  hasClipMask: false,
                );
              }
              return;
            }
          }
        }
        // Paint and placement can change independently of the local outline.
        final candidate =
            useTile && ws.retainCoverage && style.hasStaticCoverage
            ? ws._strokeCandidate(style, localFlatness)
            : null;
        var outline = candidate?.path;
        PolyPath finalLocalPoly = ws._polyPath;
        if (outline == null) {
          final flatnessSq = localFlatness * localFlatness;
          final tStrokePrep0 =
              fastlottieProfileEnabled && prof != null && prof.measureTiming
              ? prof.nowTicks()
              : 0;
          finalLocalPoly.clear();
          for (var i = style.sourceCount - 1; i >= 0; i--) {
            _appendSourceLocal(
              style.sourceAt(i),
              frame,
              1.0,
              0.0,
              0.0,
              1.0,
              0.0,
              0.0,
              flatnessSq,
              finalLocalPoly,
              ws,
            );
          }
          if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
            final dt = prof.nowTicks() - tStrokePrep0;
            prof.geoFlattenTicks += dt;
            prof.geoPrepTicks += dt;
          }
          if (finalLocalPoly.contourCount == 0) return;
          final dash = style.dash;
          if (dash != null) {
            final tDash0 =
                fastlottieProfileEnabled && prof != null && prof.measureTiming
                ? prof.nowTicks()
                : 0;
            final dashed = ws._workPolyA..clear();
            _applyDash(finalLocalPoly, dash, frame, dashed, ws._cumLengths);
            if (fastlottieProfileEnabled &&
                prof != null &&
                prof.measureTiming) {
              final dt = prof.nowTicks() - tDash0;
              prof.geoDashTicks += dt;
              prof.geoPrepTicks += dt;
            }
            finalLocalPoly = dashed;
            if (finalLocalPoly.contourCount == 0) return;
          }
          if (candidate != null) {
            final tExpand =
                fastlottieProfileEnabled && prof != null && prof.measureTiming
                ? prof.nowTicks()
                : 0;
            outline = ws._expandOutline(
              candidate,
              style,
              finalLocalPoly,
              strokeWidth * 0.5,
            );
            if (fastlottieProfileEnabled &&
                prof != null &&
                prof.measureTiming) {
              final dt = prof.nowTicks() - tExpand;
              prof.geoStrokeTicks += dt;
              prof.geoPrepTicks += dt;
            }
          }
        }
        final color = _stylePremul(style, frame, a);
        final tStrokeFfi0 =
            fastlottieProfileEnabled && prof != null && prof.measureTiming
            ? prof.nowTicks()
            : 0;
        final okStroke = outline != null
            ? ws._tilePushPolyXform(
                outline,
                ma,
                mb,
                mc,
                md,
                mtx,
                mty,
                false,
                x0,
                y0,
                x1,
                y1,
                color,
              )
            : useTile
            ? ws._tilePushStroke(
                finalLocalPoly,
                strokeWidth * 0.5,
                style.cap,
                style.join,
                style.miter,
                localFlatness,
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
              )
            : ws._backend.strokeFillSolid(
                finalLocalPoly,
                strokeWidth * 0.5,
                style.cap,
                style.join,
                style.miter,
                localFlatness,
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
                dstOriginX,
                dstOriginY,
                dstStride,
                color,
                ws._strokePoly,
              );
        if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
          prof.ffiSolidTicks += prof.nowTicks() - tStrokeFfi0;
        }
        if (okStroke) {
          if (fastlottieProfileEnabled && prof != null) {
            if (prof.analyzeStructure) prof.pathSolidFused++;
            _recordStyleDrawn(
              prof,
              style,
              frame,
              a,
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
              x0,
              y0,
              x1,
              y1,
              isOpaqueSolid: (color >>> 24) == 255,
              solidColor: color,
              blendMode: 0,
              hasClipMask: false,
            );
          }
          return;
        }
        if (useTile) ws._flushTilesMidFrame();
      }
      final tPrep0 =
          fastlottieProfileEnabled && prof != null && prof.measureTiming
          ? prof.nowTicks()
          : 0;
      final prepared = _prepareStylePolygon(
        style,
        frame,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        ma,
        mb,
        mc,
        md,
        mtx,
        mty,
        ws,
      );
      if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
        prof.geoPrepTicks += prof.nowTicks() - tPrep0;
      }
      if (!prepared) {
        return;
      }
      final x0 = ws._clipX0, y0 = ws._clipY0, x1 = ws._clipX1, y1 = ws._clipY1;
      final useEvenOdd = !style.stroke && style.evenOdd;
      if (canTileGradient && useTile) {
        final grad = style.gradient!;
        final det = ma * md - mb * mc;
        if (det.abs() <= 1e-12) return;
        final invDet = 1.0 / det;
        final ia = md * invDet;
        final ib = -mb * invDet;
        final ic = -mc * invDet;
        final id = ma * invDet;
        final itx = (mc * mty - md * mtx) * invDet;
        final ity = (mb * mtx - ma * mty) * invDet;
        final tLut0 =
            fastlottieProfileEnabled && prof != null && prof.measureTiming
            ? prof.nowTicks()
            : 0;
        final lut = _evalGradientLut(grad, frame, ws);
        if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
          prof.gradLutTicks += prof.nowTicks() - tLut0;
        }
        final s = grad.start.at(frame);
        final e = grad.end.at(frame);
        final tGradTile0 =
            fastlottieProfileEnabled && prof != null && prof.measureTiming
            ? prof.nowTicks()
            : 0;
        final okGrad = ws._tilePushGradient(
          ws._workPolyB,
          useEvenOdd,
          x0,
          y0,
          x1,
          y1,
          lut,
          grad.stops.isStatic,
          a,
          grad.radial,
          ia,
          ib,
          ic,
          id,
          itx,
          ity,
          s[0],
          s[1],
          e[0],
          e[1],
        );
        if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
          prof.ffiSolidTicks += prof.nowTicks() - tGradTile0;
        }
        if (okGrad) {
          if (fastlottieProfileEnabled && prof != null) {
            if (prof.analyzeStructure) {
              if (grad.radial) {
                prof.pathGradRadial++;
              } else {
                prof.pathGradLinear++;
              }
            }
            _recordStyleDrawn(
              prof,
              style,
              frame,
              a,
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
              x0,
              y0,
              x1,
              y1,
              isOpaqueSolid: false,
              solidColor: 0,
              blendMode: 0,
              hasClipMask: false,
            );
          }
          return;
        }
        ws._flushTilesMidFrame();
      }
      if (canFuseSolid && useNative) {
        final color = _stylePremul(style, frame, a);
        final tSolidFfi0 =
            fastlottieProfileEnabled && prof != null && prof.measureTiming
            ? prof.nowTicks()
            : 0;
        final okSolid = useTile
            ? ws._tilePushPoly(ws._workPolyB, useEvenOdd, x0, y0, x1, y1, color)
            : ws._backend.rasterizeSolid(
                ws._workPolyB,
                useEvenOdd,
                captureAny ? ws._spans : null,
                x0,
                y0,
                x1,
                y1,
                dst,
                dstOriginX,
                dstOriginY,
                dstStride,
                color,
              );
        if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
          prof.ffiSolidTicks += prof.nowTicks() - tSolidFfi0;
        }
        if (okSolid) {
          if (fastlottieProfileEnabled && prof != null) {
            if (prof.analyzeStructure) prof.pathSolidFused++;
            _recordStyleDrawn(
              prof,
              style,
              frame,
              a,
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
              x0,
              y0,
              x1,
              y1,
              isOpaqueSolid: (color >>> 24) == 255,
              solidColor: color,
              blendMode: 0,
              hasClipMask: false,
            );
          }
          if (retainStyle && ws._spans.spanCount > 0) {
            ws._retain(
              style,
              ma,
              mb,
              mc,
              md,
              mtx,
              mty,
              clipX0,
              clipY0,
              clipX1,
              clipY1,
              ws._spans,
            );
          } else if (captureLoop && ws._spans.spanCount > 0) {
            ws._retainLoop(
              style,
              loopFrameKey,
              ma,
              mb,
              mc,
              md,
              mtx,
              mty,
              clipX0,
              clipY0,
              clipX1,
              clipY1,
              ws._spans,
            );
          }
          return;
        }
        if (useTile) ws._flushTilesMidFrame();
      } else if (canFuseSolid && !useNative && !captureAny) {
        final color = _stylePremul(style, frame, a);
        final tDartSolid0 =
            fastlottieProfileEnabled && prof != null && prof.measureTiming
            ? prof.nowTicks()
            : 0;
        final okDartSolid = ws._backend.rasterizeSolidDart(
          ws._workPolyB,
          useEvenOdd,
          x0,
          y0,
          x1,
          y1,
          dst.typedList,
          dstOriginX,
          dstOriginY,
          dstStride,
          color,
        );
        if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
          prof.dartSolidTicks += prof.nowTicks() - tDartSolid0;
        }
        if (okDartSolid) {
          if (fastlottieProfileEnabled && prof != null) {
            if (prof.analyzeStructure) prof.pathSolidFused++;
            _recordStyleDrawn(
              prof,
              style,
              frame,
              a,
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
              x0,
              y0,
              x1,
              y1,
              isOpaqueSolid: (color >>> 24) == 255,
              solidColor: color,
              blendMode: 0,
              hasClipMask: false,
            );
          }
          return;
        }
      }
      final tRaster0 =
          fastlottieProfileEnabled && prof != null && prof.measureTiming
          ? prof.nowTicks()
          : 0;
      ws._backend.rasterize(
        ws._workPolyB,
        useEvenOdd,
        ws._spans,
        x0,
        y0,
        x1,
        y1,
      );
      if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
        prof.rasterSpansTicks += prof.nowTicks() - tRaster0;
      }
      spans = ws._spans;
    }
    if (retainStyle && spans.spanCount > 0) {
      ws._retain(
        style,
        ma,
        mb,
        mc,
        md,
        mtx,
        mty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        spans,
      );
    } else if (captureLoop && spans.spanCount > 0) {
      ws._retainLoop(
        style,
        loopFrameKey,
        ma,
        mb,
        mc,
        md,
        mtx,
        mty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        spans,
      );
    }
  }
  if (clipMask != null) {
    final tInter0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    RleSpans.intersect(spans, clipMask, ws._intersectSpans);
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.rleIntersectTicks += prof.nowTicks() - tInter0;
    }
    spans = ws._intersectSpans;
  }
  if (spans.spanCount == 0) return;
  if (ws._tileActive && identical(dst, ws._tileDst)) {
    ws._flushTilesMidFrame();
  }

  // Rasterizing or allocating a gradient may grow the Wasm heap. Acquire a
  // fresh view only after that work and use it in allocation-free pixel loops.
  final nativeDst = useNative ? dst : null;
  final grad = style.gradient;
  if (grad == null) {
    final color = _stylePremul(style, frame, a);
    final tBlend0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    if (blendMode == 0) {
      SwarBlender.fillSolidSpans(
        dst.typedList,
        dstOriginX,
        dstOriginY,
        dstStride,
        spans,
        color,
        nativeDst,
      );
    } else {
      SwarBlender.blendSolidSpans(
        dst.typedList,
        dstOriginX,
        dstOriginY,
        dstStride,
        spans,
        color,
        blendMode,
        nativeDst,
      );
    }
    if (fastlottieProfileEnabled && prof != null) {
      if (prof.measureTiming) {
        prof.solidBlendTicks += prof.nowTicks() - tBlend0;
      }
      if (prof.analyzeStructure) prof.pathSolidSpans++;
      _recordStyleDrawn(
        prof,
        style,
        frame,
        a,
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
        spans.minX,
        spans.minY,
        spans.maxX,
        spans.maxY,
        isOpaqueSolid: blendMode == 0 && (color >>> 24) == 255,
        solidColor: color,
        blendMode: blendMode,
        hasClipMask: clipMask != null,
      );
    }
  } else {
    final det = ma * md - mb * mc;
    if (det.abs() <= 1e-12) return;
    final invDet = 1.0 / det;
    final ia = md * invDet;
    final ib = -mb * invDet;
    final ic = -mc * invDet;
    final id = ma * invDet;
    final itx = (mc * mty - md * mtx) * invDet;
    final ity = (mb * mtx - ma * mty) * invDet;
    final tLut0 = fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    final lut = _evalGradientLut(grad, frame, ws);
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.gradLutTicks += prof.nowTicks() - tLut0;
    }
    final s = grad.start.at(frame);
    final e = grad.end.at(frame);
    final tGrad0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    var isFocal = false;
    var handled = false;
    if (grad.hasFocalPoint) {
      final fx = e[0] - s[0], fy = e[1] - s[1];
      final focus = grad.focalOffset(frame, fx, fy);
      if (focus != null) {
        isFocal = true;
        final radius = math.max(.001, _hypot(fx, fy));
        if (blendMode == 0 &&
            nativeDst != null &&
            isNativeGradientSupported &&
            nativeFocalGradientSpans(
              nativeDst,
              dstOriginX,
              dstOriginY,
              dstStride,
              spans.buffer,
              spans.spanCount,
              lut,
              a,
              ia,
              ib,
              ic,
              id,
              itx,
              ity,
              s[0],
              s[1],
              radius,
              s[0] + focus.$1 * radius,
              s[1] + focus.$2 * radius,
            )) {
          handled = true;
        } else {
          fillFocalGradientSpans(
            dst.typedList,
            dstOriginX,
            dstOriginY,
            dstStride,
            spans,
            lut.typedList,
            a,
            blendMode,
            (ia, ib, ic, id, itx, ity),
            s[0],
            s[1],
            radius,
            focus,
          );
          handled = true;
        }
      }
    }
    if (!handled &&
        nativeDst != null &&
        isNativeGradientSupported &&
        nativeGradientSpans(
          nativeDst,
          dstOriginX,
          dstOriginY,
          dstStride,
          spans.buffer,
          spans.spanCount,
          lut,
          a,
          blendMode,
          grad.radial,
          ia,
          ib,
          ic,
          id,
          itx,
          ity,
          s[0],
          s[1],
          e[0],
          e[1],
        )) {
      handled = true;
    }
    if (!handled) {
      if (grad.radial) {
        SwarBlender.fillRadialGradientSpans(
          dst.typedList,
          dstOriginX,
          dstOriginY,
          dstStride,
          spans,
          lut.typedList,
          a,
          ia,
          ib,
          ic,
          id,
          itx,
          ity,
          s[0],
          s[1],
          e[0],
          e[1],
        );
      } else {
        SwarBlender.fillLinearGradientSpans(
          dst.typedList,
          dstOriginX,
          dstOriginY,
          dstStride,
          spans,
          lut.typedList,
          a,
          ia,
          ib,
          ic,
          id,
          itx,
          ity,
          s[0],
          s[1],
          e[0],
          e[1],
        );
      }
    }
    if (fastlottieProfileEnabled && prof != null) {
      if (prof.measureTiming) {
        prof.gradBlendTicks += prof.nowTicks() - tGrad0;
      }
      if (prof.analyzeStructure) {
        if (isFocal) {
          prof.pathGradFocal++;
        } else if (grad.radial) {
          prof.pathGradRadial++;
        } else {
          prof.pathGradLinear++;
        }
      }
      _recordStyleDrawn(
        prof,
        style,
        frame,
        a,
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
        spans.minX,
        spans.minY,
        spans.maxX,
        spans.maxY,
        isOpaqueSolid: false,
        solidColor: 0,
        blendMode: blendMode,
        hasClipMask: clipMask != null,
      );
    }
  }
}

// Evaluate boolean fills in device-space coverage, so this path can run on
// worker isolates. Coverage multiplication approximates subpixel intersections;
// strokes and trims still need contour geometry.
bool _hasBooleanPath(_PathSource source) => switch (source) {
  _MergePathSource s => s.hasBooleanPath,
  _Group s => s.hasBooleanPath,
  _Shape s => _hasBooleanPath(s.content),
  _ => false,
};

void _rasterBooleanSources(
  List<_PathSource> sources,
  int start,
  int end,
  double frame,
  double a,
  double b,
  double c,
  double d,
  double tx,
  double ty,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  bool evenOdd,
  RleSpans out,
  RasterWorkspace ws,
  int depth,
) {
  if (end - start == 1 && _hasBooleanPath(sources[start])) {
    _rasterBooleanSource(
      sources[start],
      frame,
      a,
      b,
      c,
      d,
      tx,
      ty,
      clipX0,
      clipY0,
      clipX1,
      clipY1,
      evenOdd,
      out,
      ws,
      depth,
    );
    return;
  }
  final poly = ws._workPolyB..clear();
  for (var i = start; i < end; i++) {
    final source = sources[i];
    if (!_hasBooleanPath(source)) {
      _appendSourceLocal(source, frame, a, b, c, d, tx, ty, 0.0625, poly, ws);
    }
  }
  if (poly.contourCount == 0) {
    out.clear();
  } else {
    ws._backend.rasterize(poly, evenOdd, out, clipX0, clipY0, clipX1, clipY1);
  }

  final base = depth * 2;
  RleSpans? operand, previous;
  for (var i = start; i < end; i++) {
    final source = sources[i];
    if (!_hasBooleanPath(source)) continue;
    if (out.spanCount == 0) {
      _rasterBooleanSource(
        source,
        frame,
        a,
        b,
        c,
        d,
        tx,
        ty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        evenOdd,
        out,
        ws,
        depth + 1,
      );
    } else {
      operand ??= ws._acquireBooleanSpans(base);
      _rasterBooleanSource(
        source,
        frame,
        a,
        b,
        c,
        d,
        tx,
        ty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        evenOdd,
        operand,
        ws,
        depth + 1,
      );
      previous ??= ws._acquireBooleanSpans(base + 1);
      previous.swap(out);
      RleSpans.combine(previous, operand, out, evenOdd ? 5 : 2);
    }
  }
}

void _rasterBooleanSource(
  _PathSource source,
  double frame,
  double a,
  double b,
  double c,
  double d,
  double tx,
  double ty,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  bool evenOdd,
  RleSpans out,
  RasterWorkspace ws,
  int depth,
) {
  switch (source) {
    case _Group group:
      var ga = a, gb = b, gc = c, gd = d, gtx = tx, gty = ty;
      if (!group.transform.isSpatialIdentity) {
        final m = ws._groupMatrix(depth);
        _composeAffine(group.transform, frame, a, b, c, d, tx, ty, m);
        ga = m[0];
        gb = m[1];
        gc = m[2];
        gd = m[3];
        gtx = m[4];
        gty = m[5];
      }
      if (group.sourceCount == 1) {
        _rasterBooleanSource(
          group.sourceAt(0),
          frame,
          ga,
          gb,
          gc,
          gd,
          gtx,
          gty,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
          evenOdd,
          out,
          ws,
          depth + 1,
        );
      } else {
        _rasterBooleanSources(
          group.sources,
          0,
          group.sourceCount,
          frame,
          ga,
          gb,
          gc,
          gd,
          gtx,
          gty,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
          evenOdd,
          out,
          ws,
          depth + 1,
        );
      }
    case _Shape shape:
      _rasterBooleanSource(
        shape.content,
        frame,
        a,
        b,
        c,
        d,
        tx,
        ty,
        clipX0,
        clipY0,
        clipX1,
        clipY1,
        evenOdd,
        out,
        ws,
        depth + 1,
      );
    case _MergePathSource merge:
      final sources = merge.sources;
      if (merge.mode == 1) {
        _rasterBooleanSources(
          sources,
          0,
          sources.length,
          frame,
          a,
          b,
          c,
          d,
          tx,
          ty,
          clipX0,
          clipY0,
          clipX1,
          clipY1,
          evenOdd,
          out,
          ws,
          depth + 1,
        );
        return;
      }
      if (sources.isEmpty) {
        out.clear();
        return;
      }
      void rasterOperand(_PathSource operandSrc, RleSpans target) {
        if (_hasBooleanPath(operandSrc)) {
          _rasterBooleanSource(
            operandSrc,
            frame,
            a,
            b,
            c,
            d,
            tx,
            ty,
            clipX0,
            clipY0,
            clipX1,
            clipY1,
            false,
            target,
            ws,
            depth + 1,
          );
        } else {
          final poly = ws._workPolyB..clear();
          _appendSourceLocal(
            operandSrc,
            frame,
            a,
            b,
            c,
            d,
            tx,
            ty,
            0.0625,
            poly,
            ws,
          );
          ws._backend.rasterize(
            poly,
            false,
            target,
            clipX0,
            clipY0,
            clipX1,
            clipY1,
          );
        }
      }
      rasterOperand(sources[0], out);
      if (sources.length == 1) {
        if (merge.mode == 3 || merge.mode == 4) out.clear();
        return;
      }
      // Fold left sequentially ((S0 op S1) op S2) with distinct ping-pong
      // buffers so RleSpans.combine never clears its own input.
      final base = depth * 2;
      final lhs = ws._acquireBooleanSpans(base);
      final rhs = ws._acquireBooleanSpans(base + 1);
      for (var i = 1; i < sources.length; i++) {
        if (out.spanCount == 0 && (merge.mode == 3 || merge.mode == 4)) {
          return;
        }
        rasterOperand(sources[i], rhs);
        lhs.swap(out);
        RleSpans.combine(lhs, rhs, out, merge.mode);
      }
    default:
      throw StateError('Expected a boolean path');
  }
}

// Geometry, stroke and trim produce coverage; paint/opacity are applied later.
bool _prepareStylePolygon(
  _Style style,
  double frame,
  int clipX0,
  int clipY0,
  int clipX1,
  int clipY1,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  RasterWorkspace ws,
) {
  double strokeWidth = 0;
  if (style.stroke) {
    strokeWidth = style.width.scalar(frame);
    if (strokeWidth <= 0) return false;
  }

  // Early bounding-box clip culling before Bézier flattening, dash, or stroke expansion.
  final localBounds = ws._bounds4;
  if (!style.writeDrawBounds(frame, localBounds, ws._tmpBounds4)) return false;
  final effClipX0 = _clampFloor(
    _transformedMinX4(localBounds, ma, mc, mtx),
    clipX0,
    clipX1,
    -2,
  );
  final effClipY0 = _clampFloor(
    _transformedMinY4(localBounds, mb, md, mty),
    clipY0,
    clipY1,
    -2,
  );
  final effClipX1 = _clampCeil(
    _transformedMaxX4(localBounds, ma, mc, mtx),
    clipX0,
    clipX1,
    2,
  );
  final effClipY1 = _clampCeil(
    _transformedMaxY4(localBounds, mb, md, mty),
    clipY0,
    clipY1,
    2,
  );
  if (effClipX0 >= effClipX1 || effClipY0 >= effClipY1) {
    if (fastlottieProfileEnabled) {
      final prof = ws.profiler;
      if (prof != null && prof.analyzeStructure) prof.stylesCulledBounds++;
    }
    return false;
  }

  final prof = fastlottieProfileEnabled ? ws.profiler : null;

  // Static leaves can be placed directly in device space, even when their
  // parent animates. Fill has no local-space dash or stroke expansion step.
  final leaf = style.staticFillLeaf;
  if (leaf != null) {
    final cached = ws._staticPolyline(leaf, frame);
    if (cached.contourCount == 0) return false;
    final tXform0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    (ws._workPolyB..clear()).appendTransformed(
      cached,
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
    );
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.geoXformCopyTicks += prof.nowTicks() - tXform0;
    }
    ws._clipX0 = effClipX0;
    ws._clipY0 = effClipY0;
    ws._clipX1 = effClipX1;
    ws._clipY1 = effClipY1;
    return true;
  }

  // Only plain animated Bézier fills qualify: stroke, dash, trim and boolean
  // sources require their existing local-space semantics. Transform control
  // points once, then subdivide directly into the device polygon.
  if (ws.fuseFillTransforms &&
      !style.stroke &&
      style.dash == null &&
      style.sourceCount == 1) {
    var source = style.sourceAt(0);
    while (source is _Shape) {
      source = source.content;
    }
    if (source is _BezierGeometry && !source.isPathStatic) {
      final device = ws._workPolyB..clear();
      final tFlat0 =
          fastlottieProfileEnabled && prof != null && prof.measureTiming
          ? prof.nowTicks()
          : 0;
      _flattenBezier(
        source,
        frame,
        0.0625,
        device,
        hasTransform: true,
        ma: ma,
        mb: mb,
        mc: mc,
        md: md,
        mtx: mtx,
        mty: mty,
      );
      if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
        prof.geoFlattenTicks += prof.nowTicks() - tFlat0;
      }
      if (fastlottieTelemetryEnabled) ws._backend.fusedFillDraws++;
      if (device.contourCount == 0) return false;
      ws._clipX0 = effClipX0;
      ws._clipY0 = effClipY0;
      ws._clipX1 = effClipX1;
      ws._clipY1 = effClipY1;
      return true;
    }
  }

  // Determine screen-aware curve flatness tolerance in local units.
  final scaleX = math.sqrt(ma * ma + mb * mb);
  final scaleY = math.sqrt(mc * mc + md * md);
  final maxScale = math.max(scaleX, scaleY);
  final localFlatness = _localFlatness(maxScale);
  final flatnessSq = localFlatness * localFlatness;

  // Build local polyline path (or transformed polyline path).
  final targetPoly = ws._polyPath..clear();
  final tFlat1 = fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  for (var i = style.sourceCount - 1; i >= 0; i--) {
    _appendSourceLocal(
      style.sourceAt(i),
      frame,
      1.0,
      0.0,
      0.0,
      1.0,
      0.0,
      0.0,
      flatnessSq,
      targetPoly,
      ws,
    );
  }
  if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
    prof.geoFlattenTicks += prof.nowTicks() - tFlat1;
  }
  if (targetPoly.contourCount == 0) return false;

  PolyPath finalLocalPoly = targetPoly;
  final dash = style.dash;
  if (dash != null) {
    final dashed = ws._workPolyA..clear();
    final tDash0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    _applyDash(targetPoly, dash, frame, dashed, ws._cumLengths);
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.geoDashTicks += prof.nowTicks() - tDash0;
    }
    finalLocalPoly = dashed;
    if (finalLocalPoly.contourCount == 0) return false;
  }

  if (style.stroke) {
    final expanded = ws._strokePoly..clear();
    final tStroke0 =
        fastlottieProfileEnabled && prof != null && prof.measureTiming
        ? prof.nowTicks()
        : 0;
    expandStroke(
      finalLocalPoly,
      strokeWidth * 0.5,
      style.cap,
      style.join,
      style.miter,
      localFlatness,
      expanded,
      ws._strokeScratch,
    );
    if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
      prof.geoStrokeTicks += prof.nowTicks() - tStroke0;
    }
    finalLocalPoly = expanded;
    if (finalLocalPoly.contourCount == 0) return false;
  }

  // Transform final local contour to device pixel coordinates and rasterize.
  final devicePoly = ws._workPolyB..clear();
  final tXform1 = fastlottieProfileEnabled && prof != null && prof.measureTiming
      ? prof.nowTicks()
      : 0;
  devicePoly.appendTransformed(finalLocalPoly, ma, mb, mc, md, mtx, mty);
  if (fastlottieProfileEnabled && prof != null && prof.measureTiming) {
    prof.geoXformCopyTicks += prof.nowTicks() - tXform1;
  }

  ws._clipX0 = effClipX0;
  ws._clipY0 = effClipY0;
  ws._clipX1 = effClipX1;
  ws._clipY1 = effClipY1;
  return true;
}

int _stylePremul(_Style style, double frame, int alpha) {
  final c = style.color.at(frame);
  return SwarBlender.premulBgra(
    alpha,
    _clampUnitByte(c[0]),
    _clampUnitByte(c[1]),
    _clampUnitByte(c[2]),
  );
}

NativePixelBuffer _evalGradientLut(
  _GradientSpec grad,
  double frame,
  RasterWorkspace ws,
) {
  // The LUT is sampled in normalized gradient space. Moving either endpoint
  // changes which index a pixel reads, not the contents of the table.
  if (grad.stops.isStatic) {
    final cached = ws._staticGradientLuts[grad];
    if (cached != null) return cached.value;
    if (ws._staticGradientLuts.length >= RasterWorkspace.maxStaticLuts) {
      if (ws._tileActive) ws._flushTilesMidFrame();
      ws._invalidateTileTemporal();
      final oldest = ws._staticGradientLuts.keys.first;
      ws._staticGradientLuts.remove(oldest)!.value.dispose();
    }
    final lut = NativePixelBuffer(1024);
    ws._staticGradientLuts[grad] = _SceneCacheEntry(ws._renderingScene!, lut);
    _fillGradientLutFromValues(grad, grad.stops.at(frame), lut.typedList);
    return lut;
  }
  final values = grad.stops.at(frame);
  final cachedDyn = ws._getDynamicGradientLut(grad.count, values);
  if (cachedDyn != null) return cachedDyn;
  final lut = ws._putDynamicGradientLut(grad.count, values);
  _fillGradientLutFromValues(grad, values, lut.typedList);
  return lut;
}

void _fillGradientLutFromValues(
  _GradientSpec grad,
  Float32List values,
  Uint32List lut,
) {
  final count = grad.count;
  final rgb = grad._rgb;
  final colorOffsets = grad._colorOffsets;
  for (var i = 0; i < count; i++) {
    final base = 4 * i;
    final outBase = 3 * i;
    rgb[outBase] = Track.linearToSrgb(values[base + 1]);
    rgb[outBase + 1] = Track.linearToSrgb(values[base + 2]);
    rgb[outBase + 2] = Track.linearToSrgb(values[base + 3]);
    final v = values[base];
    final clamped = v <= 0.0 ? 0.0 : (v >= 1.0 ? 1.0 : v);
    colorOffsets[i] = i > 0 && clamped < colorOffsets[i - 1]
        ? colorOffsets[i - 1]
        : clamped;
  }

  const inv1023 = 1.0 / 1023.0;
  final alphaCount = grad._alphaCount;

  if (alphaCount == 0) {
    // Fast path: opaque gradient (no alpha stops) — no premultiply or alpha search.
    var left = 0;
    var segPrev = -1;
    var segRight = -1;
    var pL = 0.0;
    var invSpan = 0.0;
    var r0 = 0.0, g0 = 0.0, b0 = 0.0;
    var dr = 0.0, dg = 0.0, db = 0.0;
    for (var k = 0; k < 1024; k++) {
      final p = k * inv1023;
      while (left < count - 1 && colorOffsets[left + 1] <= p) {
        left++;
      }
      final prev = left == 0 ? 0 : (p < colorOffsets[left] ? left - 1 : left);
      final right = prev + 1 < count ? prev + 1 : count - 1;
      if (prev != segPrev || right != segRight) {
        segPrev = prev;
        segRight = right;
        pL = colorOffsets[prev];
        final span = colorOffsets[right] - pL;
        invSpan = span <= 1e-12 ? 0.0 : 1.0 / span;
        final l3 = prev * 3;
        final r3 = right * 3;
        r0 = rgb[l3];
        g0 = rgb[l3 + 1];
        b0 = rgb[l3 + 2];
        dr = rgb[r3] - r0;
        dg = rgb[r3 + 1] - g0;
        db = rgb[r3 + 2] - b0;
      }
      final rawT = invSpan == 0.0 ? 0.0 : (p - pL) * invSpan;
      final t = rawT <= 0.0 ? 0.0 : (rawT >= 1.0 ? 1.0 : rawT);
      final rf = r0 + dr * t;
      final gf = g0 + dg * t;
      final bf = b0 + db * t;
      final ri = rf <= 0.0 ? 0 : (rf >= 1.0 ? 255 : (rf * 255.0 + 0.5).toInt());
      final gi = gf <= 0.0 ? 0 : (gf >= 1.0 ? 255 : (gf * 255.0 + 0.5).toInt());
      final bi = bf <= 0.0 ? 0 : (bf >= 1.0 ? 255 : (bf * 255.0 + 0.5).toInt());
      lut[k] = 0xFF000000 | (ri << 16) | (gi << 8) | bi;
    }
    return;
  }

  // General path with alpha stops: monotonic two-pointer cursor for alpha too.
  final alphaFirst = count * 4;
  final alphaEnd = values.length;
  var aIdx = alphaFirst + 2;
  var left = 0;
  var segPrev = -1;
  var segRight = -1;
  var pL = 0.0;
  var invSpan = 0.0;
  var r0 = 0.0, g0 = 0.0, b0 = 0.0;
  var dr = 0.0, dg = 0.0, db = 0.0;
  for (var k = 0; k < 1024; k++) {
    final p = k * inv1023;
    while (left < count - 1 && colorOffsets[left + 1] <= p) {
      left++;
    }
    final prev = left == 0 ? 0 : (p < colorOffsets[left] ? left - 1 : left);
    final right = prev + 1 < count ? prev + 1 : count - 1;
    if (prev != segPrev || right != segRight) {
      segPrev = prev;
      segRight = right;
      pL = colorOffsets[prev];
      final span = colorOffsets[right] - pL;
      invSpan = span <= 1e-12 ? 0.0 : 1.0 / span;
      final l3 = prev * 3;
      final r3 = right * 3;
      r0 = rgb[l3];
      g0 = rgb[l3 + 1];
      b0 = rgb[l3 + 2];
      dr = rgb[r3] - r0;
      dg = rgb[r3 + 1] - g0;
      db = rgb[r3 + 2] - b0;
    }
    final rawT = invSpan == 0.0 ? 0.0 : (p - pL) * invSpan;
    final t = rawT <= 0.0 ? 0.0 : (rawT >= 1.0 ? 1.0 : rawT);
    final rf = r0 + dr * t;
    final gf = g0 + dg * t;
    final bf = b0 + db * t;

    final double af;
    if (p <= values[alphaFirst]) {
      af = values[alphaFirst + 1];
    } else {
      while (aIdx < alphaEnd && values[aIdx] < p) {
        aIdx += 2;
      }
      if (aIdx >= alphaEnd) {
        af = values[alphaEnd - 1];
      } else {
        final aSpan = values[aIdx] - values[aIdx - 2];
        final at = aSpan == 0.0 ? 0.0 : (p - values[aIdx - 2]) / aSpan;
        af = values[aIdx - 1] + (values[aIdx + 1] - values[aIdx - 1]) * at;
      }
    }
    final ai = af <= 0.0 ? 0 : (af >= 1.0 ? 255 : (af * 255.0 + 0.5).toInt());
    final ri = rf <= 0.0 ? 0 : (rf >= 1.0 ? 255 : (rf * 255.0 + 0.5).toInt());
    final gi = gf <= 0.0 ? 0 : (gf >= 1.0 ? 255 : (gf * 255.0 + 0.5).toInt());
    final bi = bf <= 0.0 ? 0 : (bf >= 1.0 ? 255 : (bf * 255.0 + 0.5).toInt());
    lut[k] = SwarBlender.premulBgra(ai, ri, gi, bi);
  }
}

void _compositeScratchRegion(
  NativePixelBuffer dst,
  int dstOriginX,
  int dstOriginY,
  int dstStride,
  NativePixelBuffer src,
  int srcOriginX,
  int srcOriginY,
  int srcStride,
  int x0,
  int y0,
  int x1,
  int y1,
  RleSpans? clipMask,
  int blendMode,
) {
  final srcPx = src.typedList;
  final dstPx = dst.typedList;
  if (clipMask != null) {
    final sdata = clipMask.data;
    final count = clipMask.spanCount * 2;
    for (var k = 0; k < count; k += 2) {
      final w0 = sdata[k], w1 = sdata[k + 1];
      final y = w0 >>> 16;
      if (y < y0 || y >= y1) continue;
      final x = w0 & 0xFFFF;
      final len = w1 >>> 8;
      final sx0 = x < x0 ? x0 : x;
      final sx1 = (x + len) > x1 ? x1 : (x + len);
      if (sx0 >= sx1) continue;
      final cov = (w1 & 0xFF) + 1;
      final sRow = (y - srcOriginY) * srcStride - srcOriginX;
      final dRow = (y - dstOriginY) * dstStride - dstOriginX;
      for (var cx = sx0; cx < sx1; cx++) {
        final p = srcPx[sRow + cx];
        if (p == 0) continue;
        final scaled = cov == 256 ? p : SwarBlender.scalePremul(p, cov);
        if (scaled == 0) continue;
        final i = dRow + cx;
        dstPx[i] = blendMode == 0
            ? SwarBlender.blendSrcOver(scaled, dstPx[i])
            : SwarBlender.blendPixel(scaled, dstPx[i], blendMode);
      }
    }
    return;
  }
  SwarBlender.compositeBlended(
    dstPx,
    x0 - dstOriginX,
    y0 - dstOriginY,
    dstStride,
    srcPx,
    x0 - srcOriginX,
    y0 - srcOriginY,
    srcStride,
    x1 - x0,
    y1 - y0,
    blendMode,
  );
}
