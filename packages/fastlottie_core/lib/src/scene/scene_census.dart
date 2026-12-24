part of '../renderer/raster_core.dart';

/// Structural and traversal metrics for a compiled [RasterScene], used for
/// Phase 1 flat-scene optimization measurements.
final class SceneCensusReport {
  const SceneCensusReport({
    required this.totalLayers,
    required this.hiddenLayers,
    required this.nullLayers,
    required this.matteSourceLayers,
    required this.drawableLayers,
    required this.layersWithParent,
    required this.maxParentDepth,
    required this.hasSharedParents,
    required this.layersWithMasks,
    required this.layersWithMatte,
    required this.layersWithNonNormalBlend,
    required this.layersWithInnerShadow,
    required this.layersWithFillEffect,
    required this.precompLayers,
    required this.inlineablePrecomps,
    required this.totalGroups,
    required this.maxGroupDepth,
    required this.identityGroups,
    required this.staticNonIdentityGroups,
    required this.animatedGroups,
    required this.groupsWithOpacityOnly,
    required this.totalStyles,
    required this.solidFillStyles,
    required this.solidStrokeStyles,
    required this.gradientStyles,
    required this.dashedStyles,
    required this.booleanStyles,
    required this.staticStyles,
    required this.staticCoverageStyles,
    required this.staticChainStyles,
    required this.shapeWrapperHops,
    required this.staticRunTotalStyles,
    required this.maxStaticRun,
    required this.maxSolidBatchRun,
    required this.solidBatchStyleCount,
    required this.avgActiveDrawableLayers,
    required this.avgHiddenByTimeLayers,
    required this.uniqueTimeBoundaries,
    required this.avgCanvasSavesBefore,
    required this.avgCanvasSavesAfterFlat,
  });

  final int totalLayers;
  final int hiddenLayers;
  final int nullLayers;
  final int matteSourceLayers;
  final int drawableLayers;
  final int layersWithParent;
  final int maxParentDepth;
  final bool hasSharedParents;
  final int layersWithMasks;
  final int layersWithMatte;
  final int layersWithNonNormalBlend;
  final int layersWithInnerShadow;
  final int layersWithFillEffect;
  final int precompLayers;
  final int inlineablePrecomps;

  final int totalGroups;
  final int maxGroupDepth;
  final int identityGroups;
  final int staticNonIdentityGroups;
  final int animatedGroups;
  final int groupsWithOpacityOnly;

  final int totalStyles;
  final int solidFillStyles;
  final int solidStrokeStyles;
  final int gradientStyles;
  final int dashedStyles;
  final int booleanStyles;
  final int staticStyles;
  final int staticCoverageStyles;
  final int staticChainStyles;
  final int shapeWrapperHops;
  final int staticRunTotalStyles;
  final int maxStaticRun;
  final int maxSolidBatchRun;
  final int solidBatchStyleCount;

  final double avgActiveDrawableLayers;
  final double avgHiddenByTimeLayers;
  final int uniqueTimeBoundaries;
  final double avgCanvasSavesBefore;
  final double avgCanvasSavesAfterFlat;
}

