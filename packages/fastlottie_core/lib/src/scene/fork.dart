part of '../renderer/raster_core.dart';

/// New per-player state, sharing immutable compiled keyframes instead of parsing
/// JSON again. The template never receives native VectorPath/VectorPaint/cache objects.
class _Fork {
  _Fork({this.warm = false, this.options, this.overrides, this.edits});
  final FastLottieOptions? options;
  final Map<String, Track>? overrides;
  final Map<_BindingKey, Track>? edits;
  final bool warm;
  final _memo = Map<Object, Object>.identity();

  // Memoize only after construction. The compiler has already rejected
  // cycles. A shared source can be visited many times by different styles.
  T _remember<T extends Object>(T source, T result) {
    _memo[source] = result;
    if (warm) _primeSceneNode(result);
    return result;
  }

  Track track(Track value) {
    // Compilation finishes RGB normalization and the gamma flag before any
    // fork. Constant tracks have no evaluation state: at() returns their
    // read-only samples immediately. Animated tracks still own their cursor
    // and output per player.
    if (value.isStatic &&
        !const bool.fromEnvironment('FASTLOTTIE_COPY_CONSTANT_TRACKS')) {
      return value;
    }
    return _memo[value] as Track? ?? _remember(value, Track.fork(value));
  }

  _Transform transform(_Transform v, Object owner) {
    final rules = edits;
    if (rules != null) {
      final pos = rules[(owner, LottieProperty.position)];
      final scale = rules[(owner, LottieProperty.scale)];
      final rotation = rules[(owner, LottieProperty.rotation)];
      final opacity = rules[(owner, LottieProperty.opacity)];
      if (pos != null || scale != null || rotation != null || opacity != null) {
        return _Transform(
          track(v.anchor),
          track(pos ?? v.position),
          track(scale ?? v.scale),
          track(rotation ?? v.rotation),
          track(opacity ?? v.opacity),
          pos != null || v.x == null ? null : track(v.x!),
          pos != null || v.y == null ? null : track(v.y!),
          v.skew == null ? null : track(v.skew!),
          v.skewAxis == null ? null : track(v.skewAxis!),
          v.autoOrient,
        );
      }
    }
    if (v.isDrawIdentity) return _Transform.identity();
    return _memo[v] as _Transform? ??
        _remember(
          v,
          _Transform(
            track(v.anchor),
            track(v.position),
            track(v.scale),
            track(v.rotation),
            track(v.opacity),
            v.x == null ? null : track(v.x!),
            v.y == null ? null : track(v.y!),
            v.skew == null ? null : track(v.skew!),
            v.skewAxis == null ? null : track(v.skewAxis!),
            v.autoOrient,
          ),
        );
  }

  _PathSource source(_PathSource v) {
    final cached = _memo[v];
    if (cached != null) return cached as _PathSource;
    if (v is _Group) return _group(v);
    if (v is _Shape) return _remember(v, _Shape(source(v.content)));
    if (v is _TrimPart) return _remember(v, _TrimPart(trim(v.trim), v.index));
    if (v is _MergePathSource) {
      return _remember(
        v,
        _MergePathSource(v.sources.map(source).toList(growable: false), v.mode),
      );
    }
    if (v is _OffsetPathGeometry) {
      return _remember(
        v,
        _OffsetPathGeometry(
          source(v.input) as _Geometry,
          track(v.amount),
          v.lineJoin,
          track(v.miterLimit),
        ),
      );
    }
    if (v is _RoundedGeometry) {
      return _remember(
        v,
        _RoundedGeometry(source(v.input) as _Geometry, track(v.radius)),
      );
    }
    if (v is _BezierGeometry) {
      return _remember(
        v,
        _BezierGeometry(track(v.track), v.closed, v.closures, v.reverse),
      );
    }
    if (v is _Primitive) {
      return _remember(
        v,
        _Primitive(
          v.ellipse,
          track(v.position),
          track(v.size),
          track(v.radius),
          v.reverse,
        ),
      );
    }
    if (v is _PolyStarGeometry) {
      return _remember(
        v,
        _PolyStarGeometry(
          v.isStar,
          track(v.points),
          track(v.position),
          track(v.rotation),
          track(v.outerRadius),
          track(v.outerRoundness),
          v.innerRadius == null ? null : track(v.innerRadius!),
          v.innerRoundness == null ? null : track(v.innerRoundness!),
          v.reverse,
        ),
      );
    }
    throw StateError('Unknown compiled geometry');
  }

