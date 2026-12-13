import 'package:meta/meta.dart';

/// A sample at a source frame. Hold the value to the next key, or interpolate.
typedef LottieKeyframe<T> = ({double frame, T value, bool hold});

enum LottieProperty {
  color,
  opacity,
  strokeWidth,
  rotation,
  position,
  scale,
  gradient,
}

enum LottieOperation { replace, add, multiply }

enum LottieSelector { slot, path, originalColor, all }

bool _equal(List<Object?> a, List<Object?> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

int _rgb(int rgb) => RangeError.checkValueInInterval(rgb, 0, 0xffffff, 'rgb');

/// A path is a list of exact names. * matches one level and ** any depth.
@immutable
final class LottieTarget {
  const LottieTarget._(this.selector, this.names, this.original);

  /// Exact, case-sensitive property sid.
  factory LottieTarget.slot(String name) {
    if (name.isEmpty) throw ArgumentError('Empty slot ID');
    return LottieTarget._(LottieSelector.slot, List.unmodifiable([name]), null);
  }

  /// Layer, nested group and paint names, starting at the root.
  factory LottieTarget.path(List<String> path) {
    if (path.isEmpty) throw ArgumentError('Empty key path');
    return LottieTarget._(LottieSelector.path, List.unmodifiable(path), null);
  }

  /// Matches constant solid colors before applying themes or other rules.
  factory LottieTarget.originalRgb(int rgb) =>
      LottieTarget._(LottieSelector.originalColor, const [], _rgb(rgb));
  const LottieTarget.all() : this._(LottieSelector.all, const [], null);

  final LottieSelector selector;
  final List<String> names;
  final int? original;

  /// Opaque sRGB, encoded as 0xRRGGBB.
  LottieValue rgb(int value) =>
      LottieValue._(this, LottieProperty.color, [_rgb(value)]);

  /// Replace one RGB value per stop while preserving offsets and alpha.
  LottieValue gradientRgb(List<int> colors) =>
      LottieValue._(this, LottieProperty.gradient, colors.map(_rgb).toList());

  /// Absolute alpha in 0..1. Does not change the paint color.
  LottieValue opacity(double value) =>
      LottieValue._(this, LottieProperty.opacity, [value]);
  LottieValue multiplyOpacity(double factor) => LottieValue._(
    this,
    LottieProperty.opacity,
    [factor],
    LottieOperation.multiply,
  );
  LottieValue strokeWidth(double value) =>
      LottieValue._(this, LottieProperty.strokeWidth, [value]);
  LottieValue rotation(double degrees) =>
      LottieValue._(this, LottieProperty.rotation, [degrees]);
  LottieValue rotateBy(double degrees) => LottieValue._(
    this,
    LottieProperty.rotation,
    [degrees],
    LottieOperation.add,
  );
  LottieValue positionXY(double x, double y) =>
      LottieValue._(this, LottieProperty.position, [x, y]);
  LottieValue translateXY(double dx, double dy) => LottieValue._(
    this,
    LottieProperty.position,
    [dx, dy],
    LottieOperation.add,
  );

  /// Scale factors, where 1 is 100%.
  LottieValue scaleXY(double x, double y) =>
      LottieValue._(this, LottieProperty.scale, [x, y]);
  LottieValue scaleBy(double factor) => LottieValue._(
    this,
    LottieProperty.scale,
    [factor, factor],
    LottieOperation.multiply,
  );
  LottieValue rgbKeyframes(List<LottieKeyframe<int>> keys) =>
      LottieValue._keys(this, LottieProperty.color, keys, (v) => [_rgb(v)]);
  LottieValue opacityKeyframes(List<LottieKeyframe<double>> keys) =>
      LottieValue._keys(this, LottieProperty.opacity, keys, (v) => [v]);
  LottieValue rotationKeyframes(List<LottieKeyframe<double>> keys) =>
      LottieValue._keys(this, LottieProperty.rotation, keys, (v) => [v]);
  LottieValue strokeWidthKeyframes(List<LottieKeyframe<double>> keys) =>
      LottieValue._keys(this, LottieProperty.strokeWidth, keys, (v) => [v]);
  LottieValue positionXYKeyframes(
    List<LottieKeyframe<(double, double)>> keys,
  ) => LottieValue._keys(
    this,
    LottieProperty.position,
    keys,
    (v) => [v.$1, v.$2],
  );
  LottieValue scaleXYKeyframes(List<LottieKeyframe<(double, double)>> keys) =>
      LottieValue._keys(this, LottieProperty.scale, keys, (v) => [v.$1, v.$2]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LottieTarget &&
          selector == other.selector &&
          original == other.original &&
          _equal(names, other.names);
  @override
  int get hashCode => Object.hash(selector, original, Object.hashAll(names));
}

/// Immutable, isolate-safe property rule. Numbers are in public API units.
@immutable
final class LottieValue {
  LottieValue._(
    this.target,
    this.property,
    List<num> data, [
    this.operation = LottieOperation.replace,
    List<double> times = const [],
    List<bool> holds = const [],
  ]) : samples = List.unmodifiable(data),
       frames = times.isEmpty ? const [] : List.unmodifiable(times),
       hold = holds.isEmpty ? const [] : List.unmodifiable(holds) {
    if (target.original != null && property != LottieProperty.color) {
      throw ArgumentError('Original color selectors only replace solid colors');
    }
    final width = switch (property) {
      LottieProperty.position || LottieProperty.scale => 2,
      LottieProperty.gradient => data.length,
      _ => 1,
    };
    if (data.isEmpty ||
        times.length != holds.length ||
        data.length != width * (times.isEmpty ? 1 : times.length)) {
      throw ArgumentError('Invalid property sample count');
    }
    for (var i = 0; i < times.length; i++) {
      if (!times[i].isFinite || (i > 0 && times[i] <= times[i - 1])) {
        throw ArgumentError('Keyframes must increase');
      }
    }
    for (final n in data) {
      if (!n.isFinite || n.abs() > 3.4e36) {
        throw ArgumentError.value(n, 'sample');
      }
      if (property == LottieProperty.opacity && (n < 0 || n > 1) ||
          property == LottieProperty.strokeWidth && n < 0) {
        throw RangeError.value(n, property.name);
      }
      if (property == LottieProperty.color ||
          property == LottieProperty.gradient) {
        _rgb(n as int);
      }
    }
  }
  static LottieValue _keys<T>(
    LottieTarget target,
    LottieProperty property,
    List<LottieKeyframe<T>> keys,
    List<num> Function(T) encode,
  ) => LottieValue._(
    target,
    property,
    [for (final key in keys) ...encode(key.value)],
    LottieOperation.replace,
    [for (final key in keys) key.frame],
    [for (final key in keys) key.hold],
  );

  final LottieTarget target;
  final LottieProperty property;
  final LottieOperation operation;
  final List<num> samples;
  final List<double> frames;
  final List<bool> hold;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LottieValue &&
          target == other.target &&
          property == other.property &&
          operation == other.operation &&
          _equal(samples, other.samples) &&
          _equal(frames, other.frames) &&
          _equal(hold, other.hold);
  @override
  int get hashCode => Object.hash(
    target,
    property,
    operation,
    Object.hashAll(samples),
    Object.hashAll(frames),
    Object.hashAll(hold),
  );
}

/// Ordered overrides. Later replacements win, relative rules compose in order.
@immutable
final class FastLottieStyle {
  factory FastLottieStyle({
    String? themeId,
    Iterable<LottieValue> values = const [],
  }) {
    final rules = values.isEmpty
        ? const <LottieValue>[]
        : List<LottieValue>.unmodifiable(values);
    return rules.isEmpty && themeId == null
        ? empty
        : FastLottieStyle._(themeId, rules);
  }
  const FastLottieStyle._(this.themeId, this.values);
  static const empty = FastLottieStyle._(null, []);
  final String? themeId;
  final List<LottieValue> values;

  /// Slot color rules can use the existing paint bindings directly.
  bool get needsIndex =>
      values.isNotEmpty &&
      values.any(
        (v) =>
            v.target.selector != LottieSelector.slot ||
            v.property != LottieProperty.color,
      );

  /// Append the more specific rules and inherit any unspecified theme.
  FastLottieStyle merge(FastLottieStyle other) {
    if (this == empty) return other;
    if (other == empty) return this;
    return FastLottieStyle(
      themeId: other.themeId ?? themeId,
      values: [...values, ...other.values],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastLottieStyle &&
          themeId == other.themeId &&
          _equal(values, other.values);
  @override
  int get hashCode => values.isEmpty
      ? themeId.hashCode
      : Object.hash(themeId, Object.hashAll(values));

  /// Worker wire representation. The selected theme travels separately.
  @internal
  List<Object> toWire() => [
    for (final v in values)
      [
        v.target.selector.name,
        v.target.names,
        v.target.original,
        v.property.name,
        v.operation.name,
        v.samples,
        v.frames,
        v.hold,
      ],
  ];
  @internal
  factory FastLottieStyle.fromWire(List<dynamic> data) {
    final rules = <LottieValue>[];
    for (final row in data.cast<List<dynamic>>()) {
      final names = (row[1] as List).cast<String>();
      final target = switch (LottieSelector.values.byName(row[0] as String)) {
        LottieSelector.slot => LottieTarget.slot(names.single),
        LottieSelector.all => const LottieTarget.all(),
        LottieSelector.path => LottieTarget.path(names),
        LottieSelector.originalColor => LottieTarget.originalRgb(row[2] as int),
      };
      rules.add(
        LottieValue._(
          target,
          LottieProperty.values.byName(row[3] as String),
          (row[5] as List).cast<num>(),
          LottieOperation.values.byName(row[4] as String),
          (row[6] as List).cast<num>().map((v) => v.toDouble()).toList(),
          (row[7] as List).cast<bool>(),
        ),
      );
    }
    return FastLottieStyle(values: rules);
  }
}

/// One addressable property in the original animation.
typedef LottieBinding = ({
  List<String> path,
  LottieProperty property,
  String? slot,
  int? originalRgb,
});