SceneCensusReport debugCollectSceneCensus(
  RasterScene scene, {
  int sampleFrames = 16,
}) {
  final root = scene._compiler;
  var totalLayers = 0;
  var hiddenLayers = 0;
  var nullLayers = 0;
  var matteSourceLayers = 0;
  var drawableLayers = 0;
  var layersWithParent = 0;
  var maxParentDepth = 0;
  var hasSharedParents = root.hasSharedParents;
  var layersWithMasks = 0;
  var layersWithMatte = 0;
  var layersWithNonNormalBlend = 0;
  var layersWithInnerShadow = 0;
  var layersWithFillEffect = 0;
  var precompLayers = 0;
  var inlineablePrecomps = 0;

  var totalGroups = 0;
  var maxGroupDepth = 0;
  var identityGroups = 0;
  var staticNonIdentityGroups = 0;
  var animatedGroups = 0;
  var groupsWithOpacityOnly = 0;

  var totalStyles = 0;
  var solidFillStyles = 0;
  var solidStrokeStyles = 0;
  var gradientStyles = 0;
  var dashedStyles = 0;
  var booleanStyles = 0;
  var staticStyles = 0;
  var staticCoverageStyles = 0;
  var staticChainStyles = 0;
  var shapeWrapperHops = 0;

  // Painter's order stream metrics (root comp traversal).
  var curStaticRun = 0;
  var maxStaticRun = 0;
  var staticRunTotalStyles = 0;
  var curSolidBatchRun = 0;
  var maxSolidBatchRun = 0;
  var solidBatchStyleCount = 0;

  void flushStaticRun() {
    if (curStaticRun >= 2) {
      staticRunTotalStyles += curStaticRun;
    }
    if (curStaticRun > maxStaticRun) maxStaticRun = curStaticRun;
    curStaticRun = 0;
  }

  void flushSolidBatch() {
    if (curSolidBatchRun >= 2) {
      solidBatchStyleCount += curSolidBatchRun;
    }
    if (curSolidBatchRun > maxSolidBatchRun) {
      maxSolidBatchRun = curSolidBatchRun;
    }
    curSolidBatchRun = 0;
  }

  void walkGroup(
    _Group g,
    int depth,
    bool parentSpatialStatic,
    bool parentAllStatic,
    bool simpleLayerContext,
  ) {
    totalGroups++;
    if (depth > maxGroupDepth) maxGroupDepth = depth;
    final t = g.transform;
    if (t.isDrawIdentity) {
      identityGroups++;
    } else if (t.isStatic) {
      staticNonIdentityGroups++;
    } else {
      animatedGroups++;
    }
    if (t.isSpatialIdentity && !t.isFullyOpaque) {
      groupsWithOpacityOnly++;
    }
    final nextSpatialStatic = parentSpatialStatic && t.isSpatialStatic;
    final nextAllStatic = parentAllStatic && t.isStatic;

    for (var i = g.draws.length - 1; i >= 0; i--) {
      final d = g.draws[i];
      if (d is _Group) {
        walkGroup(
          d,
          depth + 1,
          nextSpatialStatic,
          nextAllStatic,
          simpleLayerContext,
        );
      } else if (d is _Style) {
        totalStyles++;
        if (d.gradient != null) {
          gradientStyles++;
        } else if (d.stroke) {
          solidStrokeStyles++;
        } else {
          solidFillStyles++;
        }
        if (d.dash != null) dashedStyles++;
        if (d.hasBooleanFill) booleanStyles++;
        if (d.isStatic) staticStyles++;
        if (d.hasStaticCoverage) staticCoverageStyles++;
        if (nextSpatialStatic) staticChainStyles++;

        for (final src in d.sources) {
          var s = src;
          while (s is _Shape) {
            shapeWrapperHops++;
            s = s.content;
          }
        }

        final isCompletelyStatic = nextAllStatic && d.isStatic;
        if (isCompletelyStatic) {
          curStaticRun++;
        } else {
          flushStaticRun();
        }

        final isSimpleSolid =
            simpleLayerContext && d.gradient == null && !d.hasBooleanFill;
        if (isSimpleSolid) {
          curSolidBatchRun++;
        } else {
          flushSolidBatch();
        }
      }
    }
  }

  void walkCompiler(
    _Compiler comp,
    bool parentSpatialStatic,
    bool parentAllStatic,
  ) {
    if (comp.hasSharedParents) hasSharedParents = true;
    for (var i = comp.layers.length - 1; i >= 0; i--) {
      final l = comp.layers[i];
      totalLayers++;
      if (l.hidden) {
        hiddenLayers++;
        continue;
      }
      if (l.parent != null) {
        layersWithParent++;
        var pd = 0;
        for (_Layer? p = l.parent; p != null; p = p.parent) {
          pd++;
        }
        if (pd > maxParentDepth) maxParentDepth = pd;
      }
      if (!l.hasContent) {
        nullLayers++;
        continue;
      }
      if (l.isMatteSource) {
        matteSourceLayers++;
        continue;
      }
      drawableLayers++;
      if (l.hasActiveMasks) layersWithMasks++;
      if (l.matte != null) layersWithMatte++;
      if (l.blendMode != 0) layersWithNonNormalBlend++;
      if (l.innerShadow != null) layersWithInnerShadow++;
      if (l.fillEffect != null) layersWithFillEffect++;

      final simpleLayer =
          !l.hasActiveMasks &&
          l.matte == null &&
          l.blendMode == 0 &&
          l.innerShadow == null &&
          l.fillEffect == null &&
          l.blurEffect == null &&
          l.dropShadow == null;
      if (!simpleLayer) {
        flushSolidBatch();
      }
      final layerSpatialStatic = parentSpatialStatic && l.hasStaticSpatialChain;
      final layerAllStatic =
          parentAllStatic &&
          l.isLayerPropsStatic &&
          l.matte == null &&
          l.ip <= comp.start &&
          l.op >= comp.end;
      if (!layerAllStatic) {
        flushStaticRun();
      }

      final g = l.group;
      if (g != null) {
        walkGroup(g, 1, layerSpatialStatic, layerAllStatic, simpleLayer);
      }
      final ch = l.child;
      if (ch != null) {
        precompLayers++;
        final canInline =
            simpleLayer &&
            l.timeRemap == null &&
            !ch.hasNonNormalBlend &&
            l.hasStaticSpatialChain;
        if (canInline) inlineablePrecomps++;
        walkCompiler(ch, layerSpatialStatic, layerAllStatic && ch.isStatic);
      }
    }
  }

  walkCompiler(root, true, true);
  flushStaticRun();
  flushSolidBatch();

  // Temporal visibility & VectorCanvas save/restore sampling across root frames.
  final boundaries = <double>{root.start, root.end};
  for (final l in root.layers) {
    if (l.hidden || l.isMatteSource || !l.hasContent) {
      continue;
    }
    if (l.ip > root.start && l.ip < root.end) boundaries.add(l.ip);
    if (l.op > root.start && l.op < root.end) boundaries.add(l.op);
  }

  final nSamples = root.end > root.start ? math.max(1, sampleFrames) : 1;
  var sumActive = 0;
  var sumHiddenByTime = 0;
  var sumSavesBefore = 0;
  var sumSavesAfterFlat = 0;

  int countGroupSavesBefore(_Group g, double frame, int alpha) {
    final a =
        (alpha * _clampOpacityPercent(g.transform.opacity.scalar(frame)) / 100)
            .round()
            .clamp(0, 255);
    if (a == 0) return 0;
    var saves = 0;
    if (!g.transform.isSpatialIdentity) {
      if (g.transform.isTranslationOnly) {
        g.transform._evalTranslation(frame);
        if (g.transform._dx != 0 || g.transform._dy != 0) saves++;
      } else {
        saves++;
      }
    }
    for (final d in g.draws) {
      if (d is _Group) saves += countGroupSavesBefore(d, frame, a);
    }
    return saves;
  }

  int countGroupSavesAfterFlat(_Group g, double frame, int alpha) {
    final a =
        (alpha * _clampOpacityPercent(g.transform.opacity.scalar(frame)) / 100)
            .round()
            .clamp(0, 255);
    if (a == 0) return 0;
    // With flat transform table, each non-identity animated group/style applies
    // its combined world transform once, or only saves if it actually draws
    // with a different transform than the previous style. Count distinct
    // non-static transforms as upper bound.
    var saves = 0;
    if (!g.transform.isSpatialStatic) saves++;
    for (final d in g.draws) {
      if (d is _Group) saves += countGroupSavesAfterFlat(d, frame, a);
    }
    return saves;
  }

  for (var s = 0; s < nSamples; s++) {
    final f = nSamples == 1
        ? root.start
        : root.start + (root.end - root.start) * (s / nSamples);
    for (final l in root.layers) {
      if (l.hidden || l.isMatteSource || !l.hasContent) {
        continue;
      }
      if (f < l.ip || f >= l.op) {
        sumHiddenByTime++;
        continue;
      }
      final a = l.effectiveAlpha(f, 255);
      if (a == 0) continue;
      sumActive++;
      if (l.hasAnySpatialTransform || l.hasActiveMasks || l.blendMode != 0) {
        sumSavesBefore++;
      }
      if (!l.hasStaticSpatialChain || l.hasActiveMasks || l.blendMode != 0) {
        sumSavesAfterFlat++;
      }
      if (l.group != null) {
        sumSavesBefore += countGroupSavesBefore(l.group!, f, a);
        sumSavesAfterFlat += countGroupSavesAfterFlat(l.group!, f, a);
      }
    }
  }

  return SceneCensusReport(
    totalLayers: totalLayers,
    hiddenLayers: hiddenLayers,
    nullLayers: nullLayers,
    matteSourceLayers: matteSourceLayers,
    drawableLayers: drawableLayers,
    layersWithParent: layersWithParent,
    maxParentDepth: maxParentDepth,
    hasSharedParents: hasSharedParents,
    layersWithMasks: layersWithMasks,
    layersWithMatte: layersWithMatte,
    layersWithNonNormalBlend: layersWithNonNormalBlend,
    layersWithInnerShadow: layersWithInnerShadow,
    layersWithFillEffect: layersWithFillEffect,
    precompLayers: precompLayers,
    inlineablePrecomps: inlineablePrecomps,
    totalGroups: totalGroups,
    maxGroupDepth: maxGroupDepth,
    identityGroups: identityGroups,
    staticNonIdentityGroups: staticNonIdentityGroups,
    animatedGroups: animatedGroups,
    groupsWithOpacityOnly: groupsWithOpacityOnly,
    totalStyles: totalStyles,
    solidFillStyles: solidFillStyles,
    solidStrokeStyles: solidStrokeStyles,
    gradientStyles: gradientStyles,
    dashedStyles: dashedStyles,
    booleanStyles: booleanStyles,
    staticStyles: staticStyles,
    staticCoverageStyles: staticCoverageStyles,
    staticChainStyles: staticChainStyles,
    shapeWrapperHops: shapeWrapperHops,
    staticRunTotalStyles: staticRunTotalStyles,
    maxStaticRun: maxStaticRun,
    maxSolidBatchRun: maxSolidBatchRun,
    solidBatchStyleCount: solidBatchStyleCount,
    avgActiveDrawableLayers: sumActive / nSamples,
    avgHiddenByTimeLayers: sumHiddenByTime / nSamples,
    uniqueTimeBoundaries: boundaries.length,
    avgCanvasSavesBefore: sumSavesBefore / nSamples,
    avgCanvasSavesAfterFlat: sumSavesAfterFlat / nSamples,
  );
}