  _Draw draw(_Draw v) {
    final cached = _memo[v];
    if (cached != null) return cached as _Draw;
    if (v is _Group) return _group(v);
    if (v is _RepeaterDraw) {
      return _remember(
        v,
        _RepeaterDraw(
          group(v.content),
          track(v.copies),
          track(v.offset),
          track(v.startOpacity),
          track(v.endOpacity),
          transform(v.step, v),
          v.mode,
        ),
      );
    }
    if (v is _Style) {
      return _remember(
        v,
        _Style._packed(
          v,
          _sources(v._sources),
          track(
            edits?[(v, LottieProperty.color)] ??
                v.colorSlot?.resolve(overrides, v.color) ??
                v.color,
          ),
          track(edits?[(v, LottieProperty.opacity)] ?? v.opacity),
          track(edits?[(v, LottieProperty.strokeWidth)] ?? v.width),
          v.gradient == null ? null : gradient(v.gradient!, v),
          v.dash == null ? null : dash(v.dash!),
        ),
      );
    }
    throw StateError('Unknown compiled paint');
  }

  // Keep the packed representation through the fork. Singletons need
  // no temporary list, and multi-source paths need just one fixed copy.
  Object _sources(Object packed) {
    if (packed is _PathSource) return source(packed);
    final list = packed as List<_PathSource>;
    if (list.isEmpty) return const <_PathSource>[];
    return List<_PathSource>.generate(
      list.length,
      (i) => source(list[i]),
      growable: false,
    );
  }

  Object _draws(Object packed) {
    if (packed is _Draw) return draw(packed);
    final list = packed as List<_Draw>;
    if (list.isEmpty) return const <_Draw>[];
    return List<_Draw>.generate(
      list.length,
      (i) => draw(list[i]),
      growable: false,
    );
  }

  _Group group(_Group v) => _memo[v] as _Group? ?? _group(v);

  _Group _group(_Group v) => _remember(
    v,
    _Group._packed(
      _sources(v._sources),
      _draws(v._draws),
      transform(v.transform, v),
    ),
  );

  _GradientSpec gradient(_GradientSpec v, _Style owner) =>
      _memo[v] as _GradientSpec? ??
      _remember(
        v,
        _GradientSpec(
          v.count,
          track(edits?[(owner, LottieProperty.gradient)] ?? v.stops),
          track(v.start),
          track(v.end),
          v.radial,
          v.highlightLength == null ? null : track(v.highlightLength!),
          v.highlightAngle == null ? null : track(v.highlightAngle!),
        ),
      );
  _Trim trim(_Trim v) =>
      _memo[v] as _Trim? ??
      _remember(
        v,
        _Trim(
          v.inputs.map(source).toList(),
          track(v.start),
          track(v.end),
          track(v.offset),
          v.individual,
        ),
      );
  _Dash dash(_Dash v) =>
      _memo[v] as _Dash? ??
      _remember(v, _Dash(v.intervals.map(track).toList(), track(v.offset)));
  _Mask mask(_Mask v) =>
      _memo[v] as _Mask? ??
      _remember(
        v,
        _Mask(
          _BezierGeometry(
            track(v.geometry.track),
            v.geometry.closed,
            v.geometry.closures,
            v.geometry.reverse,
          ),
          v.mode,
          track(v.opacity),
          v.inverted,
          expand: v.expand == null ? null : track(v.expand!),
        ),
      );
  _Layer layer(_Layer v) {
    final result =
        _Layer(
            transform(v.transform, v),
            v.group == null ? null : group(v.group!),
            v.ip,
            v.op,
            v.hidden,
            child: v.child == null ? null : scene(v.child!),
            image: v.image,
            offset: v.offset,
            stretch: v.stretch,
            timeRemap: v.timeRemap == null ? null : track(v.timeRemap!),
            matteType: v.matteType,
            masks: v.masks?.map(mask).toList(),
            blendMode: v.blendMode,
            usesSetMatte: v.usesSetMatte,
            fillEffect: v.fillEffect == null
                ? null
                : _FillEffect(
                    track(v.fillEffect!.color),
                    track(v.fillEffect!.opacity),
                  ),
            blurEffect: v.blurEffect == null
                ? null
                : _BlurEffect(
                    track(v.blurEffect!.blurriness),
                    v.blurEffect!.dimensions,
                  ),
            dropShadow: v.dropShadow == null
                ? null
                : _DropShadow(
                    color: track(v.dropShadow!.color),
                    opacity: track(v.dropShadow!.opacity),
                    angle: track(v.dropShadow!.angle),
                    distance: track(v.dropShadow!.distance),
                    softness: track(v.dropShadow!.softness),
                    opacityScale: v.dropShadow!.opacityScale,
                    isLayerStyle: v.dropShadow!.isLayerStyle,
                    shadowOnly: v.dropShadow!.shadowOnly,
                  ),
            innerShadow: v.innerShadow == null
                ? null
                : _InnerShadow(
                    v.innerShadow!.dx,
                    v.innerShadow!.dy,
                    v.innerShadow!.argb,
                  ),
          )
          ..index = v.index
          ..childCount = v.childCount
          ..isMatteSource = v.isMatteSource;
    _memo[v] = result;
    return result;
  }

