import 'package:fastvector/fastvector.dart';

/// Semantic layer role used by [FastSvgPalette] (inspired by Apple SF Symbols
/// Monochrome / Hierarchical / Palette rendering modes).
enum SvgSemanticRole { primary, secondary, tertiary }

/// Rendering mode for [FastSvgPalette].
enum FastSvgPaletteMode { monochrome, hierarchical, palette }

/// SF-Symbols-inspired semantic color palette applied at draw time without
/// reparsing the SVG or rebuilding cached paths.
final class FastSvgPalette {
  /// Recolors every painted vector shape to [color], preserving per-shape
  /// opacity and alpha.
  const FastSvgPalette.monochrome(Color32 color)
    : mode = FastSvgPaletteMode.monochrome,
      primary = color,
      secondary = null,
      tertiary = null,
      secondaryOpacity = 1.0,
      tertiaryOpacity = 1.0;

  /// Automatically derives a visual hierarchy from [primary] by scaling
  /// `secondary` and `tertiary` roles (or layer order when `data-role` is not
  /// explicitly authored).
  const FastSvgPalette.hierarchical(
    this.primary, {
    this.secondaryOpacity = 0.55,
    this.tertiaryOpacity = 0.28,
  }) : mode = FastSvgPaletteMode.hierarchical,
       secondary = null,
       tertiary = null;

  /// Explicitly maps semantic roles (`primary`, `secondary`, `tertiary`) to
  /// independent colors.
  const FastSvgPalette.palette({
    required this.primary,
    this.secondary,
    this.tertiary,
  }) : mode = FastSvgPaletteMode.palette,
       secondaryOpacity = 1.0,
       tertiaryOpacity = 1.0;

  final FastSvgPaletteMode mode;
  final Color32 primary;
  final Color32? secondary;
  final Color32? tertiary;
  final double secondaryOpacity;
  final double tertiaryOpacity;

  /// Resolves the effective straight-alpha color for a painted element given
  /// its [role] and fallback [layerRank] (0 = first layer, 1 = second, 2+ =
  /// third), preserving [baseAlpha] (0..255).
  Color32 resolve(SvgSemanticRole? role, int layerRank, int baseAlpha) {
    final effectiveRole =
        role ??
        switch (layerRank) {
          0 => SvgSemanticRole.primary,
          1 => SvgSemanticRole.secondary,
          _ => SvgSemanticRole.tertiary,
        };

    switch (mode) {
      case FastSvgPaletteMode.monochrome:
        final a = ((primary.argb >>> 24) * baseAlpha + 127) ~/ 255;
        return Color32((a << 24) | (primary.argb & 0x00FFFFFF));

      case FastSvgPaletteMode.hierarchical:
        final factor = switch (effectiveRole) {
          SvgSemanticRole.primary => 1.0,
          SvgSemanticRole.secondary => secondaryOpacity,
          SvgSemanticRole.tertiary => tertiaryOpacity,
        };
        final pa = (primary.argb >>> 24) * factor;
        final a = ((pa * baseAlpha) / 255.0).round().clamp(0, 255);
        return Color32((a << 24) | (primary.argb & 0x00FFFFFF));

      case FastSvgPaletteMode.palette:
        final chosen = switch (effectiveRole) {
          SvgSemanticRole.primary => primary,
          SvgSemanticRole.secondary => secondary ?? primary,
          SvgSemanticRole.tertiary => tertiary ?? secondary ?? primary,
        };
        final a = ((chosen.argb >>> 24) * baseAlpha + 127) ~/ 255;
        return Color32((a << 24) | (chosen.argb & 0x00FFFFFF));
    }
  }

  @override
  bool operator ==(Object other) =>
      other is FastSvgPalette &&
      mode == other.mode &&
      primary == other.primary &&
      secondary == other.secondary &&
      tertiary == other.tertiary &&
      secondaryOpacity == other.secondaryOpacity &&
      tertiaryOpacity == other.tertiaryOpacity;

  @override
  int get hashCode => Object.hash(
    mode,
    primary,
    secondary,
    tertiary,
    secondaryOpacity,
    tertiaryOpacity,
  );
}

/// Per-node runtime styling override matched by `#id` or `.class` at draw time.
///
/// Any `null` field inherits the compiled SVG value. Applying overrides never
/// reparses XML or rebuilds backend path geometry.
final class FastSvgNodeOverride {
  const FastSvgNodeOverride({
    this.fill,
    this.stroke,
    this.strokeWidth,
    this.strokeWidthScale,
    this.opacity,
    this.visible,
    this.transform,
  });

  /// Replaces the node's fill paint with a solid color (use `Color32(0)` for
  /// transparent).
  final Color32? fill;

  /// Replaces the node's stroke paint with a solid color.
  final Color32? stroke;

  /// Replaces the node's stroke width in SVG user units.
  final double? strokeWidth;

  /// Multiplies the node's stroke width (stacks with `context.strokeWidthScale`).
  final double? strokeWidthScale;

  /// Multiplies the node's opacity (`0.0..1.0`).
  final double? opacity;

  /// Overrides element visibility (`false` hides the node and its subtree).
  final bool? visible;

  /// Extra local transform concatenated onto the node's compiled transform.
  final Affine2D? transform;

  /// Merges [higher] precedence override fields over `this`.
  FastSvgNodeOverride merge(FastSvgNodeOverride higher) => FastSvgNodeOverride(
    fill: higher.fill ?? fill,
    stroke: higher.stroke ?? stroke,
    strokeWidth: higher.strokeWidth ?? strokeWidth,
    strokeWidthScale: higher.strokeWidthScale ?? strokeWidthScale,
    opacity: higher.opacity ?? opacity,
    visible: higher.visible ?? visible,
    transform: switch ((transform, higher.transform)) {
      (null, null) => null,
      (final a?, null) => a,
      (null, final b?) => b,
      (final a?, final b?) => a * b,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is FastSvgNodeOverride &&
      fill == other.fill &&
      stroke == other.stroke &&
      strokeWidth == other.strokeWidth &&
      strokeWidthScale == other.strokeWidthScale &&
      opacity == other.opacity &&
      visible == other.visible &&
      transform == other.transform;

  @override
  int get hashCode => Object.hash(
    fill,
    stroke,
    strokeWidth,
    strokeWidthScale,
    opacity,
    visible,
    transform,
  );
}

/// Parses `data-role="primary|secondary|tertiary"` or matching class names.
SvgSemanticRole? resolveSemanticRole(String? dataRole, List<String> classes) {
  if (dataRole != null) {
    final r = _parseRoleToken(dataRole.trim().toLowerCase());
    if (r != null) return r;
  }
  for (final cls in classes) {
    final r = _parseRoleToken(cls.toLowerCase());
    if (r != null) return r;
  }
  return null;
}

SvgSemanticRole? _parseRoleToken(String s) => switch (s) {
  'primary' || 'svg-primary' || 'role-primary' => SvgSemanticRole.primary,
  'secondary' ||
  'svg-secondary' ||
  'role-secondary' => SvgSemanticRole.secondary,
  'tertiary' || 'svg-tertiary' || 'role-tertiary' => SvgSemanticRole.tertiary,
  _ => null,
};
