part of '../renderer/raster_core.dart';

// Flat transform node flags.
const int _xfStatic = 1;
const int _xfStaticChain = 2;
const int _xfTransOnly = 4;
const int _xfShift = 3;

// Flat draw command opcodes.
const int _opLayerSimple = 0;
const int _opGroupOpacity = 1;
const int _opGroupOpacityPop = 2;
const int _opDrawStyle = 3;
const int _opLayerComplex = 4;
const int _opPushPrecomp = 5;
const int _opPopPrecomp = 6;
const int _opDrawImage = 7;

// _opLayerSimple arg3 flags.
const int _layerFlagDynamicOpacity = 1;

// _opDrawStyle arg3 flags.
const int _styleFlagStableTransform = 1;

// Stride for precompMeta Float64List: [ip, op, offset, invStretch, clipW, clipH]
const int _precompMetaStride = 6;

// Maximum nested precomp inlining depth.
const int _maxInlinePrecompDepth = 16;

/// Compiled flat representation of a [_Compiler] scene graph.
///
/// Built lazily (or during warm fork) from the compiled AST without mutating
/// the AST or affecting `contentKey`. Eliminates recursive `_Group` traversal,
/// skips permanently non-drawable layers (`hidden`, `null`, `isMatteSource`),
/// folds static transforms & opacities across `Layer -> Group -> SubGroup`,
/// inlines eligible axis-aligned precompositions, indexes timeline visibility
/// intervals for large staggered scenes, and evaluates parented transforms
/// topologically into a flat slab.
final class _FlatScene {
  _FlatScene({
    required this.transformCount,
    required this.parentIdx,
    required this.xfInfo,
    required this.bakedLocal,
    required this.xfTransforms,
    required this.frameMaps,
    required this.opCount,
    required this.args,
    required this.layerIp,
    required this.layerOp,
    required this.layerOpacityTracks,
    required this.groupOpacityTracks,
    required this.precompMeta,
    required this.precompOpacityTracks,
    required this.styles,
    required this.images,
    required this.complexLayers,
    required this.complexOwners,
    required this.complexParentXf,
    required this.hasComplexLayers,
    required this.intervalTimes,
    required this.intervalRangeOffset,
    required this.activeRanges,
  });

  // --- Topo-sorted Transform Table (parentIdx[i] < i, -1 = root) ---
  final int transformCount;
  final Int32List parentIdx;
  // Low three bits are flags. Static nodes carry an offset into bakedLocal,
  // animated nodes carry their frame map index (zero for the root frame).
  final Uint32List xfInfo;
  final Float64List bakedLocal; // 6 doubles per static transform
  final List<_Transform?> xfTransforms; // null when _xfStatic
  final Float64List frameMaps; // stride 2: [invStretch, bias] (index 0 = 1, 0)

  // --- Flat Draw Command Stream (painter's order: back-to-front) ---
  final int opCount;
  // Four contiguous words per command. The last word contains the
  // three-bit opcode and its unsigned flags (or precomp depth/opacity).
  final Int32List args;

  // --- Simple Layer Metadata (SoA) ---
  final Float64List layerIp;
  final Float64List layerOp;
  final List<Track?> layerOpacityTracks;

  // --- Dynamic Group Opacity Tracks ---
  final List<Track> groupOpacityTracks;

  // --- Inlined Precomp Metadata ---
  final Float64List precompMeta; // stride 6: [ip, op, offset, invStretch, w, h]
  final List<Track?> precompOpacityTracks;

  // --- Referenced Leaf Styles, Images & Complex Layers ---
  final List<_Style> styles;
  final List<LottieImageAsset> images;
  final List<_Layer> complexLayers;
  final List<_Compiler> complexOwners;
  final Int32List complexParentXf;
  final bool hasComplexLayers;

  // --- Optional Timeline Visibility Interval Index (empty if disabled) ---
  final Float64List intervalTimes; // K + 1 sorted boundaries
  final Int32List
  intervalRangeOffset; // K + 1 offsets into activeRanges (in pairs * 2)
  final Int32List activeRanges; // pairs of [pcStart, pcEnd]
  int _intervalCursor = 0;

  bool get hasIntervalIndex => intervalTimes.length >= 3;