  _Compiler scene(_Compiler v) {
    final cached = _memo[v];
    if (cached != null) return cached as _Compiler;
    final result = _copyMetadata(v, options ?? v.options);
    for (final original in v.layers) {
      result.layers.add(layer(original));
    }
    _linkLayerCopies(v, result);
    if (warm) {
      for (final copy in result.layers) {
        _primeSceneNode(copy);
      }
    }
    return _remember(v, result);
  }
}

_Compiler _copyMetadata(_Compiler v, FastLottieOptions options) =>
    _Compiler(options)
      ..width = v.width
      ..height = v.height
      ..start = v.start
      ..end = v.end
      ..fps = v.fps
      ..commands = v.commands
      ..hasStroke = v.hasStroke
      ..needsVectorWorker = v.needsVectorWorker
      ..hasSharedParents = v.hasSharedParents
      ..imageAssets = v.imageAssets
      ..markers = v.markers;

// Share descendants only between undrawn templates, or when the previous
// player relinquishes ownership. Rebuild root nodes so cached bounds, parent
// chains and baked matrices/alphas cannot survive a layer transform change.
_Compiler _copyLayers(
  _Compiler source,
  FastLottieOptions options,
  _Transform Function(_Layer) transform,
) {
  final result = _copyMetadata(source, options)..slotPaints = source.slotPaints;
  for (final v in source.layers) {
    result.layers.add(
      _Layer(
          transform(v),
          v.group,
          v.ip,
          v.op,
          v.hidden,
          child: v.child,
          image: v.image,
          offset: v.offset,
          stretch: v.stretch,
          timeRemap: v.timeRemap,
          matteType: v.matteType,
          masks: v.masks,
          blendMode: v.blendMode,
          usesSetMatte: v.usesSetMatte,
          fillEffect: v.fillEffect,
          blurEffect: v.blurEffect,
          dropShadow: v.dropShadow,
          innerShadow: v.innerShadow,
        )
        ..index = v.index
        ..childCount = v.childCount
        ..isMatteSource = v.isMatteSource,
    );
  }
  _linkLayerCopies(source, result);
  return result;
}

// All nodes exist before linking, including forward references. Warm caches
// must see the complete chain or they can incorrectly treat it as static.
void _linkLayerCopies(_Compiler source, _Compiler result) {
  for (final v in source.layers) {
    final layer = result.layers[v.index];
    if (v.parent != null) layer.parent = result.layers[v.parent!.index];
    if (v.matte != null) layer.matte = result.layers[v.matte!.index];
  }
}

bool _primeSceneNode(Object value) => switch (value) {
  _Group g => g.isPathStatic == g.isStatic,
  _PathSource s => s.isPathStatic == s.isStatic,
  _Draw d => d.isStatic,
  _Layer l => l.isStatic == l.hasAnySpatialTransform,
  _Transform t => t.isStatic,
  _Mask m => m.isStatic,
  _Compiler c => c.isStatic,
  _ => false,
};