/// Dry-run of the current recursive software scene walk (visibility, parent
/// transform chains, group recursion, opacity, style bounds culling) WITHOUT
/// Bézier flattening or scanline rasterization. Returns a checksum to prevent
/// dead-code elimination.
double debugWalkSceneTreeOnly(
  RasterScene scene,
  double frame,
  int pixelWidth,
  int pixelHeight,
  RasterWorkspace ws,
) {
  final comp = scene._compiler;
  final sx = pixelWidth / comp.width;
  final sy = pixelHeight / comp.height;
  final tmp4 = Float64List(4);
  var acc = 0.0;

  void walkGroup(
    _Group group,
    double f,
    int alpha,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int depth,
  ) {
    final t = group.transform;
    final nextAlpha = t.isFullyOpaque
        ? alpha
        : (alpha * _clampOpacityPercent(t.opacity.scalar(f)) / 100)
              .round()
              .clamp(0, 255);
    if (nextAlpha == 0) return;
    var ga = ma, gb = mb, gc = mc, gd = md, gtx = mtx, gty = mty;
    if (!t.isSpatialIdentity) {
      final m = ws._stackMatrix(depth);
      _composeAffine(t, f, ma, mb, mc, md, mtx, mty, m);
      ga = m[0];
      gb = m[1];
      gc = m[2];
      gd = m[3];
      gtx = m[4];
      gty = m[5];
    }
    final draws = group.softwareDraws;
    for (var i = draws.length - 1; i >= 0; i--) {
      final d = draws[i];
      if (d is _Group) {
        walkGroup(d, f, nextAlpha, ga, gb, gc, gd, gtx, gty, depth + 1);
      } else if (d is _Style) {
        final sAlpha =
            (nextAlpha * _clampOpacityPercent(d.opacity.scalar(f)) / 100)
                .round()
                .clamp(0, 255);
        if (sAlpha == 0) continue;
        if (!d.writeDrawBounds(f, ws._bounds4, tmp4)) continue;
        final minX = _transformedMinX4(ws._bounds4, ga, gc, gtx);
        final minY = _transformedMinY4(ws._bounds4, gb, gd, gty);
        final maxX = _transformedMaxX4(ws._bounds4, ga, gc, gtx);
        final maxY = _transformedMaxY4(ws._bounds4, gb, gd, gty);
        if (maxX < 0 || maxY < 0 || minX >= pixelWidth || minY >= pixelHeight) {
          continue;
        }
        acc += minX + minY + sAlpha;
      }
    }
  }

  void walkCompiler(
    _Compiler c,
    double f,
    int alpha,
    double ma,
    double mb,
    double mc,
    double md,
    double mtx,
    double mty,
    int depth,
  ) {
    final layers = c.layers;
    final prevMats = ws._activeParentMats;
    ws._activeParentMats = c.hasSharedParents
        ? ws._pushMatSlab(layers.length)
        : null;
    try {
      for (var i = layers.length - 1; i >= 0; i--) {
        final layer = layers[i];
        if (layer.isMatteSource || !layer.visible(f)) continue;
        final layerAlpha = layer.layerAlpha(f, alpha);
        if (layerAlpha == 0) continue;

        var ca = ma, cb = mb, cc = mc, cd = md, ctx = mtx, cty = mty;
        if (layer.hasAnySpatialTransform) {
          final parent = layer.parent;
          final m = ws._stackMatrix(depth);
          if (parent == null) {
            _composeAffine(layer.transform, f, ca, cb, cc, cd, ctx, cty, m);
          } else {
            _composeLayerChain(layer, f, ca, cb, cc, cd, ctx, cty, ws, m);
          }
          ca = m[0];
          cb = m[1];
          cc = m[2];
          cd = m[3];
          ctx = m[4];
          cty = m[5];
        }
        final g = layer.group;
        if (g != null) {
          walkGroup(g, f, layerAlpha, ca, cb, cc, cd, ctx, cty, depth + 1);
        }
        final ch = layer.child;
        if (ch != null) {
          walkCompiler(
            ch,
            layer.childFrame(f),
            layerAlpha,
            ca,
            cb,
            cc,
            cd,
            ctx,
            cty,
            depth + 1,
          );
        }
      }
    } finally {
      if (c.hasSharedParents) ws._popMatSlab();
      ws._activeParentMats = prevMats;
    }
  }

  walkCompiler(comp, frame, 255, sx, 0, 0, sy, 0, 0, 0);
  return acc;
}

