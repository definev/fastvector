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

/// Compile-time controls. SIMD is opt-out.
///
/// {@category User Guide}
@immutable
class FastLottieOptions {
  const FastLottieOptions({
    this.animationId,
    this.useSimd = true,
    this.compliance = FastLottieCompliance.strict,
  });

  /// Selects a dotLottie animation by its exact manifest ID.
  ///
  /// Defaults to the manifest selection or the first animation. Ignored for
  /// JSON and TGS inputs. Unknown IDs throw [ArgumentError] during decoding.
  final String? animationId;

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
          other.useSimd == useSimd &&
          other.compliance == compliance;

  @override
  int get hashCode =>
      Object.hash(runtimeType, animationId, useSimd, compliance);
}
