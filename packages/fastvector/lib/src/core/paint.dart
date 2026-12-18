import 'image.dart';
import 'primitives.dart';

enum FillRule2D { nonZero, evenOdd }

enum PathOp2D { union, difference, reverseDifference, intersect, xor }

enum BlendMode2D {
  srcOver,
  srcIn,
  dstOut,
  dstIn,
  modulate,
  xor,
  multiply,
  screen,
  overlay,
  darken,
  lighten,
  colorDodge,
  colorBurn,
  hardLight,
  softLight,
  difference,
  exclusion,
  hue,
  saturation,
  color,
  luminosity,
  plus,
  clear,
  src,
  dst,
  dstOver,
  srcOut,
  srcATop,
  dstATop,
}

enum VectorStyle { stroke, fill }

enum StrokeCap2D { butt, round, square }

enum StrokeJoin2D { miter, round, bevel }

enum TileMode2D { clamp, repeat, mirror, decal }

/// Straight-alpha ARGB color.
extension type const Color32(int argb) {
  const Color32.fromARGB(int a, int r, int g, int b)
    : this((a << 24) | (r << 16) | (g << 8) | b);
}

sealed class VectorColorFilter {
  const VectorColorFilter();
  const factory VectorColorFilter.mode(Color32 color, BlendMode2D mode) =
      VectorModeFilter;
  const factory VectorColorFilter.matrix(List<double> matrix) =
      VectorMatrixFilter;
}

final class VectorModeFilter extends VectorColorFilter {
  const VectorModeFilter(this.color, this.mode);

  final Color32 color;
  final BlendMode2D mode;
}

final class VectorMatrixFilter extends VectorColorFilter {
  const VectorMatrixFilter(this.matrix);

  final List<double> matrix;
}

/// Base class for paint shaders ([VectorGradient] and [VectorImageShader]).
sealed class VectorShader {
  VectorShader({this.transform});

  /// Optional affine transform mapping from shader space to local path space.
  final Affine2D? transform;

  /// Opaque backend-private shader cache slot (e.g. `ui.Shader` on Flutter).
  Object? backendCache;

  static void _checkTransform(Affine2D? transform) {
    if (transform == null) return;
    if (!transform.a.isFinite ||
        !transform.b.isFinite ||
        !transform.c.isFinite ||
        !transform.d.isFinite ||
        !transform.tx.isFinite ||
        !transform.ty.isFinite) {
      throw ArgumentError.value(transform, 'transform');
    }
  }
}

/// An immutable gradient in the same coordinate space as its path, optionally
/// transformed by [transform] (mapping from gradient space to local path space).
final class VectorGradient extends VectorShader {
  VectorGradient.linear(
    this.start,
    Offset2D this.end,
    List<Color32> colors,
    List<double> stops, {
    this.tileMode = TileMode2D.clamp,
    super.transform,
  }) : radius = null,
       focal = null,
       focalRadius = 0.0,
       colors = List.unmodifiable(colors),
       stops = _checkedStops(colors, stops) {
    _checkPoint(start);
    _checkPoint(end!);
    VectorShader._checkTransform(transform);
  }

  VectorGradient.radial(
    this.start,
    double this.radius,
    List<Color32> colors,
    List<double> stops, {
    this.tileMode = TileMode2D.clamp,
    this.focal,
    this.focalRadius = 0.0,
    super.transform,
  }) : end = null,
       colors = List.unmodifiable(colors),
       stops = _checkedStops(colors, stops) {
    _checkPoint(start);
    if (focal case final point?) _checkPoint(point);
    if (!radius!.isFinite || radius! <= 0) {
      throw ArgumentError.value(radius, 'radius');
    }
    if (!focalRadius.isFinite || focalRadius < 0) {
      throw ArgumentError.value(focalRadius, 'focalRadius');
    }
    VectorShader._checkTransform(transform);
  }

  static void _checkPoint(Offset2D point) {
    if (!point.dx.isFinite || !point.dy.isFinite) {
      throw ArgumentError.value(point, 'gradient point');
    }
  }

  static List<double> _checkedStops(List<Color32> colors, List<double> stops) {
    if (colors.length < 2 || colors.length != stops.length) {
      throw ArgumentError(
        'A gradient requires matching color and stop lists of length two or more',
      );
    }
    var previous = 0.0;
    for (final stop in stops) {
      if (!stop.isFinite || stop < previous || stop > 1) {
        throw ArgumentError.value(
          stop,
          'stops',
          'Expected nondecreasing stops between zero and one',
        );
      }
      previous = stop;
    }
    return List.unmodifiable(stops);
  }

  final Offset2D start;
  final Offset2D? end;
  final double? radius;
  final Offset2D? focal;
  final double focalRadius;
  final List<Color32> colors;
  final List<double> stops;
  final TileMode2D tileMode;
}

