part of '../renderer/raster_core.dart';

// Stored in the scene identity only for opt-in compositions. Never retain the
// JSON tree or attach metadata to ordinary layer, paint or transform nodes.
final class _PropertyIndex {
  late final _Compiler template;
  final _entries = <(_BindingKey, LottieBinding)>[];
  final _matches = <(LottieTarget, LottieProperty), List<_BindingKey>>{};
  final names = <String>[];

  // Only retain these ranges during compilation. Cloning a repeated precomp
  // shares its compiled data but binds each instance to its own owner nodes.
  final _ranges = Map<_Compiler, (int, int, int)>.identity();
  void remember(_Compiler child, int start) {
    _ranges[child] = (start, _entries.length, names.length);
  }

  void copyInstance(_Compiler child, _Fork fork) {
    final (start, end, depth) = _ranges[child]!;
    for (var i = start; i < end; i++) {
      final ((owner, property), info) = _entries[i];
      final copy = fork._memo[owner];
      if (copy == null) continue;
      final path = List<String>.unmodifiable([
        ...names,
        ...info.path.skip(depth),
      ]);
      _entries.add((
        (copy, property),
        (
          path: path,
          property: property,
          slot: info.slot,
          originalRgb: info.originalRgb,
        ),
      ));
    }
  }

  void push(Object? name) => names.add(name is String ? name : '');
  void pop() => names.removeLast();

  void _add(
    Object owner,
    LottieProperty property,
    List<String> path,
    Object? raw, [
    int? rgb,
  ]) {
    final id = raw is Map ? raw['sid'] : null;
    _entries.add((
      (owner, property),
      (
        path: path,
        property: property,
        slot: id is String ? id : null,
        originalRgb: rgb,
      ),
    ));
  }

  void transform(Object owner, Object? raw) {
    final tr = raw is Map ? raw : const {};
    final path = List<String>.unmodifiable(names);
    _add(owner, LottieProperty.position, path, tr['p']);
    _add(owner, LottieProperty.rotation, path, tr['r']);
    _add(owner, LottieProperty.scale, path, tr['s']);
    _add(owner, LottieProperty.opacity, path, tr['o']);
  }

  void paint(_Style paint, Map<String, dynamic> m) {
    final path = List<String>.unmodifiable([
      ...names,
      if (m['ty'] != 1) m['nm'] is String ? m['nm'] as String : '',
    ]);
    if (paint.gradient == null) {
      final rgb = paint.colorSlot == null
          ? paint.color.constant
          : paint.colorSlot!.fallback?.constant;
      _add(
        paint,
        LottieProperty.color,
        path,
        m['c'],
        rgb == null
            ? null
            : (_clampUnitByte(rgb[0]) << 16) |
                  (_clampUnitByte(rgb[1]) << 8) |
                  _clampUnitByte(rgb[2]),
      );
    } else {
      _add(paint, LottieProperty.gradient, path, m['g']['k']);
    }
    if (m['ty'] != 1) _add(paint, LottieProperty.opacity, path, m['o']);
    if (paint.stroke) _add(paint, LottieProperty.strokeWidth, path, m['w']);
  }

  // Keep the last globstar as a backtracking point. No recursion or regex.
  static bool _matchesPath(List<String> pattern, List<String> path) {
    var i = 0, j = 0, star = -1, retry = 0;
    while (j < path.length) {
      if (i < pattern.length && pattern[i] == '**') {
        star = i++;
        retry = j;
      } else if (i < pattern.length &&
          (pattern[i] == '*' || pattern[i] == path[j])) {
        i++;
        j++;
      } else if (star >= 0) {
        i = star + 1;
        j = ++retry;
      } else {
        return false;
      }
    }
    while (i < pattern.length && pattern[i] == '**') {
      i++;
    }
    return i == pattern.length;
  }

  List<_BindingKey> _resolve(LottieTarget target, LottieProperty property) {
    final key = (target, property);
    final previous = _matches[key];
    if (previous != null) return previous;
    final result = <_BindingKey>[];
    for (final (owner, info) in _entries) {
      if (info.property != property) continue;
      if (switch (target.selector) {
        LottieSelector.slot => info.slot == target.names.single,
        LottieSelector.path => _matchesPath(target.names, info.path),
        LottieSelector.originalColor => info.originalRgb == target.original,
        LottieSelector.all => true,
      }) {
        result.add(owner);
      }
    }
    // A color picker may produce unbounded selector combinations.
    if (result.length > 4096) return result;
    if (_matches.length >= 32) _matches.remove(_matches.keys.first);
    return _matches[key] = result;
  }

  _Compiler apply(FastLottieOptions options, _ColorTheme? theme) => _Fork(
    options: options,
    overrides: theme?.tracks ?? const {},
    edits: _bind(options.style.values),
  ).scene(template);

  // A layer-only variant can share the template's timing and all descendants.
  // A relative edit preserves the authored keyframe times and hold flags.
  bool supportsLayerEdits(FastLottieStyle style) {
    for (final rule in style.values) {
      if (rule.property == LottieProperty.color &&
          rule.target.selector == LottieSelector.slot) {
        continue;
      }
      if (rule.property != LottieProperty.opacity &&
          rule.property != LottieProperty.scale) {
        return false;
      }
      if (rule.frames.length > 1) return false;
      for (final (owner, property) in _resolve(rule.target, rule.property)) {
        if (owner is! _Layer ||
            owner.index >= template.layers.length ||
            !identical(template.layers[owner.index], owner)) {
          return false;
        }
        final original = property == LottieProperty.opacity
            ? owner.transform.opacity
            : owner.transform.scale;
        if (!original.isStatic && rule.operation == LottieOperation.replace) {
          return false;
        }
      }
    }
    return true;
  }

