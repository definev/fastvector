part of '../renderer/raster_core.dart';

final class _ColorSlot {
  const _ColorSlot(this.id, this.fallback, [this.error]);

  final String id;
  final Track? fallback;
  final UnsupportedLottieException? error;

  Track resolve(Map<String, Track>? overrides, Track current) {
    if (overrides == null) return current;
    return overrides[id] ?? fallback ?? (throw error!);
  }
}

// Compile only the theme's colors. Like other templates, the resulting
// keyframes are shared, while each playing scene forks its own cursors.
final class _ColorTheme {
  _ColorTheme(Map<String, dynamic> properties, FastLottieOptions options)
    : workerProperties =
          _isWeb && !const bool.fromEnvironment('FASTLOTTIE_BROWSER_WORKER')
          ? jsonEncode(properties)
          : null {
    final compiler = _Compiler(options);
    for (final entry in properties.entries) {
      tracks[entry.key] = compiler._track(
        entry.value,
        _JsonPath.root.field('slots').field(entry.key).field('p'),
        3,
        const [0, 0, 0],
        gamma: true,
      );
    }
    compiler._finalizeCompilePools();
  }

  final tracks = <String, Track>{};
  final String? workerProperties;
}

final class _ThemeCache {
  _ThemeCache(this.source);
  final DotLottieThemes source;
  final _themes = <String, _ColorTheme>{};

  _ColorTheme? select(FastLottieOptions options) {
    final id = options.style.themeId ?? source.initial;
    if (id == null) return null;
    final existing = _themes.remove(id);
    if (existing != null) return _themes[id] = existing;
    final theme = _ColorTheme(source.properties(id), options);
    // Bound retained, expanded keyframes independently of the archive size.
    if (_themes.length >= 4) _themes.remove(_themes.keys.first);
    return _themes[id] = theme;
  }
}

Map<String, Track> _colorOverrides(_ColorTheme? theme, FastLottieStyle style) {
  final base = theme?.tracks ?? const <String, Track>{};
  if (style.values.isEmpty) return base;
  return {
    ...base,
    for (final value in style.values)
      if (value.target.selector == LottieSelector.slot &&
          value.property == LottieProperty.color)
        value.target.names.single: _replacement(value),
  };
}

// Index the paints once, including shared repeater groups and nested precomps.
// RGB-only edits preserve every temporal decision (static flags and held frames).
List<_Style> _slotPaints(_Compiler root) {
  if (!root.needsVectorWorker) return const [];
  final paints = <_Style>[];
  final visited = Set<_Group>.identity();
  void visit(_Group group) {
    if (!visited.add(group)) return;
    for (var i = 0; i < group.drawCount; i++) {
      final draw = group.drawAt(i);
      if (draw is _Group) {
        visit(draw);
      } else if (draw is _RepeaterDraw) {
        visit(draw.content);
      } else if (draw is _Style && draw.colorSlot != null) {
        paints.add(draw);
      }
    }
  }

  void collect(_Compiler compiler) {
    for (final layer in compiler.layers) {
      final group = layer.group;
      if (group != null) visit(group);
      final child = layer.child;
      if (child != null) collect(child);
    }
  }

  collect(root);
  return paints;
}

bool _sameColorTiming(List<_Style> paints, Map<String, Track> colors) {
  for (final paint in paints) {
    final next = paint.colorSlot!.resolve(colors, paint.color);
    // Constants have null keyframes. Comparing by identity also allows
    // untouched animated slots without sharing a mutable evaluation cursor.
    if (!identical(next.keyframes, paint.color.keyframes)) return false;
  }
  return true;
}
