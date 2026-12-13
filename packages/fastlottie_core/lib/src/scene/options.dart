import 'package:meta/meta.dart';

/// A feature outside fastlottie's supported subset, with its JSON location.
///
/// {@category User Guide}
/// {@category Supported Features}
class UnsupportedLottieException extends FormatException {
  UnsupportedLottieException(this.jsonPath, String feature)
    : super('$feature at $jsonPath');
  final String jsonPath;
}

/// Controls how the compiler handles optional data outside its supported subset.
enum FastLottieCompliance {
  /// Reports unsupported fields and effects as [UnsupportedLottieException]s.
  strict,

  /// Accepts extra document metadata and skips unsupported optional effects,
  /// recording a warning for each omission. Invalid animation data still fails.
  lenient,
}

/// A field or effect that was ignored while compiling in lenient mode.
@immutable
final class FastLottieWarning {
  const FastLottieWarning(this.jsonPath, this.message);

  /// Location in the source Lottie document.
  final String jsonPath;

  /// What the compiler omitted.
  final String message;

  @override
  String toString() => '$message at $jsonPath';
}

/// Animation selection, color overrides and compilation controls.
///
/// {@category User Guide}
@immutable
class FastLottieOptions {
  const FastLottieOptions({
    this.animationId,
    this.themeId,
    this.colors,
    this.useSimd = true,
    this.compliance = FastLottieCompliance.strict,
  });

  /// Selects a dotLottie animation by its exact manifest ID.
  ///
  /// Defaults to the manifest selection or the first animation. Ignored for
  /// JSON and TGS inputs. Unknown IDs throw [ArgumentError] during decoding.
  final String? animationId;

  /// Selects a declared dotLottie v2 theme, overriding initialTheme.
  /// Ignored for plain JSON and TGS.
  final String? themeId;

  /// Application colors take precedence over theme and document colors.
  final FastLottieColors? colors;

  /// Returns equivalent options with [colors] overriding named color slots.
  FastLottieOptions withColors(FastLottieColors colors) =>
      withStyle(themeId: themeId, colors: colors);

  /// Replaces both style inputs, keeping the animation and compiler settings.
  FastLottieOptions withStyle({String? themeId, FastLottieColors? colors}) =>
      FastLottieOptions(
        animationId: animationId,
        themeId: themeId,
        colors: colors,
        useSimd: useSimd,
        compliance: compliance,
      );

  /// Whether to use supported SIMD optimizations.
  final bool useSimd;

  /// How to handle unsupported optional data during compilation.
  final FastLottieCompliance compliance;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastLottieOptions &&
          other.runtimeType == runtimeType &&
          other.animationId == animationId &&
          other.themeId == themeId &&
          other.colors == colors &&
          other.useSimd == useSimd &&
          other.compliance == compliance;

  @override
  int get hashCode => Object.hash(
    runtimeType,
    animationId,
    themeId,
    colors,
    useSimd,
    compliance,
  );
}

/// An immutable snapshot of slot IDs and opaque sRGB values (0xRRGGBB).
@immutable
final class FastLottieColors {
  FastLottieColors(Map<String, int> colors)
    : values = Map.unmodifiable(colors) {
    for (final entry in values.entries) {
      if (entry.key.isEmpty) throw ArgumentError('Empty color slot ID');
      RangeError.checkValueInInterval(entry.value, 0, 0xffffff, entry.key);
    }
  }

  /// Overrides keyed by the exact Lottie property sid.
  final Map<String, int> values;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FastLottieColors &&
          values.length == other.values.length &&
          values.entries.every((e) => other.values[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((e) => Object.hash(e.key, e.value)),
  );
}