  _Compiler layerVariant(FastLottieOptions options) {
    final rules = options.style.values.where(
      (r) => r.property != LottieProperty.color,
    );
    final fork = _Fork(edits: _bind(rules));
    return _copyLayers(
      template,
      options,
      (l) => fork.transform(l.transform, l),
    );
  }

  // Apply rules in declaration order. Each relative rule sees the previous
  // edit for that binding. A replacement track is shared across its matches.
  Map<_BindingKey, Track> _bind(Iterable<LottieValue> values) {
    final edits = <_BindingKey, Track>{};
    for (final rule in values) {
      final property = rule.property;
      Track? replacement;
      for (final key in _resolve(rule.target, property)) {
        if (property == LottieProperty.gradient) {
          final gradient = (key.$1 as _Style).gradient!;
          edits[key] = _gradientColors(
            edits[key] ?? gradient.stops,
            gradient.count,
            rule.samples,
          );
        } else if (rule.operation == LottieOperation.replace) {
          edits[key] = replacement ??= _replacement(rule);
        } else {
          final owner = key.$1;
          final transform = switch (owner) {
            _Layer l => l.transform,
            _Group g => g.transform,
            _ => null,
          };
          final original =
              edits[key] ??
              switch (property) {
                LottieProperty.opacity =>
                  owner is _Style ? owner.opacity : transform!.opacity,
                LottieProperty.position =>
                  transform!.x == null
                      ? transform.position
                      : throw ArgumentError(
                          'Relative translation needs a combined position track',
                        ),
                LottieProperty.rotation => transform!.rotation,
                LottieProperty.scale => transform!.scale,
                _ => throw ArgumentError(
                  'Unsupported relative property: $property',
                ),
              };
          final samples = rule.samples;
          edits[key] = _mapSamples(original, (v, offset) {
            for (var i = 0; i < samples.length; i++) {
              final n = samples[i].toDouble();
              v[offset + i] = rule.operation == LottieOperation.add
                  ? v[offset + i] + n
                  : v[offset + i] * n;
              if (!v[offset + i].isFinite) {
                throw ArgumentError('Relative value exceeds float32 range');
              }
            }
          });
        }
      }
    }
    return edits;
  }
}

typedef _BindingKey = (Object, LottieProperty);

List<double> _channels(int rgb) => [
  (rgb >> 16) / 255,
  ((rgb >> 8) & 255) / 255,
  (rgb & 255) / 255,
];

Track _replacement(LottieValue rule) {
  final color = rule.property == LottieProperty.color;
  final vector =
      rule.property == LottieProperty.position ||
      rule.property == LottieProperty.scale;
  final scale =
      rule.property == LottieProperty.opacity ||
          rule.property == LottieProperty.scale
      ? 100.0
      : 1.0;
  List<double> sample(int i) => color
      ? _channels(rule.samples[i] as int)
      : vector
      ? [rule.samples[i * 2] * scale, rule.samples[i * 2 + 1] * scale]
      : [rule.samples[i] * scale];
  if (rule.frames.length < 2) return Track.constant(sample(0), gamma: color);
  final first = sample(0);
  final count = rule.frames.length;
  final values = Float32List(count * first.length);
  final meta = Int32List(count);
  for (var i = 0; i < count; i++) {
    values.setAll(i * first.length, sample(i));
    meta[i] = Keyframes.linearFlag | (rule.hold[i] ? Keyframes.holdFlag : 0);
  }
  return Track.animated(
    Keyframes(
      Float64List.fromList(rule.frames),
      first.length,
      first.length,
      meta,
      values,
      EasingTable.empty,
      null,
      false,
      compactMeta: true,
    ),
    false,
    gamma: color,
  );
}

// Edit a copy of every authored sample, including explicit segment ends.
// Share only immutable timing, easing and spatial tangents, never cursors.
Track _mapSamples(Track track, void Function(Float32List, int) edit) {
  final keys = track.keyframes;
  if (keys == null) {
    final values = Float32List.fromList(track.constant!);
    edit(values, 0);
    return Track.constantValues(values, gamma: track.gamma);
  }
  final values = keys.values.sublist(
    keys.valuesOffset,
    keys.valuesOffset + keys.valuesLength,
  );
  for (var i = 0; i < values.length; i += keys.stride) {
    edit(values, i);
  }
  return Track.animated(
    keys.withValues(values),
    track.simd,
    gamma: track.gamma,
  );
}

Track _gradientColors(Track original, int count, List<num> colors) {
  if (colors.length != count) {
    throw ArgumentError('Expected $count gradient colors');
  }
  final linear = Float32List(count * 3);
  for (var i = 0; i < count; i++) {
    final rgb = colors[i] as int;
    for (var j = 0; j < 3; j++) {
      linear[i * 3 + j] = Track.srgbToLinear(
        ((rgb >> (16 - 8 * j)) & 255) / 255,
      );
    }
  }
  return _mapSamples(original, (values, offset) {
    for (var i = 0; i < count; i++) {
      final start = offset + 4 * i + 1;
      values.setRange(start, start + 3, linear, 3 * i);
    }
  });
}