/// Dry-run of the new flat scene walk (visibility, topo-sorted transform slab,
/// style bounds culling) WITHOUT Bézier flattening or scanline rasterization.
double debugWalkFlatSceneOnly(
  RasterScene scene,
  double frame,
  int pixelWidth,
  int pixelHeight,
  RasterWorkspace ws,
) {
  final comp = scene._compiler;
  final sx = pixelWidth / comp.width;
  final sy = pixelHeight / comp.height;
  final flat = comp.flatScene;
  final nOps = flat.opCount;
  if (nOps == 0) return 0.0;

  final hasTransforms = flat.transformCount > 0;
  final flatSlab = hasTransforms ? ws._pushMatSlab(flat.transformCount) : null;
  final args = flat.args;
  final layerIp = flat.layerIp;
  final layerOp = flat.layerOp;
  final layerOpacityTracks = flat.layerOpacityTracks;
  final groupOpacityTracks = flat.groupOpacityTracks;
  final precompMeta = flat.precompMeta;
  final precompOpacityTracks = flat.precompOpacityTracks;
  final styles = flat.styles;
  final alphaStack = ws._alphaStack;
  final pcFrameStack = ws._precompFrameStack;
  final pcAlphaStack = ws._precompAlphaStack;
  final bounds4 = ws._bounds4;
  final tmp4 = ws._tmpBounds4;

  var acc = 0.0;

  void runRange(int pcStart, int pcEnd) {
    var curFrame = frame;
    var compAlpha = 255;
    var curAlpha = 255;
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
            final sa = args[aBase + 2];
            curAlpha = sa == 255
                ? compAlpha
                : (compAlpha * sa / 255).toInt().clamp(0, 255);
          }
          if (curAlpha == 0) {
            pc = args[aBase + 1];
            continue;
          }
          pc++;

        case _opGroupOpacity:
          final depth = args[aBase + 2];
          alphaStack[depth] = curAlpha;
          final pct = _clampOpacityPercent(
            groupOpacityTracks[args[aBase]].scalar(curFrame),
          );
          curAlpha = (curAlpha * pct / 100).round().clamp(0, 255);
          if (curAlpha == 0) {
            curAlpha = alphaStack[depth];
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
            final style = styles[args[aBase]];
            final sAlpha =
                (drawAlpha *
                        _clampOpacityPercent(style.opacity.scalar(curFrame)) /
                        100)
                    .round()
                    .clamp(0, 255);
            if (sAlpha != 0 && style.writeDrawBounds(curFrame, bounds4, tmp4)) {
              final xfIdx = args[aBase + 1];
              final double sa, sb, sc, sd, stx, sty;
              if (xfIdx < 0) {
                sa = sx;
                sb = 0.0;
                sc = 0.0;
                sd = sy;
                stx = 0.0;
                sty = 0.0;
              } else {
                final base = flat._ensureWorldMatrix(
                  xfIdx,
                  frame,
                  sx,
                  0.0,
                  0.0,
                  sy,
                  0.0,
                  0.0,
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
              final minX = _transformedMinX4(bounds4, sa, sc, stx);
              final minY = _transformedMinY4(bounds4, sb, sd, sty);
              final maxX = _transformedMaxX4(bounds4, sa, sc, stx);
              final maxY = _transformedMaxY4(bounds4, sb, sd, sty);
              if (maxX >= 0 &&
                  maxY >= 0 &&
                  minX < pixelWidth &&
                  minY < pixelHeight) {
                acc += minX + minY + sAlpha;
              }
            }
          }
          pc++;

        case _opPushPrecomp:
          final metaIdx = args[aBase];
          final mBase = metaIdx * _precompMetaStride;
          if (curFrame < precompMeta[mBase] ||
              curFrame >= precompMeta[mBase + 1]) {
            pc = args[aBase + 1];
            continue;
          }
          final packed = header >>> 3;
          final hasDyn = (packed & 1) != 0;
          final pDepth = (packed >>> 1) & 0x7F;
          final staticAlpha = packed >>> 8;
          final nextAlpha = hasDyn
              ? (compAlpha *
                        _clampOpacityPercent(
                          precompOpacityTracks[metaIdx]!.scalar(curFrame),
                        ) /
                        100)
                    .toInt()
                    .clamp(0, 255)
              : (staticAlpha == 255
                    ? compAlpha
                    : (compAlpha * staticAlpha / 255).toInt().clamp(0, 255));
          if (nextAlpha == 0) {
            pc = args[aBase + 1];
            continue;
          }
          pcFrameStack[pDepth] = curFrame;
          pcAlphaStack[pDepth] = compAlpha;
          curFrame =
              (curFrame - precompMeta[mBase + 2]) * precompMeta[mBase + 3];
          compAlpha = nextAlpha;
          curAlpha = nextAlpha;
          pc++;

        case _opPopPrecomp:
          final pDepth = args[aBase];
          curFrame = pcFrameStack[pDepth];
          compAlpha = pcAlphaStack[pDepth];
          curAlpha = compAlpha;
          pc++;

        case _opLayerComplex:
          final layer = flat.complexLayers[args[aBase]];
          if (layer.visible(curFrame)) {
            final la = layer.layerAlpha(curFrame, compAlpha);
            if (la != 0) {
              acc += la;
              final ch = layer.child;
              if (ch != null) {
                acc += _walkFlatSubcomp(
                  ch,
                  layer.childFrame(curFrame),
                  pixelWidth,
                  pixelHeight,
                  sx,
                  sy,
                  ws,
                );
              }
            }
          }
          pc++;

        default:
          pc++;
      }
    }
  }

  try {
    if (flat.hasIntervalIndex) {
      final k = flat.findInterval(frame);
      if (k >= 0) {
        final rStart = flat.intervalRangeOffset[k];
        final rEnd = flat.intervalRangeOffset[k + 1];
        final ranges = flat.activeRanges;
        for (var r = rStart; r < rEnd; r += 2) {
          runRange(ranges[r], ranges[r + 1]);
        }
        return acc;
      }
    }
    runRange(0, nOps);
  } finally {
    if (hasTransforms) ws._popMatSlab();
  }
  return acc;
}