/// An immutable image/texture shader mapping [image] across a filled or stroked
/// shape with independent X/Y [TileMode2D], optional [transform] (image space
/// to local path space), and [filterQuality].
final class VectorImageShader extends VectorShader {
  VectorImageShader(
    this.image, {
    this.tileX = TileMode2D.clamp,
    this.tileY = TileMode2D.clamp,
    this.filterQuality = FilterQuality2D.low,
    super.transform,
  }) {
    VectorShader._checkTransform(transform);
  }

  final VectorImage image;
  final TileMode2D tileX;
  final TileMode2D tileY;
  final FilterQuality2D filterQuality;
}

/// Reusable drawing state. Backends consume its current values synchronously.
final class VectorPaint {
  /// Snapshots this paint's current state for deferred drawing.
  VectorPaint copy() => VectorPaint()
    ..blendMode = blendMode
    ..colorFilter = colorFilter
    ..color = color
    ..isAntiAlias = isAntiAlias
    ..style = style
    ..strokeCap = strokeCap
    ..strokeJoin = strokeJoin
    ..strokeMiterLimit = strokeMiterLimit
    ..strokeWidth = strokeWidth
    ..filterQuality = filterQuality
    ..shader = shader;

  int _revision = 0;
  int _structuralRevision = 0;

  /// Changes whenever a property changes, allowing adapters to reuse paint.
  int get revision => _revision;

  /// Changes only when a non-color property changes (allows single-property
  /// color updates on GPU backends without re-syncing all paint attributes).
  int get structuralRevision => _structuralRevision;

  /// Opaque backend-private paint cache slot (eliminates per-draw `Expando`
  /// weak-table lookups on hot vector rendering paths).
  Object? backendCache;

  BlendMode2D _blendMode = BlendMode2D.srcOver;
  BlendMode2D get blendMode => _blendMode;
  set blendMode(BlendMode2D value) {
    if (value == _blendMode) return;
    _blendMode = value;
    _revision++;
    _structuralRevision++;
  }

  VectorColorFilter? _colorFilter;
  VectorColorFilter? get colorFilter => _colorFilter;
  set colorFilter(VectorColorFilter? value) {
    if (value == _colorFilter) return;
    _colorFilter = switch (value) {
      VectorMatrixFilter(:final matrix) => VectorMatrixFilter(
        _copyMatrix(matrix),
      ),
      final filter => filter,
    };
    _revision++;
    _structuralRevision++;
  }

  static List<double> _copyMatrix(List<double> matrix) {
    if (matrix.length != 20 || matrix.any((v) => !v.isFinite)) {
      throw ArgumentError.value(
        matrix,
        'matrix',
        'Expected 20 finite coefficients',
      );
    }
    return List.unmodifiable(matrix);
  }

  Color32 _color = const Color32(0xff000000);
  Color32 get color => _color;
  set color(Color32 value) {
    if (value == _color) return;
    _color = value;
    _revision++;
  }

  bool _isAntiAlias = true;
  bool get isAntiAlias => _isAntiAlias;
  set isAntiAlias(bool value) {
    if (value == _isAntiAlias) return;
    _isAntiAlias = value;
    _revision++;
    _structuralRevision++;
  }

  VectorStyle _style = VectorStyle.fill;
  VectorStyle get style => _style;
  set style(VectorStyle value) {
    if (value == _style) return;
    _style = value;
    _revision++;
    _structuralRevision++;
  }

  StrokeCap2D _strokeCap = StrokeCap2D.butt;
  StrokeCap2D get strokeCap => _strokeCap;
  set strokeCap(StrokeCap2D value) {
    if (value == _strokeCap) return;
    _strokeCap = value;
    _revision++;
    _structuralRevision++;
  }

  StrokeJoin2D _strokeJoin = StrokeJoin2D.miter;
  StrokeJoin2D get strokeJoin => _strokeJoin;
  set strokeJoin(StrokeJoin2D value) {
    if (value == _strokeJoin) return;
    _strokeJoin = value;
    _revision++;
    _structuralRevision++;
  }

  double _strokeMiterLimit = 4;
  double get strokeMiterLimit => _strokeMiterLimit;
  set strokeMiterLimit(double value) {
    if (value == _strokeMiterLimit) return;
    _strokeMiterLimit = value;
    _revision++;
    _structuralRevision++;
  }

  double _strokeWidth = 0;
  double get strokeWidth => _strokeWidth;
  set strokeWidth(double value) {
    if (value == _strokeWidth) return;
    _strokeWidth = value;
    _revision++;
    _structuralRevision++;
  }

  FilterQuality2D _filterQuality = FilterQuality2D.low;
  FilterQuality2D get filterQuality => _filterQuality;
  set filterQuality(FilterQuality2D value) {
    if (value == _filterQuality) return;
    _filterQuality = value;
    _revision++;
    _structuralRevision++;
  }

  VectorShader? _shader;
  VectorShader? get shader => _shader;
  set shader(VectorShader? value) {
    if (value == _shader) return;
    _shader = value;
    _revision++;
    _structuralRevision++;
  }
}