  /// Returns interval index `k` such that `intervalTimes[k] <= frame < intervalTimes[k+1]`,
  /// or `-1` if `frame` is outside `[intervalTimes.first, intervalTimes.last)`.
  int findInterval(double frame) {
    final times = intervalTimes;
    final lastIdx = times.length - 1;
    if (frame < times[0] || frame >= times[lastIdx]) return -1;
    final c = _intervalCursor;
    if (c < lastIdx && frame >= times[c] && frame < times[c + 1]) {
      return c;
    }
    if (c + 1 < lastIdx && frame >= times[c + 1] && frame < times[c + 2]) {
      return _intervalCursor = c + 1;
    }
    var lo = 0;
    var hi = lastIdx - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >>> 1;
      if (frame < times[mid]) {
        hi = mid - 1;
      } else if (frame >= times[mid + 1]) {
        lo = mid + 1;
      } else {
        return _intervalCursor = mid;
      }
    }
    return -1;
  }

  // --- Lazy Tier C (VectorCanvas) per-scene scratch state ---
  static final VectorPaint _flatImagePaint = VectorPaint()
    ..filterQuality = FilterQuality2D.medium;
  Float64List? _canvasWorldMats;
  Int32List? _canvasStamp;
  int _canvasGen = 0;
  Uint8List? _canvasAlphaStack;
  Float64List? _canvasPrecompFrameStack;
  Int32List? _canvasPrecompAlphaStack;

  static _FlatScene compile(_Compiler rootComp) {
    final initLayers = rootComp.layers.length;
    var parentIdxBuf = Int32List(math.max(8, initLayers));
    var xfInfoBuf = Uint32List(math.max(8, initLayers));
    var xfCount = 0;
    var bakedLocalList = Float64List(0);
    var bakedLength = 0;
    final xfTransformsList = <_Transform?>[];
    // frameMaps[0] = (1.0, 0.0) for root composition frame.
    var frameMapsBuf = Float64List(2)
      ..[0] = 1.0
      ..[1] = 0.0;
    var frameMapsLen = 2;

    int addFrameMap(double invStretch, double bias) {
      if ((invStretch - 1.0).abs() < 1e-12 && bias.abs() < 1e-12) return 0;
      final idx = frameMapsLen >>> 1;
      if (idx >= 65535) return -1;
      if (frameMapsLen + 2 > frameMapsBuf.length) {
        frameMapsBuf = Float64List(frameMapsBuf.length * 2)
          ..setRange(0, frameMapsLen, frameMapsBuf);
      }
      frameMapsBuf[frameMapsLen++] = invStretch;
      frameMapsBuf[frameMapsLen++] = bias;
      return idx;
    }

    int allocTransform(int parent, int info, _Transform? transform) {
      final idx = xfCount++;
      if (idx == parentIdxBuf.length) {
        final next = idx * 2;
        parentIdxBuf = Int32List(next)..setRange(0, idx, parentIdxBuf);
        xfInfoBuf = Uint32List(next)..setRange(0, idx, xfInfoBuf);
      }
      parentIdxBuf[idx] = parent;
      xfInfoBuf[idx] = info;
      xfTransformsList.add(transform);
      return idx;
    }

    int addStaticBaked(
      int parent,
      bool staticChain,
      double a,
      double b,
      double c,
      double d,
      double tx,
      double ty,
    ) {
      final isIdent =
          (a - 1.0).abs() < 1e-12 &&
          b.abs() < 1e-12 &&
          c.abs() < 1e-12 &&
          (d - 1.0).abs() < 1e-12 &&
          tx.abs() < 1e-12 &&
          ty.abs() < 1e-12;
      if (isIdent) return parent;
      final isTransOnly =
          (a - 1.0).abs() < 1e-12 &&
          b.abs() < 1e-12 &&
          c.abs() < 1e-12 &&
          (d - 1.0).abs() < 1e-12;
      var f = _xfStatic;
      if (staticChain) f |= _xfStaticChain;
      if (isTransOnly) f |= _xfTransOnly;
      final offset = bakedLength;
      bakedLength += 6;
      if (bakedLength > bakedLocalList.length) {
        bakedLocalList = Float64List(math.max(48, offset * 2))
          ..setRange(0, offset, bakedLocalList);
      }
      bakedLocalList[offset] = a;
      bakedLocalList[offset + 1] = b;
      bakedLocalList[offset + 2] = c;
      bakedLocalList[offset + 3] = d;
      bakedLocalList[offset + 4] = tx;
      bakedLocalList[offset + 5] = ty;
      return allocTransform(parent, (offset << _xfShift) | f, null);
    }

    int addDynamicTransform(int parent, _Transform t, int frameMapIdx) =>
        allocTransform(parent, frameMapIdx << _xfShift, t);

    final tmp6 = Float64List(6);
    void evalStaticLocal(_Transform t, Float64List out) {
      _composeAffine(t, 0.0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0, out);
    }

    var opCount = 0;
    var argsList = Int32List(0);
    var layerIpBuf = Float64List(initLayers);
    var layerOpBuf = Float64List(initLayers);
    var layerMetaCount = 0;
    final layerOpacityTracksList = <Track?>[];
    final groupOpacityTracksList = <Track>[];
    var precompMetaBuf = Float64List(0);
    var precompMetaLen = 0;
    final precompOpacityTracksList = <Track?>[];
    final stylesList = <_Style>[];
    final imagesList = <LottieImageAsset>[];
    final complexLayersList = <_Layer>[];
    final complexOwnersList = <_Compiler>[];
    final complexParentXfList = <int>[];

    // Top-level blocks for Timeline Visibility Interval Index.
    final topLayers = <_Layer>[];
    final topPcEnd = <int>[];

    int emitOp(int op, int a0, int a1, int a2, int a3) {
      final pc = opCount++;
      final base = pc * 4;
      if (base == argsList.length) {
        argsList = Int32List(math.max(32, base * 2))
          ..setRange(0, base, argsList);
      }
      argsList[base] = a0;
      argsList[base + 1] = a1;
      argsList[base + 2] = a2;
      argsList[base + 3] = (a3 << 3) | op;
      return pc;
    }

    void patchArg1(int pc, int val) {
      argsList[pc * 4 + 1] = val;
    }

    void emitCompiler(
      _Compiler comp,
      int compBaseXf,
      bool compStableChain,
      int frameMapIdx,
      double mapInvStretch,
      double mapBias,
      int precompDepth,
      bool recordTopLevel,
    ) {
      // Only parent nodes can be requested more than once. Keep the
      // table lazy for compositions of unrelated layers.
      Map<_Layer, int>? parentTransforms;
      final chain = <_Layer>[];
      final baseIsStaticChain =
          compBaseXf == -1 || (xfInfoBuf[compBaseXf] & _xfStaticChain) != 0;

      // Materialize a pending local transform at its first consumer. Pass
      // the six scalars directly so recursive groups need no captured state.
      int materialize(
        int base,
        double a,
        double b,
        double c,
        double d,
        double tx,
        double ty,
      ) {
        if (base < 0) return addStaticBaked(-1, true, a, b, c, d, tx, ty);
        if (xfInfoBuf[base] & _xfStaticChain == 0) {
          return addStaticBaked(base, false, a, b, c, d, tx, ty);
        }
        final pb = xfInfoBuf[base] >>> _xfShift;
        final pa = bakedLocalList[pb], pbb = bakedLocalList[pb + 1];
        final pc = bakedLocalList[pb + 2], pd = bakedLocalList[pb + 3];
        return addStaticBaked(
          -1,
          true,
          pa * a + pc * b,
          pbb * a + pd * b,
          pa * c + pc * d,
          pbb * c + pd * d,
          pa * tx + pc * ty + bakedLocalList[pb + 4],
          pbb * tx + pd * ty + bakedLocalList[pb + 5],
        );
      }

      int appendTransform(_Layer layer, int parentXf) {
        final t = layer.transform;
        if (t.isSpatialIdentity) {
          return parentXf;
        }
        if (t.isSpatialStatic) {
          evalStaticLocal(t, tmp6);
          return materialize(
            parentXf,
            tmp6[0],
            tmp6[1],
            tmp6[2],
            tmp6[3],
            tmp6[4],
            tmp6[5],
          );
        }
        return addDynamicTransform(parentXf, t, frameMapIdx);
      }

      int ensureLayerTransform(_Layer layer) {
        if (!layer.hasAnySpatialTransform) return compBaseXf;
        if (layer.hasChildren) {
          final cached = parentTransforms?[layer];
          if (cached != null) return cached;
        }
        chain.clear();
        var parentXf = compBaseXf;
        _Layer? node = layer;
        while (node != null && node.hasAnySpatialTransform) {
          if (node.hasStaticSpatialChain && baseIsStaticChain) {
            // Bake an entirely static prefix into one node, preserving
            // the original parent-to-child order of floating point ops.
            final first = chain.length;
            for (_Layer? p = node; p != null; p = p.parent) {
              final cached = parentTransforms?[p];
              // A near-identity matrix may have been elided for drawing.
              // Only resume from a prefix with all six exact coefficients.
              if (cached != null && cached >= 0) {
                parentXf = cached;
                break;
              }
              if (!p.transform.isSpatialIdentity ||
                  p.childCount > 1 ||
                  p.hasContent) {
                chain.add(p);
              }
            }
            var a = 1.0, b = 0.0, c = 0.0, d = 1.0, tx = 0.0, ty = 0.0;
            if (parentXf != -1) {
              final pb = xfInfoBuf[parentXf] >>> _xfShift;
              a = bakedLocalList[pb];
              b = bakedLocalList[pb + 1];
              c = bakedLocalList[pb + 2];
              d = bakedLocalList[pb + 3];
              tx = bakedLocalList[pb + 4];
              ty = bakedLocalList[pb + 5];
            }
            for (var i = chain.length - 1; i >= first; i--) {
              final current = chain[i];
              _composeAffine(current.transform, 0.0, a, b, c, d, tx, ty, tmp6);
              a = tmp6[0];
              b = tmp6[1];
              c = tmp6[2];
              d = tmp6[3];
              tx = tmp6[4];
              ty = tmp6[5];
              // A drawable ancestor or branch point will be requested
              // again. Keep single-use null layers folded into their child.
              if (i > first && (current.childCount > 1 || current.hasContent)) {
                (parentTransforms ??= Map.identity())[current] = addStaticBaked(
                  -1,
                  true,
                  a,
                  b,
                  c,
                  d,
                  tx,
                  ty,
                );
              }
            }
            chain.length = first;
            parentXf = addStaticBaked(-1, true, a, b, c, d, tx, ty);
            if (node.hasChildren) {
              (parentTransforms ??= Map.identity())[node] = parentXf;
            }
            break;
          }
          chain.add(node);
          node = node.parent;
          if (node != null) {
            final cached = parentTransforms?[node];
            if (cached != null) {
              parentXf = cached;
              break;
            }
          }
        }
        for (var i = chain.length - 1; i >= 0; i--) {
          final current = chain[i];
          parentXf = appendTransform(current, parentXf);
          if (current.hasChildren) {
            (parentTransforms ??= Map.identity())[current] = parentXf;
          }
        }
        return parentXf;
      }

      void emitGroup(
        _Group group,
        int baseXf,
        bool hasPendingStatic,
        double sa,
        double sb,
        double sc,
        double sd,
        double stx,
        double sty,
        double staticOpacity,
        int opacityDepth,
        bool stableChain,
      ) {
        final t = group.transform;
        var nextStaticOpacity = staticOpacity;
        var dynamicOpacityPc = -1;
        var nextOpacityDepth = opacityDepth;

        if (!t.isFullyOpaque) {
          if (t.opacity.isStatic) {
            final pct = _clampOpacityPercent(t.opacity.scalar(0.0));
            if (pct <= 0) return;
            nextStaticOpacity *= pct / 100.0;
          } else {
            final trackIdx = groupOpacityTracksList.length;
            groupOpacityTracksList.add(t.opacity);
            dynamicOpacityPc = emitOp(
              _opGroupOpacity,
              trackIdx,
              0,
              opacityDepth,
              0,
            );
            nextOpacityDepth = opacityDepth + 1;
          }
        }

        var curBaseXf = baseXf;
        var curHasPending = hasPendingStatic;
        var ca = sa, cb = sb, cc = sc, cd = sd, ctx = stx, cty = sty;
        final nextStable = stableChain && t.isSpatialStatic;

        if (!t.isSpatialIdentity) {
          if (t.isSpatialStatic) {
            if (curHasPending) {
              _composeAffine(t, 0.0, ca, cb, cc, cd, ctx, cty, tmp6);
              ca = tmp6[0];
              cb = tmp6[1];
              cc = tmp6[2];
              cd = tmp6[3];
              ctx = tmp6[4];
              cty = tmp6[5];
            } else {
              evalStaticLocal(t, tmp6);
              ca = tmp6[0];
              cb = tmp6[1];
              cc = tmp6[2];
              cd = tmp6[3];
              ctx = tmp6[4];
              cty = tmp6[5];
              curHasPending = true;
            }
          } else {
            if (curHasPending) {
              curBaseXf = materialize(curBaseXf, ca, cb, cc, cd, ctx, cty);
              curHasPending = false;
              ca = 1.0;
              cb = 0.0;
              cc = 0.0;
              cd = 1.0;
              ctx = 0.0;
              cty = 0.0;
            }
            curBaseXf = addDynamicTransform(curBaseXf, t, frameMapIdx);
          }
        }

        var styleXf = curHasPending ? -2 : curBaseXf;
        for (var i = group.drawCount - 1; i >= 0; i--) {
          final d = group.drawAt(i);
          if (d is _Group) {
            emitGroup(
              d,
              curBaseXf,
              curHasPending,
              ca,
              cb,
              cc,
              cd,
              ctx,
              cty,
              nextStaticOpacity,
              nextOpacityDepth,
              nextStable,
            );
          } else if (d is _Style) {
            final staticAlpha = (nextStaticOpacity * 255.0).round().clamp(
              0,
              255,
            );
            if (staticAlpha == 0) continue;
            final styleIdx = stylesList.length;
            stylesList.add(d);
            if (styleXf == -2) {
              styleXf = materialize(curBaseXf, ca, cb, cc, cd, ctx, cty);
            }
            emitOp(
              _opDrawStyle,
              styleIdx,
              styleXf,
              staticAlpha,
              nextStable ? _styleFlagStableTransform : 0,
            );
          }
        }

        if (dynamicOpacityPc != -1) {
          emitOp(_opGroupOpacityPop, opacityDepth, 0, 0, 0);
          patchArg1(dynamicOpacityPc, opCount);
        }
      }

      final layers = comp.layers;
      for (var i = layers.length - 1; i >= 0; i--) {
        final layer = layers[i];
        if (layer.hidden || layer.isMatteSource || !layer.hasContent) {
          continue;
        }

        final isSimpleBase =
            layer.matte == null &&
            !layer.hasActiveMasks &&
            layer.blendMode == 0 &&
            layer.innerShadow == null &&
            layer.fillEffect == null &&
            layer.blurEffect == null &&
            layer.dropShadow == null &&
            !(layer.group?.hasDynamicRepeater ?? false);

        // 1. Simple shape or image layer
        if (isSimpleBase &&
            layer.child == null &&
            (layer.group != null || layer.image != null)) {
          final opTrack = layer.transform.opacity;
          var staticLayerAlpha = 255;
          var hasDynOpacity = false;
          if (!layer.transform.isFullyOpaque) {
            if (opTrack.isStatic) {
              staticLayerAlpha =
                  (_clampOpacityPercent(opTrack.scalar(0.0)) * 255 / 100)
                      .toInt()
                      .clamp(0, 255);
              if (staticLayerAlpha == 0) continue;
            } else {
              hasDynOpacity = true;
            }
          }

          final layerMetaIdx = layerMetaCount++;
          if (layerMetaIdx == layerIpBuf.length) {
            final next = math.max(8, layerMetaIdx * 2);
            layerIpBuf = Float64List(next)
              ..setRange(0, layerMetaIdx, layerIpBuf);
            layerOpBuf = Float64List(next)
              ..setRange(0, layerMetaIdx, layerOpBuf);
          }
          layerIpBuf[layerMetaIdx] = layer.ip;
          layerOpBuf[layerMetaIdx] = layer.op;
          layerOpacityTracksList.add(hasDynOpacity ? opTrack : null);

          final layerBeginPc = emitOp(
            _opLayerSimple,
            layerMetaIdx,
            0,
            staticLayerAlpha,
            hasDynOpacity ? _layerFlagDynamicOpacity : 0,
          );

          final layerXf = ensureLayerTransform(layer);
          final beforeStyles = opCount;
          if (layer.group != null) {
            emitGroup(
              layer.group!,
              layerXf,
              false,
              1.0,
              0.0,
              0.0,
              1.0,
              0.0,
              0.0,
              1.0,
              0,
              compStableChain && layer.hasStaticSpatialChain,
            );
          }
          if (layer.image != null) {
            final imgIdx = imagesList.length;
            imagesList.add(layer.image!);
            emitOp(
              _opDrawImage,
              imgIdx,
              layerXf,
              255,
              compStableChain && layer.hasStaticSpatialChain
                  ? _styleFlagStableTransform
                  : 0,
            );
          }

          if (opCount == beforeStyles) {
            opCount--;
            layerMetaCount--;
            layerOpacityTracksList.removeLast();
            continue;
          }
          patchArg1(layerBeginPc, opCount);
          if (recordTopLevel) {
            topLayers.add(layer);
            topPcEnd.add(opCount);
          }
          continue;
        }

        // 2. Inlineable axis-aligned precomp layer
        final child = layer.child;
        if (isSimpleBase &&
            child != null &&
            layer.group == null &&
            layer.image == null &&
            precompDepth < _maxInlinePrecompDepth &&
            layer.timeRemap == null &&
            layer.stretch != 0.0 &&
            !child.hasNonNormalBlend &&
            layer.hasAxisAlignedSpatialChain) {
          final invStretch = 1.0 / layer.stretch;
          final childInvStretch = mapInvStretch * invStretch;
          final childBias = (mapBias - layer.offset) * invStretch;
          final childFrameMapIdx = addFrameMap(childInvStretch, childBias);
          if (childFrameMapIdx >= 0) {
            final opTrack = layer.transform.opacity;
            var staticLayerAlpha = 255;
            var hasDynOpacity = false;
            if (!layer.transform.isFullyOpaque) {
              if (opTrack.isStatic) {
                staticLayerAlpha =
                    (_clampOpacityPercent(opTrack.scalar(0.0)) * 255 / 100)
                        .toInt()
                        .clamp(0, 255);
                if (staticLayerAlpha == 0) continue;
              } else {
                hasDynOpacity = true;
              }
            }

            final layerXf = ensureLayerTransform(layer);
            final metaIdx = precompOpacityTracksList.length;
            if (precompMetaLen + _precompMetaStride > precompMetaBuf.length) {
              precompMetaBuf = Float64List(
                math.max(_precompMetaStride * 4, precompMetaLen * 2),
              )..setRange(0, precompMetaLen, precompMetaBuf);
            }
            precompMetaBuf[precompMetaLen++] = layer.ip;
            precompMetaBuf[precompMetaLen++] = layer.op;
            precompMetaBuf[precompMetaLen++] = layer.offset;
            precompMetaBuf[precompMetaLen++] = invStretch;
            precompMetaBuf[precompMetaLen++] = child.width;
            precompMetaBuf[precompMetaLen++] = child.height;
            precompOpacityTracksList.add(hasDynOpacity ? opTrack : null);

            final pushPc = emitOp(
              _opPushPrecomp,
              metaIdx,
              0, // patched after _opPopPrecomp
              layerXf,
              (staticLayerAlpha << 8) |
                  (precompDepth << 1) |
                  (hasDynOpacity ? 1 : 0),
            );
            final beforeChild = opCount;
            emitCompiler(
              child,
              layerXf,
              compStableChain && layer.hasStaticSpatialChain,
              childFrameMapIdx,
              childInvStretch,
              childBias,
              precompDepth + 1,
              false,
            );

            if (opCount == beforeChild) {
              opCount--;
              precompMetaLen -= _precompMetaStride;
              precompOpacityTracksList.removeLast();
              continue;
            }
            emitOp(_opPopPrecomp, precompDepth, 0, 0, 0);
            patchArg1(pushPc, opCount);
            if (recordTopLevel) {
              topLayers.add(layer);
              topPcEnd.add(opCount);
            }
            continue;
          }
        }

        // 3. Complex layer (masks, mattes, blend modes, effects, rotated/timeRemap precomps)
        final complexIdx = complexLayersList.length;
        complexLayersList.add(layer);
        complexOwnersList.add(comp);
        complexParentXfList.add(compBaseXf);
        emitOp(_opLayerComplex, complexIdx, 0, 0, 0);
        if (recordTopLevel) {
          topLayers.add(layer);
          topPcEnd.add(opCount);
        }
      }
    }

    emitCompiler(
      rootComp,
      -1,
      true,
      0,
      1.0,
      0.0,
      0,
      rootComp.layers.length >= 24,
    );
    final (intervalTimes, intervalRangeOffset, activeRanges) = _visibilityIndex(
      rootComp,
      topLayers,
      topPcEnd,
    );

    return _FlatScene(
      transformCount: xfCount,
      parentIdx: xfCount == parentIdxBuf.length
          ? parentIdxBuf
          : parentIdxBuf.sublist(0, xfCount),
      xfInfo: xfCount == xfInfoBuf.length
          ? xfInfoBuf
          : xfInfoBuf.sublist(0, xfCount),
      bakedLocal: bakedLength == bakedLocalList.length
          ? bakedLocalList
          : bakedLocalList.sublist(0, bakedLength),
      xfTransforms: List<_Transform?>.of(xfTransformsList, growable: false),
      frameMaps: frameMapsLen == frameMapsBuf.length
          ? frameMapsBuf
          : frameMapsBuf.sublist(0, frameMapsLen),
      opCount: opCount,
      args: argsList.length == opCount * 4
          ? argsList
          : argsList.sublist(0, opCount * 4),
      layerIp: layerMetaCount == layerIpBuf.length
          ? layerIpBuf
          : layerIpBuf.sublist(0, layerMetaCount),
      layerOp: layerMetaCount == layerOpBuf.length
          ? layerOpBuf
          : layerOpBuf.sublist(0, layerMetaCount),
      layerOpacityTracks: List<Track?>.of(
        layerOpacityTracksList,
        growable: false,
      ),
      groupOpacityTracks: List<Track>.of(
        groupOpacityTracksList,
        growable: false,
      ),
      precompMeta: precompMetaLen == precompMetaBuf.length
          ? precompMetaBuf
          : precompMetaBuf.sublist(0, precompMetaLen),
      precompOpacityTracks: List<Track?>.of(
        precompOpacityTracksList,
        growable: false,
      ),
      styles: List<_Style>.of(stylesList, growable: false),
      images: List<LottieImageAsset>.of(imagesList, growable: false),
      complexLayers: List<_Layer>.of(complexLayersList, growable: false),
      complexOwners: List<_Compiler>.of(complexOwnersList, growable: false),
      complexParentXf: Int32List.fromList(complexParentXfList),
      hasComplexLayers: complexLayersList.isNotEmpty,
      intervalTimes: intervalTimes,
      intervalRangeOffset: intervalRangeOffset,
      activeRanges: activeRanges,
    );
  }

  // Each top-level block occupies [previousEnd, end) in painter order.
  // At a boundary between blocks we need a PC exactly where visibility
  // changes. The symmetric difference of two time spans has at most two
  // pieces. Count those endpoints before allocating any range storage.
  static (Float64List, Int32List, Int32List) _visibilityIndex(
    _Compiler root,
    List<_Layer> blocks,
    List<int> ends,
  ) {
    final start = root.start, end = root.end;
    if (blocks.length >= 24 && end > start) {
      final times = <double>{start, end};
      for (final layer in blocks) {
        if (layer.ip > start && layer.ip < end) times.add(layer.ip);
        if (layer.op > start && layer.op < end) times.add(layer.op);
        if (times.length > 513) break;
      }
      if (times.length >= 3 && times.length <= 513) {
        final sorted = Float64List.fromList(times.toList())..sort();
        final (offsets, ranges) = _visibilityRanges(sorted, blocks, ends);
        return (sorted, offsets, ranges);
      }
    }
    return (Float64List(0), Int32List(0), Int32List(0));
  }

  static (Int32List, Int32List) _visibilityRanges(
    Float64List times,
    List<_Layer> blocks,
    List<int> ends,
  ) {
    final last = times.length - 1;
    int boundary(double t) {
      if (t <= times.first) return 0;
      if (t >= times.last) return last;
      var lo = 0, hi = last;
      while (lo < hi) {
        final mid = (lo + hi) >>> 1;
        if (times[mid] < t) {
          lo = mid + 1;
        } else {
          hi = mid;
        }
      }
      return lo;
    }

    final cursor = Int32List(last + 1);
    final next = Uint16List(last + 1);
    void walk(Int32List? output) {
      void emit(int lo, int hi, int pc) {
        if (lo >= hi) return;
        if (output == null) {
          cursor[lo]++;
          cursor[hi]--;
        } else {
          for (var k = next[lo]; k < hi; k = next[k + 1]) {
            output[cursor[k]++] = pc;
          }
        }
      }

      var a = 0, b = 0;
      for (var i = 0; i <= blocks.length; i++) {
        var c = 0, d = 0;
        if (i < blocks.length) {
          final layer = blocks[i];
          c = boundary(layer.ip);
          d = boundary(layer.op);
          if (c >= d) c = d = 0;
        }
        final pc = i == 0 ? 0 : ends[i - 1];
        if (b <= c || d <= a) {
          emit(a, b, pc);
          emit(c, d, pc);
        } else {
          emit(math.min(a, c), math.max(a, c), pc);
          emit(math.min(b, d), math.max(b, d), pc);
        }
        a = c;
        b = d;
      }
    }

    walk(null);
    // Bound the index to O(blocks + intervals). Fragmented intervals use
    // the interpreter's own visibility checks. Skip them in the write pass.
    final offsets = Int32List(last + 1);
    final limit = math.max(16, (blocks.length * 4) ~/ last);
    var count = 0;
    for (var k = 0; k < last; k++) {
      count += cursor[k];
      assert(count.isEven && count >= 0);
      offsets[k + 1] = offsets[k] + (count > limit ? 2 : count);
      cursor[k] = count > limit ? -1 : offsets[k];
    }
    final ranges = Int32List(offsets.last);
    next[last] = last;
    for (var k = last - 1; k >= 0; k--) {
      if (cursor[k] < 0) {
        ranges[offsets[k] + 1] = ends.last;
        next[k] = next[k + 1];
      } else {
        next[k] = k;
      }
    }
    walk(ranges);
    return (offsets, ranges);
  }

  /// Ensures world matrix for [idx] is computed into [slab.mats] at `idx * 6`
  /// given root affine `(ra, rb, rc, rd, rtx, rty)` and root [rootFrame].
  @pragma('vm:prefer-inline')
  int _ensureWorldMatrix(
    int idx,
    double rootFrame,
    double ra,
    double rb,
    double rc,
    double rd,
    double rtx,
    double rty,
    _MatCacheSlab slab,
  ) {
    final stamp = slab.stamp;
    final gen = slab.gen;
    final base = idx * 6;
    if (stamp[idx] == gen) return base;
    final pIdx = parentIdx[idx];
    if (pIdx < 0 || stamp[pIdx] == gen) {
      final mats = slab.mats;
      final double pa, pb, pc, pd, ptx, pty;
      if (pIdx < 0) {
        pa = ra;
        pb = rb;
        pc = rc;
        pd = rd;
        ptx = rtx;
        pty = rty;
      } else {
        final pBase = pIdx * 6;
        pa = mats[pBase];
        pb = mats[pBase + 1];
        pc = mats[pBase + 2];
        pd = mats[pBase + 3];
        ptx = mats[pBase + 4];
        pty = mats[pBase + 5];
      }
      final f = xfInfo[idx];
      if ((f & _xfStatic) != 0) {
        final offset = f >>> _xfShift;
        if ((f & _xfTransOnly) != 0) {
          final dx = bakedLocal[offset + 4];
          final dy = bakedLocal[offset + 5];
          mats[base] = pa;
          mats[base + 1] = pb;
          mats[base + 2] = pc;
          mats[base + 3] = pd;
          mats[base + 4] = ptx + pa * dx + pc * dy;
          mats[base + 5] = pty + pb * dx + pd * dy;
        } else {
          final la = bakedLocal[offset];
          final lb = bakedLocal[offset + 1];
          final lc = bakedLocal[offset + 2];
          final ld = bakedLocal[offset + 3];
          final ltx = bakedLocal[offset + 4];
          final lty = bakedLocal[offset + 5];
          mats[base] = pa * la + pc * lb;
          mats[base + 1] = pb * la + pd * lb;
          mats[base + 2] = pa * lc + pc * ld;
          mats[base + 3] = pb * lc + pd * ld;
          mats[base + 4] = pa * ltx + pc * lty + ptx;
          mats[base + 5] = pb * ltx + pd * lty + pty;
        }
      } else {
        final fm = f >>> _xfShift;
        final tf = fm == 0
            ? rootFrame
            : rootFrame * frameMaps[fm * 2] + frameMaps[fm * 2 + 1];
        _composeAffine(
          xfTransforms[idx]!,
          tf,
          pa,
          pb,
          pc,
          pd,
          ptx,
          pty,
          mats,
          base,
        );
      }
      stamp[idx] = gen;
      return base;
    }
    return _resolveMatrix(
      idx,
      rootFrame,
      ra,
      rb,
      rc,
      rd,
      rtx,
      rty,
      stamp,
      slab.mats,
      gen,
      false,
    );
  }

  int _ensureCanvasWorldMatrix(int idx, double rootFrame) {
    final info = xfInfo[idx];
    if ((info & _xfStaticChain) != 0) return info >>> _xfShift;
    return _resolveMatrix(
      idx,
      rootFrame,
      1,
      0,
      0,
      1,
      0,
      0,
      _canvasStamp!,
      _canvasWorldMats!,
      _canvasGen,
      true,
    );
  }

  // Canvas matrices start at identity, so their static ancestors already
  // have usable world matrices in bakedLocal. Software adds a device transform.
  int _resolveMatrix(
    int idx,
    double rootFrame,
    double ra,
    double rb,
    double rc,
    double rd,
    double rtx,
    double rty,
    Int32List stamp,
    Float64List mats,
    int gen,
    bool canvas,
  ) {
    if (stamp[idx] == gen) return idx * 6;
    final requested = idx;
    // Uncomputed stamps double as a reverse chain. Child links are read only
    // on the return walk. No per-frame stack allocation.
    var child = -1;
    while (true) {
      final parent = parentIdx[idx];
      if (parent < 0 ||
          stamp[parent] == gen ||
          (canvas && (xfInfo[parent] & _xfStaticChain) != 0)) {
        break;
      }
      stamp[idx] = ~child;
      child = idx;
      idx = parent;
    }
    while (true) {
      final base = idx * 6;
      final pIdx = parentIdx[idx];
      final double pa, pb, pc, pd, ptx, pty;
      if (pIdx < 0) {
        pa = ra;
        pb = rb;
        pc = rc;
        pd = rd;
        ptx = rtx;
        pty = rty;
      } else {
        final baked = canvas && (xfInfo[pIdx] & _xfStaticChain) != 0;
        final pBase = baked ? xfInfo[pIdx] >>> _xfShift : pIdx * 6;
        final src = baked ? bakedLocal : mats;
        pa = src[pBase];
        pb = src[pBase + 1];
        pc = src[pBase + 2];
        pd = src[pBase + 3];
        ptx = src[pBase + 4];
        pty = src[pBase + 5];
      }
      final f = xfInfo[idx];
      if ((f & _xfStatic) != 0) {
        final offset = f >>> _xfShift;
        if ((f & _xfTransOnly) != 0) {
          final dx = bakedLocal[offset + 4];
          final dy = bakedLocal[offset + 5];
          mats[base] = pa;
          mats[base + 1] = pb;
          mats[base + 2] = pc;
          mats[base + 3] = pd;
          mats[base + 4] = ptx + pa * dx + pc * dy;
          mats[base + 5] = pty + pb * dx + pd * dy;
        } else {
          final la = bakedLocal[offset];
          final lb = bakedLocal[offset + 1];
          final lc = bakedLocal[offset + 2];
          final ld = bakedLocal[offset + 3];
          final ltx = bakedLocal[offset + 4];
          final lty = bakedLocal[offset + 5];
          mats[base] = pa * la + pc * lb;
          mats[base + 1] = pb * la + pd * lb;
          mats[base + 2] = pa * lc + pc * ld;
          mats[base + 3] = pb * lc + pd * ld;
          mats[base + 4] = pa * ltx + pc * lty + ptx;
          mats[base + 5] = pb * ltx + pd * lty + pty;
        }
      } else {
        final fm = f >>> _xfShift;
        final tf = fm == 0
            ? rootFrame
            : rootFrame * frameMaps[fm * 2] + frameMaps[fm * 2 + 1];
        _composeAffine(
          xfTransforms[idx]!,
          tf,
          pa,
          pb,
          pc,
          pd,
          ptx,
          pty,
          mats,
          base,
        );
      }
      stamp[idx] = gen;
      if (idx == requested) return base;
      idx = child;
      child = ~stamp[idx];
    }
  }

  /// Tier C (`ui.VectorCanvas`) flat execution loop with Precomp Inlining & Interval Index.
  void drawCanvas(
    _Compiler comp,
    VectorCanvas canvas,
    double rootFrame,
    int rootAlpha,
  ) {
    final nOps = opCount;
    if (nOps == 0) return;

    if (transformCount > 0) {
      if (_canvasStamp == null) {
        _canvasWorldMats = Float64List(transformCount * 6);
        _canvasStamp = Int32List(transformCount);
      }
      if (++_canvasGen > 0x7fffffff) {
        _canvasStamp!.fillRange(0, transformCount, 0);
        _canvasGen = 1;
      }
    }
    final alphaStack = groupOpacityTracks.isNotEmpty
        ? (_canvasAlphaStack ??= Uint8List(_Compiler._maxGroupDepth + 1))
        : null;
    final hasPrecomps = precompOpacityTracks.isNotEmpty;
    final pcFrameStack = hasPrecomps
        ? (_canvasPrecompFrameStack ??= Float64List(_maxInlinePrecompDepth))
        : null;
    final pcAlphaStack = hasPrecomps
        ? (_canvasPrecompAlphaStack ??= Int32List(_maxInlinePrecompDepth))
        : null;

    void applyTransformOnCanvas(int xfIdx) {
      final isStaticChain = (xfInfo[xfIdx] & _xfStaticChain) != 0;
      final base = _ensureCanvasWorldMatrix(xfIdx, rootFrame);
      final src = isStaticChain ? bakedLocal : _canvasWorldMats!;
      final a = src[base];
      final b = src[base + 1];
      final c = src[base + 2];
      final d = src[base + 3];
      final tx = src[base + 4];
      final ty = src[base + 5];
      canvas.save();
      if (a == 1.0 && b == 0.0 && c == 0.0 && d == 1.0) {
        if (tx != 0.0 || ty != 0.0) {
          canvas.translate(tx, ty);
        }
      } else {
        canvas.transform(Affine2D(a, b, c, d, tx, ty));
      }
    }

    var activeXf = -1;

    void runRange(int pcStart, int pcEnd) {
      var curFrame = rootFrame;
      var compAlpha = rootAlpha;
      var curAlpha = rootAlpha;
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
            final depth = args[aBase + 2];
            alphaStack![depth] = curAlpha;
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
            curAlpha = alphaStack![args[aBase]];
            pc++;

          case _opDrawStyle:
            final staticAlpha = args[aBase + 2];
            final drawAlpha = staticAlpha == 255
                ? curAlpha
                : SwarBlender.div255(curAlpha * staticAlpha);
            if (drawAlpha != 0) {
              final xfIdx = args[aBase + 1];
              if (xfIdx != activeXf) {
                if (activeXf != -1) {
                  canvas.restore();
                }
                activeXf = xfIdx;
                if (xfIdx != -1) {
                  applyTransformOnCanvas(xfIdx);
                }
              }
              styles[args[aBase]].draw(canvas, curFrame, drawAlpha);
            }
            pc++;

          case _opDrawImage:
            if (curAlpha != 0) {
              final asset = images[args[aBase]];
              final resolved = canvas.capabilities.supportsNativeBezier
                  ? asset.vectorImage
                  : asset.pixelImage;
              final iw = asset.effectiveWidth;
              final ih = asset.effectiveHeight;
              if (resolved != null && iw > 0 && ih > 0) {
                final xfIdx = args[aBase + 1];
                if (xfIdx != activeXf) {
                  if (activeXf != -1) {
                    canvas.restore();
                  }
                  activeXf = xfIdx;
                  if (xfIdx != -1) {
                    applyTransformOnCanvas(xfIdx);
                  }
                }
                final paint = _flatImagePaint
                  ..color = Color32.fromARGB(curAlpha, 0, 0, 0);
                canvas.drawImageRect(
                  resolved,
                  Rect2D.fromLTWH(
                    0,
                    0,
                    resolved.width.toDouble(),
                    resolved.height.toDouble(),
                  ),
                  Rect2D.fromLTWH(0, 0, iw, ih),
                  paint,
                );
              }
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
            final depth = (packed >>> 1) & 0x7F;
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
            if (activeXf != -1) {
              canvas.restore();
              activeXf = -1;
            }
            final cw = precompMeta[mBase + 4];
            final ch = precompMeta[mBase + 5];
            final xfIdx = args[aBase + 2];
            double minX = 0.0, minY = 0.0, maxX = cw, maxY = ch;
            if (xfIdx >= 0) {
              final isStaticChain = (xfInfo[xfIdx] & _xfStaticChain) != 0;
              final base = _ensureCanvasWorldMatrix(xfIdx, rootFrame);
              final src = isStaticChain ? bakedLocal : _canvasWorldMats!;
              final a = src[base], d = src[base + 3];
              final tx = src[base + 4], ty = src[base + 5];
              final x0 = tx, x1 = a * cw + tx;
              final y0 = ty, y1 = d * ch + ty;
              minX = x0 < x1 ? x0 : x1;
              maxX = x0 > x1 ? x0 : x1;
              minY = y0 < y1 ? y0 : y1;
              maxY = y0 > y1 ? y0 : y1;
            }
            canvas.save();
            canvas.clipRect(Rect2D.fromLTRB(minX, minY, maxX, maxY));
            pcFrameStack![depth] = curFrame;
            pcAlphaStack![depth] = compAlpha;
            curFrame =
                (curFrame - precompMeta[mBase + 2]) * precompMeta[mBase + 3];
            compAlpha = nextCompAlpha;
            curAlpha = nextCompAlpha;
            pc++;

          case _opPopPrecomp:
            if (activeXf != -1) {
              canvas.restore();
              activeXf = -1;
            }
            canvas.restore();
            final depth = args[aBase];
            curFrame = pcFrameStack![depth];
            compAlpha = pcAlphaStack![depth];
            curAlpha = compAlpha;
            pc++;

          case _opLayerComplex:
            if (activeXf != -1) {
              canvas.restore();
              activeXf = -1;
            }
            final cIdx = args[aBase];
            final pXf = complexParentXf[cIdx];
            if (pXf >= 0) {
              applyTransformOnCanvas(pXf);
              complexOwners[cIdx]._drawComplexLayerCanvas(
                complexLayers[cIdx],
                canvas,
                curFrame,
                compAlpha,
              );
              canvas.restore();
            } else {
              complexOwners[cIdx]._drawComplexLayerCanvas(
                complexLayers[cIdx],
                canvas,
                curFrame,
                compAlpha,
              );
            }
            pc++;

          default:
            pc++;
        }
      }
    }

    if (hasIntervalIndex) {
      final k = findInterval(rootFrame);
      if (k >= 0) {
        final rStart = intervalRangeOffset[k];
        final rEnd = intervalRangeOffset[k + 1];
        for (var r = rStart; r < rEnd; r += 2) {
          runRange(activeRanges[r], activeRanges[r + 1]);
        }
        if (activeXf != -1) {
          canvas.restore();
        }
        return;
      }
    }

    runRange(0, nOps);
    if (activeXf != -1) {
      canvas.restore();
    }
  }
}