double _walkFlatSubcomp(
  _Compiler comp,
  double frame,
  int pixelWidth,
  int pixelHeight,
  double sx,
  double sy,
  RasterWorkspace ws,
) {
  final flat = comp.flatScene;
  final nOps = flat.opCount;
  if (nOps == 0) return 0.0;
  final hasTransforms = flat.transformCount > 0;
  final flatSlab = hasTransforms ? ws._pushMatSlab(flat.transformCount) : null;
  final args = flat.args;
  final layerIp = flat.layerIp;
  final layerOp = flat.layerOp;
  final styles = flat.styles;
  final bounds4 = ws._bounds4;
  final tmp4 = ws._tmpBounds4;
  var curAlpha = 255;
  var acc = 0.0;
  var pc = 0;
  try {
    while (pc < nOps) {
      final aBase = pc * 4;
      final header = args[aBase + 3];
      switch (header & 7) {
        case _opLayerSimple:
          final metaIdx = args[aBase];
          if (frame < layerIp[metaIdx] || frame >= layerOp[metaIdx]) {
            pc = args[aBase + 1];
            continue;
          }
          curAlpha = args[aBase + 2];
          if (curAlpha == 0) {
            pc = args[aBase + 1];
            continue;
          }
          pc++;
        case _opDrawStyle:
          final style = styles[args[aBase]];
          if (style.writeDrawBounds(frame, bounds4, tmp4)) {
            final xfIdx = args[aBase + 1];
            if (xfIdx >= 0) {
              final base = flat._ensureWorldMatrix(
                xfIdx,
                frame,
                sx,
                0.0,
                0.0,
                sy,
                0.0,
                0.0,
                flatSlab!,
              );
              acc += flatSlab.mats[base + 4] + bounds4[0];
            } else {
              acc += bounds4[0];
            }
          }
          pc++;
        case _opLayerComplex:
          final layer = flat.complexLayers[args[aBase]];
          if (layer.visible(frame)) {
            final ch = layer.child;
            if (ch != null) {
              acc += _walkFlatSubcomp(
                ch,
                layer.childFrame(frame),
                pixelWidth,
                pixelHeight,
                sx,
                sy,
                ws,
              );
            }
          }
          pc++;
        default:
          pc++;
      }
    }
  } finally {
    if (hasTransforms) ws._popMatSlab();
  }
  return acc;
}

