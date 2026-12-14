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
  T _copy<T extends Object>(T source, T Function() create) {
    final result = _memo.putIfAbsent(source, create) as T;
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
    return _copy(value, () => Track.fork(value));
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
        );
      }
    }
    return v.isDrawIdentity
        ? _Transform.identity()
        : _copy(
            v,
            () => _Transform(
              track(v.anchor),
              track(v.position),
              track(v.scale),
              track(v.rotation),
              track(v.opacity),
              v.x == null ? null : track(v.x!),
              v.y == null ? null : track(v.y!),
              v.skew == null ? null : track(v.skew!),
              v.skewAxis == null ? null : track(v.skewAxis!),
            ),
          );
  }

  _PathSource source(_PathSource v) {
    if (v is _Group) return group(v);
    if (v is _Shape) return _copy(v, () => _Shape(source(v.content)));
    if (v is _TrimPart) return _copy(v, () => _TrimPart(trim(v.trim), v.index));
    if (v is _MergePathSource) {
      return _copy(
        v,
        () => _MergePathSource(
          v.sources.map(source).toList(growable: false),
          v.mode,
        ),
      );
    }
    if (v is _RoundedGeometry) {
      return _copy(
        v,
        () => _RoundedGeometry(source(v.input) as _Geometry, track(v.radius)),
      );
    }
    if (v is _BezierGeometry) {
      return _copy(
        v,
        () => _BezierGeometry(track(v.track), v.closed, v.closures, v.reverse),
      );
    }
    if (v is _Primitive) {
      return _copy(
        v,
        () => _Primitive(
          v.ellipse,
          track(v.position),
          track(v.size),
          track(v.radius),
          v.reverse,
        ),
      );
    }
    if (v is _PolyStarGeometry) {
      return _copy(
        v,
        () => _PolyStarGeometry(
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
    if (v is _Group) return group(v);
    if (v is _Style) {
      return _copy(
        v,
        () => _Style(
          v.sources.map(source).toList(growable: false),
          track(
            edits?[(v, LottieProperty.color)] ??
                v.colorSlot?.resolve(overrides, v.color) ??
                v.color,
          ),
          track(edits?[(v, LottieProperty.opacity)] ?? v.opacity),
          track(edits?[(v, LottieProperty.strokeWidth)] ?? v.width),
          v.stroke,
          v.evenOdd,
          v.cap,
          v.join,
          v.miter,
          colorSlot: v.colorSlot,
          gradient: v.gradient == null ? null : gradient(v.gradient!, v),
          dash: v.dash == null ? null : dash(v.dash!),
        ),
      );
    }
    throw StateError('Unknown compiled paint');
  }

  _Group group(_Group v) => _copy(
    v,
    () => _Group(
      v.sources.map(source).toList(growable: false),
      v.draws.map(draw).toList(growable: false),
      transform(v.transform, v),
    ),
  );
  _GradientSpec gradient(_GradientSpec v, _Style owner) => _copy(
    v,
    () => _GradientSpec(
      v.count,
      track(edits?[(owner, LottieProperty.gradient)] ?? v.stops),
      track(v.start),
      track(v.end),
      v.radial,
      v.highlightLength == null ? null : track(v.highlightLength!),
      v.highlightAngle == null ? null : track(v.highlightAngle!),
    ),
  );
  _Trim trim(_Trim v) => _copy(
    v,
    () => _Trim(
      v.inputs.map(source).toList(),
      track(v.start),
      track(v.end),
      track(v.offset),
      v.individual,
    ),
  );
  _Dash dash(_Dash v) =>
      _copy(v, () => _Dash(v.intervals.map(track).toList(), track(v.offset)));
  _Mask mask(_Mask v) => _copy(
    v,
    () => _Mask(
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
  _Layer layer(_Layer v) => _copy(
    v,
    () =>
        _Layer(
            transform(v.transform, v),
            v.group == null ? null : group(v.group!),
            v.ip,
            v.op,
            v.hidden,
            child: v.child == null ? null : scene(v.child!),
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
            innerShadow: v.innerShadow == null
                ? null
                : _InnerShadow(
                    v.innerShadow!.dx,
                    v.innerShadow!.dy,
                    v.innerShadow!.argb,
                  ),
          )
          ..parent = v.parent == null ? null : layer(v.parent!)
          ..index = v.index
          ..hasChildren = v.hasChildren
          ..isMatteSource = v.isMatteSource,
  );
  _Compiler scene(_Compiler v) => _copy(v, () {
    final result = _copyMetadata(v, options ?? v.options)
      ..layers.addAll(v.layers.map(layer));
    for (var i = 0; i < v.layers.length; i++) {
      final matte = v.layers[i].matte;
      if (matte != null) result.layers[i].matte = layer(matte);
    }
    return result;
  });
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
      ..hasSharedParents = v.hasSharedParents;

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
          offset: v.offset,
          stretch: v.stretch,
          timeRemap: v.timeRemap,
          matteType: v.matteType,
          masks: v.masks,
          blendMode: v.blendMode,
          usesSetMatte: v.usesSetMatte,
          fillEffect: v.fillEffect,
          innerShadow: v.innerShadow,
        )
        ..index = v.index
        ..hasChildren = v.hasChildren
        ..isMatteSource = v.isMatteSource,
    );
  }
  for (final v in source.layers) {
    final layer = result.layers[v.index];
    if (v.parent != null) layer.parent = result.layers[v.parent!.index];
    if (v.matte != null) layer.matte = result.layers[v.matte!.index];
  }
  return result;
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