/// Reference legacy recursive tree renderer (pre-PR1) for exact pixel-by-pixel
/// differential parity verification against the new `_FlatScene` renderer.
void debugRenderSceneSoftwareLegacyTree(
  RasterScene scene,
  double frame,
  NativePixelBuffer outBgra8888,
  int pixelWidth,
  int pixelHeight,
  RasterWorkspace ws,
) {
  // This reference path overwrites the target outside the flat renderer.
  ws._invalidateTileTemporal();
  final comp = scene._compiler;
  final total = pixelWidth * pixelHeight;
  if (ws.preferNative) {
    simdClearPixels(outBgra8888, total);
  } else {
    SwarBlender.clearPixels(outBgra8888.typedList, total);
  }
  if (pixelWidth <= 0 ||
      pixelHeight <= 0 ||
      comp.width <= 0 ||
      comp.height <= 0) {
    return;
  }
  final sx = pixelWidth / comp.width;
  final sy = pixelHeight / comp.height;
  final previousScene = ws._renderingScene;
  ws._renderingScene = comp;
  final prevMats = ws._activeParentMats;
  final useParentCache = comp.hasSharedParents;
  if (useParentCache) {
    ws._activeParentMats = ws._pushMatSlab(comp.layers.length);
  } else {
    ws._activeParentMats = null;
  }
  try {
    final layers = comp.layers;
    final nativeDst = ws.preferNative ? outBgra8888 : null;
    for (var i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      if (layer.isMatteSource || !layer.visible(frame)) continue;
      _renderComplexLayerInto(
        layer,
        frame,
        255,
        outBgra8888,
        nativeDst,
        0,
        0,
        pixelWidth,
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
    }
  } finally {
    if (useParentCache) ws._popMatSlab();
    ws._activeParentMats = prevMats;
    ws._renderingScene = previousScene;
    if (previousScene == null) {
      ws._drainRetiredCoverageSpans();
    }
  }
}

/// Reference legacy recursive VectorCanvas renderer (pre-PR1) for A/B comparison
/// against `_FlatScene.drawCanvas` on real Flutter `ui.VectorCanvas` / Impeller.
void debugDrawSceneCanvasLegacyTree(
  RasterScene scene,
  Object canvasObj,
  double frame, [
  int alpha = 255,
]) {
  final comp = scene._compiler;
  final canvas = canvasObj as VectorCanvas;
  if (comp.hasNonNormalBlend) {
    canvas.saveLayer(
      comp.boundsRect,
      alpha == 255
          ? _Compiler._matteIsolationPaint
          : (VectorPaint()..color = Color32.fromARGB(alpha, 0, 0, 0)),
    );
    canvas.clipRect(comp.boundsRect);
    alpha = 255;
  } else {
    canvas.save();
    canvas.clipRect(comp.boundsRect);
  }
  final layers = comp.layers;
  for (var i = layers.length - 1; i >= 0; i--) {
    final layer = layers[i];
    if (layer.isMatteSource || !layer.visible(frame)) continue;
    comp._drawComplexLayerCanvas(layer, canvas, frame, alpha);
  }
  canvas.restore();
}
