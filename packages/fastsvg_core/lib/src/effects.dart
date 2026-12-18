import 'dart:math' as math;

import 'package:fastvector/fastvector.dart';

import 'scene.dart';
import 'value_parsers.dart';

enum SvgMaskType { luminance, alpha }

/// Compiled `<mask>` resource definition.
final class SvgMaskDef {
  const SvgMaskDef({
    required this.units,
    required this.contentUnits,
    required this.maskType,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.children,
  });

  final SvgUnits units;
  final SvgUnits contentUnits;
  final SvgMaskType maskType;
  final double x;
  final double y;
  final double width;
  final double height;
  final List<SvgNode> children;

  Rect2D resolveBounds(Rect2D? targetBBox) {
    if (units == SvgUnits.userSpaceOnUse) {
      return Rect2D.fromLTWH(x, y, width, height);
    }
    final b = targetBBox ?? Rect2D.zero;
    return Rect2D.fromLTWH(
      b.left + x * b.width,
      b.top + y * b.height,
      width * b.width,
      height * b.height,
    );
  }
}

enum SvgMarkerUnits { strokeWidth, userSpaceOnUse }

enum SvgMarkerOrientMode { angle, auto, autoStartReverse }

/// Compiled `<marker>` resource definition.
final class SvgMarkerDef {
  const SvgMarkerDef({
    required this.refX,
    required this.refY,
    required this.markerWidth,
    required this.markerHeight,
    required this.viewBox,
    required this.preserveAspectRatio,
    required this.units,
    required this.orientMode,
    required this.orientAngleDegrees,
    required this.overflowVisible,
    required this.children,
  });

  final double refX;
  final double refY;
  final double markerWidth;
  final double markerHeight;
  final Rect2D? viewBox;
  final SvgPreserveAspectRatio preserveAspectRatio;
  final SvgMarkerUnits units;
  final SvgMarkerOrientMode orientMode;
  final double orientAngleDegrees;
  final bool overflowVisible;
  final List<SvgNode> children;
}

/// Ordered painting steps from SVG `paint-order`.
enum SvgPaintStep { fill, stroke, markers }

const defaultPaintOrder = <SvgPaintStep>[
  SvgPaintStep.fill,
  SvgPaintStep.stroke,
  SvgPaintStep.markers,
];

List<SvgPaintStep> parsePaintOrder(String? raw) {
  if (raw == null) return defaultPaintOrder;
  final s = raw.trim().toLowerCase();
  if (s.isEmpty || s == 'normal') return defaultPaintOrder;
  final order = <SvgPaintStep>[];
  var p = 0;
  final len = s.length;
  while (p < len) {
    while (p < len && s.codeUnitAt(p) <= 0x20) {
      p++;
    }
    if (p >= len) break;
    final start = p;
    while (p < len && s.codeUnitAt(p) > 0x20) {
      p++;
    }
    final step = switch (s.substring(start, p)) {
      'fill' => SvgPaintStep.fill,
      'stroke' => SvgPaintStep.stroke,
      'markers' => SvgPaintStep.markers,
      _ => null,
    };
    if (step != null && !order.contains(step)) order.add(step);
  }
  for (final step in defaultPaintOrder) {
    if (!order.contains(step)) order.add(step);
  }
  return List.unmodifiable(order);
}

BlendMode2D? parseMixBlendMode(String? raw) {
  if (raw == null) return null;
  return switch (raw.trim().toLowerCase()) {
    'normal' => BlendMode2D.srcOver,
    'multiply' => BlendMode2D.multiply,
    'screen' => BlendMode2D.screen,
    'overlay' => BlendMode2D.overlay,
    'darken' => BlendMode2D.darken,
    'lighten' => BlendMode2D.lighten,
    'color-dodge' => BlendMode2D.colorDodge,
    'color-burn' => BlendMode2D.colorBurn,
    'hard-light' => BlendMode2D.hardLight,
    'soft-light' => BlendMode2D.softLight,
    'difference' => BlendMode2D.difference,
    'exclusion' => BlendMode2D.exclusion,
    'hue' => BlendMode2D.hue,
    'saturation' => BlendMode2D.saturation,
    'color' => BlendMode2D.color,
    'luminosity' => BlendMode2D.luminosity,
    'plus-lighter' => BlendMode2D.plus,
    _ => null,
  };
}

enum FeCompositeOp { over, inOp, outOp, atop, xor, lighter }

/// Base type for compiled SVG `<filter>` primitives.
sealed class SvgFilterPrimitive {
  const SvgFilterPrimitive({this.result});

  final String? result;
}

final class FeGaussianBlur extends SvgFilterPrimitive {
  const FeGaussianBlur({
    required this.input,
    required this.stdDeviationX,
    required this.stdDeviationY,
    super.result,
  });

  final String? input;
  final double stdDeviationX;
  final double stdDeviationY;
}

final class FeOffset extends SvgFilterPrimitive {
  const FeOffset({
    required this.input,
    required this.dx,
    required this.dy,
    super.result,
  });

  final String? input;
  final double dx;
  final double dy;
}

final class FeFlood extends SvgFilterPrimitive {
  const FeFlood({
    required this.color,
    required this.opacity,
    this.isCurrentColor = false,
    this.tokenName,
    super.result,
  });

  final Color32 color;
  final double opacity;
  final bool isCurrentColor;
  final String? tokenName;
}

final class FeComposite extends SvgFilterPrimitive {
  const FeComposite({
    required this.input1,
    required this.input2,
    required this.operator,
    super.result,
  });

  final String? input1;
  final String? input2;
  final FeCompositeOp operator;
}

final class FeBlend extends SvgFilterPrimitive {
  const FeBlend({
    required this.input1,
    required this.input2,
    required this.mode,
    super.result,
  });

  final String? input1;
  final String? input2;
  final BlendMode2D mode;
}

final class FeMerge extends SvgFilterPrimitive {
  const FeMerge({required this.inputs, super.result});

  final List<String?> inputs;
}

final class FeColorMatrix extends SvgFilterPrimitive {
  const FeColorMatrix({
    required this.input,
    required this.matrix,
    super.result,
  });

  final String? input;

  /// 20-element color matrix with translation column already scaled to 0..255.
  final List<double> matrix;
}

final class FeDropShadow extends SvgFilterPrimitive {
  const FeDropShadow({
    required this.input,
    required this.dx,
    required this.dy,
    required this.stdDeviationX,
    required this.stdDeviationY,
    required this.color,
    required this.opacity,
    this.isCurrentColor = false,
    this.tokenName,
    super.result,
  });

  final String? input;
  final double dx;
  final double dy;
  final double stdDeviationX;
  final double stdDeviationY;
  final Color32 color;
  final double opacity;
  final bool isCurrentColor;
  final String? tokenName;
}

/// Compiled `<filter>` graph definition.
final class SvgFilterDef {
  const SvgFilterDef({
    required this.units,
    required this.primitiveUnits,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.primitives,
  });

  final SvgUnits units;
  final SvgUnits primitiveUnits;
  final double x;
  final double y;
  final double width;
  final double height;
  final List<SvgFilterPrimitive> primitives;

  Rect2D resolveRegion(Rect2D? targetBBox) {
    if (units == SvgUnits.userSpaceOnUse) {
      return Rect2D.fromLTWH(x, y, width, height);
    }
    final b = targetBBox ?? Rect2D.zero;
    return Rect2D.fromLTWH(
      b.left + x * b.width,
      b.top + y * b.height,
      width * b.width,
      height * b.height,
    );
  }
}

/// Builds a 20-element [VectorColorFilter.matrix] from `<feColorMatrix>`.
List<double>? buildSvgColorMatrix(String type, String? valuesRaw) {
  switch (type) {
    case 'luminanceToAlpha':
      return const [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0.2126,
        0.7152,
        0.0722,
        0,
        0,
      ];
    case 'saturate':
      final nums = valuesRaw == null
          ? const <double>[]
          : parseNumberList(valuesRaw);
      final s = nums.isEmpty ? 1.0 : nums[0];
      return [
        0.213 + 0.787 * s,
        0.715 - 0.715 * s,
        0.072 - 0.072 * s,
        0,
        0,
        0.213 - 0.213 * s,
        0.715 + 0.285 * s,
        0.072 - 0.072 * s,
        0,
        0,
        0.213 - 0.213 * s,
        0.715 - 0.715 * s,
        0.072 + 0.928 * s,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'hueRotate':
      final nums = valuesRaw == null
          ? const <double>[]
          : parseNumberList(valuesRaw);
      final rad = (nums.isEmpty ? 0.0 : nums[0]) * (math.pi / 180.0);
      final c = math.cos(rad), s = math.sin(rad);
      return [
        0.213 + 0.787 * c - 0.213 * s,
        0.715 - 0.715 * c - 0.715 * s,
        0.072 - 0.072 * c + 0.928 * s,
        0,
        0,
        0.213 - 0.213 * c + 0.143 * s,
        0.715 + 0.285 * c + 0.140 * s,
        0.072 - 0.072 * c - 0.283 * s,
        0,
        0,
        0.213 - 0.213 * c - 0.787 * s,
        0.715 - 0.715 * c + 0.715 * s,
        0.072 + 0.928 * c + 0.072 * s,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'matrix':
      if (valuesRaw == null) return null;
      final nums = parseNumberList(valuesRaw);
      if (nums.length != 20) return null;
      final out = List<double>.of(nums);
      // Scale SVG 0..1 offset column to 0..255 for VectorColorFilter.matrix.
      out[4] *= 255.0;
      out[9] *= 255.0;
      out[14] *= 255.0;
      out[19] *= 255.0;
      return out;
    default:
      return null;
  }
}

const _sourceAlphaColorFilter = VectorColorFilter.matrix([
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
]);

/// Synchronously executes an [SvgFilterDef] DAG on any [VectorCanvas] (both
/// CPU `SoftwareVectorCanvas` and GPU `FlutterVectorCanvas` with zero async
/// readback).
void executeSvgFilter(
  VectorCanvas canvas,
  SvgFilterDef filter,
  Rect2D filterRegion,
  Rect2D? targetBBox,
  Color32 currentColor,
  void Function() drawSourceGraphic, {
  void Function(VectorCanvas target, Affine2D targetCtm)? drawSourceGraphicOn,
  double deviceScale = 1.0,
  Map<String, Color32> tokens = const {},
  Map<String, Color32> defaultTokens = const {},
  bool needsSourceIsolation = true,
}) {
  if (filter.primitives.isEmpty || filterRegion.isEmpty) return;
  if (canvas is SoftwareVectorCanvas) {
    _SoftwareFilterDag(
      canvas,
      filter,
      filterRegion,
      targetBBox,
      currentColor,
      drawSourceGraphic,
      tokens,
      defaultTokens,
    ).run();
    return;
  }
  _FilterExecutor(
    canvas,
    filter,
    filterRegion,
    targetBBox,
    currentColor,
    drawSourceGraphic,
    tokens,
    defaultTokens,
    needsSourceIsolation: needsSourceIsolation,
    drawSourceGraphicOn: drawSourceGraphicOn,
    deviceScale: deviceScale,
  ).run();
}

// A result may shadow an earlier result, including in the same primitive
// which reads it. Only definitions strictly before the consumer are visible.
int? _precedingResult(List<int>? indices, int consumer) {
  if (indices == null) return null;
  var lo = 0, hi = indices.length;
  while (lo < hi) {
    final mid = (lo + hi) >>> 1;
    if (indices[mid] < consumer) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  return lo == 0 ? null : indices[lo - 1];
}

/// Linear-time O(P) memoized pixel-buffer DAG executor for CPU software
/// canvases: renders `SourceGraphic` AT MOST ONCE and evaluates each filter
/// primitive AT MOST ONCE into tight pooled surfaces (eliminating both 2-3x
/// redundant subtree redraws and exponential diamond-DAG DoS).
final class _SoftwareFilterDag {
  _SoftwareFilterDag(
    this.canvas,
    this.filter,
    this.filterRegion,
    Rect2D? targetBBox,
    this.currentColor,
    this.drawSourceGraphic,
    this.tokens,
    this.defaultTokens,
  ) : scaleX = filter.primitiveUnits == SvgUnits.objectBoundingBox
          ? (targetBBox?.width ?? 1.0)
          : 1.0,
      scaleY = filter.primitiveUnits == SvgUnits.objectBoundingBox
          ? (targetBBox?.height ?? 1.0)
          : 1.0 {
    for (var i = 0; i < filter.primitives.length; i++) {
      final res = filter.primitives[i].result;
      if (res != null && res.isNotEmpty) {
        (namedIndex[res] ??= <int>[]).add(i);
      }
    }
  }

  final SoftwareVectorCanvas canvas;
  final SvgFilterDef filter;
  final Rect2D filterRegion;
  final double scaleX;
  final double scaleY;
  final Color32 currentColor;
  final void Function() drawSourceGraphic;
  final Map<String, Color32> tokens;
  final Map<String, Color32> defaultTokens;
  final namedIndex = <String, List<int>>{};

  late final int _rx0, _ry0, _w, _h;
  PixelBufferSurface? _sourceGraphic;
  PixelBufferSurface? _sourceAlpha;
  late final List<PixelBufferSurface?> _primOut =
      List<PixelBufferSurface?>.filled(filter.primitives.length, null);
  final _owned = <PixelBufferSurface>[];

  PixelBufferSurface _alloc() {
    final s = canvas.acquireScratchSurface(_w, _h);
    _owned.add(s);
    return s;
  }

  PixelBufferSurface _clone(PixelBufferSurface src) {
    final dst = _alloc();
    dst.buffer.typedList.setRange(0, _w * _h, src.buffer.typedList);
    return dst;
  }

  Color32 _resolveColor(
    String? tokenName,
    bool isCurrentColor,
    Color32 fallback,
  ) {
    if (tokenName != null) {
      final tok = tokens[tokenName] ?? defaultTokens[tokenName];
      if (tok != null) return tok;
    }
    return isCurrentColor ? currentColor : fallback;
  }

  PixelBufferSurface _getSourceGraphic() {
    if (_sourceGraphic case final sg?) return sg;
    final sg = canvas.captureDeviceRegion(
      _rx0,
      _ry0,
      _rx0 + _w,
      _ry0 + _h,
      drawSourceGraphic,
    );
    _owned.add(sg);
    return _sourceGraphic = sg;
  }

  PixelBufferSurface _getSourceAlpha() {
    if (_sourceAlpha case final sa?) return sa;
    final sg = _getSourceGraphic();
    final sa = _alloc();
    final s = sg.buffer.typedList;
    final d = sa.buffer.typedList;
    final n = _w * _h;
    for (var i = 0; i < n; i++) {
      d[i] = s[i] & 0xFF000000;
    }
    return _sourceAlpha = sa;
  }

  PixelBufferSurface _resolveInput(String? ref, int currentIdx) {
    if (ref == null || ref.isEmpty) {
      return currentIdx <= 0 ? _getSourceGraphic() : _eval(currentIdx - 1);
    }
    if (ref == 'SourceGraphic') return _getSourceGraphic();
    if (ref == 'SourceAlpha') return _getSourceAlpha();
    final targetIdx = _precedingResult(namedIndex[ref], currentIdx);
    if (targetIdx != null) {
      return _eval(targetIdx);
    }
    return currentIdx > 0 ? _eval(currentIdx - 1) : _getSourceGraphic();
  }

  PixelBufferSurface _eval(int idx) {
    if (_primOut[idx] case final cached?) return cached;
    final prim = filter.primitives[idx];
    final m = canvas.currentTransform;
    final PixelBufferSurface out;

    switch (prim) {
      case FeFlood(
        :final color,
        :final opacity,
        :final isCurrentColor,
        :final tokenName,
      ):
        out = _alloc();
        final base = _resolveColor(tokenName, isCurrentColor, color);
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a > 0) {
          final r = (base.argb >>> 16) & 255;
          final g = (base.argb >>> 8) & 255;
          final b = base.argb & 255;
          final premul = a == 255
              ? (0xFF000000 | (r << 16) | (g << 8) | b)
              : ((a << 24) |
                    (((r * a + 127) ~/ 255) << 16) |
                    (((g * a + 127) ~/ 255) << 8) |
                    ((b * a + 127) ~/ 255));
          out.buffer.typedList.fillRange(0, _w * _h, premul);
        }

      case FeOffset(:final input, :final dx, :final dy):
        final src = _resolveInput(input, idx);
        final lx = dx * scaleX;
        final ly = dy * scaleY;
        final offX = (m.a * lx + m.c * ly).round();
        final offY = (m.b * lx + m.d * ly).round();
        if (offX == 0 && offY == 0) {
          out = src;
        } else {
          out = _alloc();
          _blitShifted(src, out, offX, offY);
        }

      case FeGaussianBlur(
        :final input,
        :final stdDeviationX,
        :final stdDeviationY,
      ):
        final src = _resolveInput(input, idx);
        final sx = math.max(0.0, stdDeviationX * scaleX);
        final sy = math.max(0.0, stdDeviationY * scaleY);
        if (sx == 0.0 && sy == 0.0) {
          out = src;
        } else {
          final ax = m.a * sx, bx = m.b * sx;
          final cy = m.c * sy, dy = m.d * sy;
          final devSx = math.sqrt(ax * ax + cy * cy);
          final devSy = math.sqrt(bx * bx + dy * dy);
          out = _clone(src);
          canvas.blurScratchSurface(out, devSx, devSy);
        }

      case FeColorMatrix(:final input, :final matrix):
        final src = _resolveInput(input, idx);
        out = _alloc();
        canvas.compositeSurfaces(
          out,
          0,
          0,
          src,
          0,
          0,
          _w,
          _h,
          colorFilter: VectorColorFilter.matrix(matrix),
        );

      case FeMerge(:final inputs):
        out = _alloc();
        for (final input in inputs) {
          final src = _resolveInput(input, idx);
          canvas.compositeSurfaces(out, 0, 0, src, 0, 0, _w, _h);
        }

      case FeBlend(:final input1, :final input2, :final mode):
        final s2 = _resolveInput(input2, idx);
        final s1 = _resolveInput(input1, idx);
        out = _clone(s2);
        canvas.compositeSurfaces(out, 0, 0, s1, 0, 0, _w, _h, mode: mode);

      case FeComposite(:final input1, :final input2, :final operator):
        final s1 = _resolveInput(input1, idx);
        final s2 = _resolveInput(input2, idx);
        switch (operator) {
          case FeCompositeOp.over:
            out = _clone(s2);
            canvas.compositeSurfaces(out, 0, 0, s1, 0, 0, _w, _h);
          case FeCompositeOp.outOp:
            out = _clone(s1);
            canvas.compositeSurfaces(
              out,
              0,
              0,
              s2,
              0,
              0,
              _w,
              _h,
              mode: BlendMode2D.dstOut,
            );
          case FeCompositeOp.inOp ||
              FeCompositeOp.atop ||
              FeCompositeOp.xor ||
              FeCompositeOp.lighter:
            final mode = switch (operator) {
              FeCompositeOp.inOp => BlendMode2D.srcIn,
              FeCompositeOp.atop => BlendMode2D.srcATop,
              FeCompositeOp.xor => BlendMode2D.xor,
              FeCompositeOp.lighter => BlendMode2D.plus,
              _ => BlendMode2D.srcOver,
            };
            out = _clone(s2);
            canvas.compositeSurfaces(out, 0, 0, s1, 0, 0, _w, _h, mode: mode);
        }

      case FeDropShadow(
        :final input,
        :final dx,
        :final dy,
        :final stdDeviationX,
        :final stdDeviationY,
        :final color,
        :final opacity,
        :final isCurrentColor,
        :final tokenName,
      ):
        final src = _resolveInput(input, idx);
        final base = _resolveColor(tokenName, isCurrentColor, color);
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a <= 0) {
          out = src;
        } else {
          final floodColor = Color32((a << 24) | (base.argb & 0x00FFFFFF));
          final lx = dx * scaleX;
          final ly = dy * scaleY;
          final offX = (m.a * lx + m.c * ly).round();
          final offY = (m.b * lx + m.d * ly).round();
          final sx = math.max(0.0, stdDeviationX * scaleX);
          final sy = math.max(0.0, stdDeviationY * scaleY);
          // Extract alpha-only shifted shadow so blur hits 1-channel fast path!
          final shadow = _alloc();
          _blitAlphaShifted(src, shadow, offX, offY);
          if (sx > 0 || sy > 0) {
            final ax = m.a * sx, bx = m.b * sx;
            final cy = m.c * sy, dyy = m.d * sy;
            canvas.blurScratchSurface(
              shadow,
              math.sqrt(ax * ax + cy * cy),
              math.sqrt(bx * bx + dyy * dyy),
            );
          }
          out = _alloc();
          canvas.compositeSurfaces(
            out,
            0,
            0,
            shadow,
            0,
            0,
            _w,
            _h,
            colorFilter: VectorColorFilter.mode(floodColor, BlendMode2D.srcIn),
          );
          canvas.compositeSurfaces(out, 0, 0, src, 0, 0, _w, _h);
        }
    }

    return _primOut[idx] = out;
  }

  void _blitShifted(
    PixelBufferSurface src,
    PixelBufferSurface dst,
    int offX,
    int offY,
  ) {
    final xStart = math.max(0, offX);
    final xEnd = math.min(_w, _w + offX);
    final yStart = math.max(0, offY);
    final yEnd = math.min(_h, _h + offY);
    if (xStart >= xEnd || yStart >= yEnd) return;
    final s = src.buffer.typedList;
    final d = dst.buffer.typedList;
    final copyW = xEnd - xStart;
    final srcX = xStart - offX;
    for (var y = yStart; y < yEnd; y++) {
      final dOff = y * _w + xStart;
      final sOff = (y - offY) * _w + srcX;
      d.setRange(dOff, dOff + copyW, s, sOff);
    }
  }

  void _blitAlphaShifted(
    PixelBufferSurface src,
    PixelBufferSurface dst,
    int offX,
    int offY,
  ) {
    final xStart = math.max(0, offX);
    final xEnd = math.min(_w, _w + offX);
    final yStart = math.max(0, offY);
    final yEnd = math.min(_h, _h + offY);
    if (xStart >= xEnd || yStart >= yEnd) return;
    final s = src.buffer.typedList;
    final d = dst.buffer.typedList;
    final srcX = xStart - offX;
    for (var y = yStart; y < yEnd; y++) {
      final dRow = y * _w + xStart;
      final sRow = (y - offY) * _w + srcX;
      final count = xEnd - xStart;
      for (var x = 0; x < count; x++) {
        d[dRow + x] = s[sRow + x] & 0xFF000000;
      }
    }
  }

  void run() {
    final (rx0, ry0, rx1, ry1) = canvas.mapBoundsToDevice(filterRegion);
    if (rx1 <= rx0 || ry1 <= ry0) return;
    _rx0 = rx0;
    _ry0 = ry0;
    _w = rx1 - rx0;
    _h = ry1 - ry0;
    try {
      final result = _eval(filter.primitives.length - 1);
      canvas.compositeScratchSurface(result, rx0, ry0);
    } finally {
      for (var i = _owned.length - 1; i >= 0; i--) {
        canvas.releaseScratchSurface(_owned[i]);
      }
      _owned.clear();
    }
  }
}

final class _FilterExecutor {
  _FilterExecutor(
    this.canvas,
    this.filter,
    this.filterRegion,
    Rect2D? targetBBox,
    this.currentColor,
    this.drawSourceGraphic,
    this.tokens,
    this.defaultTokens, {
    required this.needsSourceIsolation,
    this.drawSourceGraphicOn,
    double deviceScale = 1.0,
  }) : scaleX = filter.primitiveUnits == SvgUnits.objectBoundingBox
           ? (targetBBox?.width ?? 1.0)
           : 1.0,
       scaleY = filter.primitiveUnits == SvgUnits.objectBoundingBox
           ? (targetBBox?.height ?? 1.0)
           : 1.0,
       _deviceScale = deviceScale.isFinite && deviceScale > 0
           ? deviceScale
           : 1.0 {
    for (var i = 0; i < filter.primitives.length; i++) {
      final res = filter.primitives[i].result;
      if (res != null && res.isNotEmpty) {
        (namedIndex[res] ??= <int>[]).add(i);
      }
    }
    _analyzeDag();
  }

  final VectorCanvas canvas;
  final SvgFilterDef filter;
  final Rect2D filterRegion;
  final double scaleX;
  final double scaleY;
  final Color32 currentColor;
  final void Function() drawSourceGraphic;
  final void Function(VectorCanvas target, Affine2D targetCtm)?
  drawSourceGraphicOn;
  final double _deviceScale;
  final Map<String, Color32> tokens;
  final Map<String, Color32> defaultTokens;
  final bool needsSourceIsolation;
  final namedIndex = <String, List<int>>{};
  late final List<int> _refCounts;
  bool _useMemo = false;
  final _memo = <int, VectorImage>{};
  int _evalCount = 0;
  static const int _maxEvaluations = 64;

  void _analyzeDag() {
    final n = filter.primitives.length;
    _refCounts = List<int>.filled(n, 0);
    final costs = List<int>.filled(n, 1);

    int costForRef(String? ref, int consumerIdx) {
      final target = _resolveInputIndex(ref, consumerIdx);
      if (target == null) return 0;
      _refCounts[target]++;
      return costs[target];
    }

    for (var i = 0; i < n; i++) {
      final p = filter.primitives[i];
      var c = 1;
      switch (p) {
        case FeFlood():
          break;
        case FeOffset(:final input):
        case FeGaussianBlur(:final input):
        case FeColorMatrix(:final input):
        case FeDropShadow(:final input):
          c += costForRef(input, i);
        case FeBlend(:final input1, :final input2):
        case FeComposite(:final input1, :final input2):
          c += costForRef(input1, i);
          c += costForRef(input2, i);
        case FeMerge(:final inputs):
          for (final inp in inputs) {
            c += costForRef(inp, i);
          }
      }
      costs[i] = c > _maxEvaluations + 1 ? _maxEvaluations + 1 : c;
    }
    _useMemo = n > 0 && costs[n - 1] > _maxEvaluations;
  }

  Color32 _resolveColor(
    String? tokenName,
    bool isCurrentColor,
    Color32 fallback,
  ) {
    if (tokenName != null) {
      final tok = tokens[tokenName] ?? defaultTokens[tokenName];
      if (tok != null) return tok;
    }
    return isCurrentColor ? currentColor : fallback;
  }

  void run() {
    canvas.save();
    try {
      canvas.clipRect(filterRegion);
      _emitPrimitive(
        canvas,
        filter.primitives.length - 1,
        filterRegion,
        isolateSource: true,
      );
    } finally {
      canvas.restore();
    }
  }

  void _emitSourceGraphic(
    VectorCanvas target,
    Rect2D activeBounds,
    bool isolateSource,
  ) {
    void invoke() {
      if (identical(target, canvas)) {
        drawSourceGraphic();
      } else {
        drawSourceGraphicOn!(target, _memoTransform);
      }
    }

    if (!isolateSource || !needsSourceIsolation) {
      invoke();
      return;
    }
    // SVG Filter Effects: SourceGraphic is an isolated transparency group so
    // descendant mix-blend-mode never blends against the backdrop or earlier
    // filter inputs (such as drop shadows in feDropShadow / feMerge).
    target.saveLayer(activeBounds, VectorPaint());
    try {
      invoke();
    } finally {
      target.restore();
    }
  }

  void _emitSourceAlpha(VectorCanvas target, Rect2D activeBounds) {
    target.saveLayer(
      activeBounds,
      VectorPaint()..colorFilter = _sourceAlphaColorFilter,
    );
    try {
      if (identical(target, canvas)) {
        drawSourceGraphic();
      } else {
        drawSourceGraphicOn!(target, _memoTransform);
      }
    } finally {
      target.restore();
    }
  }

  Affine2D get _memoTransform {
    final sx = _memoWidth / filterRegion.width;
    final sy = _memoHeight / filterRegion.height;
    return Affine2D(
      sx,
      0.0,
      0.0,
      sy,
      -filterRegion.left * sx,
      -filterRegion.top * sy,
    );
  }

  int get _memoWidth =>
      (filterRegion.width * _deviceScale).ceil().clamp(1, 2048);
  int get _memoHeight =>
      (filterRegion.height * _deviceScale).ceil().clamp(1, 2048);

  void _emitInput(
    VectorCanvas target,
    String? ref,
    int currentIdx,
    Rect2D activeBounds, {
    required bool isolateSource,
  }) {
    if (ref == null || ref.isEmpty) {
      if (currentIdx <= 0) {
        _emitSourceGraphic(target, activeBounds, isolateSource);
      } else {
        _emitPrimitive(
          target,
          currentIdx - 1,
          activeBounds,
          isolateSource: isolateSource,
        );
      }
      return;
    }
    if (ref == 'SourceGraphic') {
      _emitSourceGraphic(target, activeBounds, isolateSource);
      return;
    }
    if (ref == 'SourceAlpha') {
      _emitSourceAlpha(target, activeBounds);
      return;
    }
    final targetIdx = _precedingResult(namedIndex[ref], currentIdx);
    if (targetIdx != null) {
      _emitPrimitive(
        target,
        targetIdx,
        activeBounds,
        isolateSource: isolateSource,
      );
    } else if (currentIdx > 0) {
      _emitPrimitive(
        target,
        currentIdx - 1,
        activeBounds,
        isolateSource: isolateSource,
      );
    } else {
      _emitSourceGraphic(target, activeBounds, isolateSource);
    }
  }

  void _emitPrimitive(
    VectorCanvas target,
    int idx,
    Rect2D activeBounds, {
    required bool isolateSource,
  }) {
    if (_useMemo &&
        _refCounts[idx] >= 2 &&
        drawSourceGraphicOn != null &&
        filterRegion.width > 0 &&
        filterRegion.height > 0) {
      var img = _memo[idx];
      if (img == null) {
        img = canvas.renderOffscreenImage(_memoWidth, _memoHeight, (off) {
          off.transform(_memoTransform);
          _emitPrimitiveBody(off, idx, filterRegion, isolateSource: true);
        });
        if (img != null) {
          _memo[idx] = img;
        }
      }
      if (img != null) {
        target.drawImageRect(
          img,
          Rect2D.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          filterRegion,
          VectorPaint(),
        );
        return;
      }
    }
    if (++_evalCount > _maxEvaluations) return;
    _emitPrimitiveBody(target, idx, activeBounds, isolateSource: isolateSource);
  }

  void _emitPrimitiveBody(
    VectorCanvas target,
    int idx,
    Rect2D activeBounds, {
    required bool isolateSource,
  }) {
    final prim = filter.primitives[idx];
    switch (prim) {
      case FeFlood(
        :final color,
        :final opacity,
        :final isCurrentColor,
        :final tokenName,
      ):
        final base = _resolveColor(tokenName, isCurrentColor, color);
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a > 0) {
          target.drawRect(
            filterRegion,
            VectorPaint()
              ..color = Color32((a << 24) | (base.argb & 0x00FFFFFF)),
          );
        }

      case FeOffset(:final input, :final dx, :final dy):
        final sx = dx * scaleX;
        final sy = dy * scaleY;
        target.save();
        try {
          target.translate(sx, sy);
          _emitInput(
            target,
            input,
            idx,
            activeBounds.shift(Offset2D(-sx, -sy)),
            isolateSource: isolateSource,
          );
        } finally {
          target.restore();
        }

      case FeGaussianBlur(
        :final input,
        :final stdDeviationX,
        :final stdDeviationY,
      ):
        final sx = math.max(0.0, stdDeviationX * scaleX);
        final sy = math.max(0.0, stdDeviationY * scaleY);
        if (sx == 0.0 && sy == 0.0) {
          _emitInput(
            target,
            input,
            idx,
            activeBounds,
            isolateSource: isolateSource,
          );
          return;
        }
        final halo = math.max(sx, sy) * 3.0;
        final expanded = activeBounds.inflate(halo);
        target.saveBlurLayer(expanded, sx, sy);
        try {
          _emitInput(target, input, idx, expanded, isolateSource: false);
        } finally {
          target.restore();
        }

      case FeColorMatrix(:final input, :final matrix):
        target.saveLayer(
          activeBounds,
          VectorPaint()..colorFilter = VectorColorFilter.matrix(matrix),
        );
        try {
          _emitInput(target, input, idx, activeBounds, isolateSource: false);
        } finally {
          target.restore();
        }

      case FeMerge(:final inputs):
        for (final input in inputs) {
          _emitInput(target, input, idx, activeBounds, isolateSource: true);
        }

      case FeBlend(:final input1, :final input2, :final mode):
        target.saveLayer(activeBounds, VectorPaint());
        try {
          _emitInput(target, input2, idx, activeBounds, isolateSource: false);
          target.saveLayer(activeBounds, VectorPaint()..blendMode = mode);
          try {
            _emitInput(target, input1, idx, activeBounds, isolateSource: false);
          } finally {
            target.restore();
          }
        } finally {
          target.restore();
        }

      case FeComposite(:final input1, :final input2, :final operator):
        switch (operator) {
          case FeCompositeOp.over:
            _emitInput(target, input2, idx, activeBounds, isolateSource: true);
            _emitInput(target, input1, idx, activeBounds, isolateSource: true);
          case FeCompositeOp.outOp:
            target.saveLayer(activeBounds, VectorPaint());
            try {
              _emitInput(
                target,
                input1,
                idx,
                activeBounds,
                isolateSource: false,
              );
              target.saveLayer(
                activeBounds,
                VectorPaint()..blendMode = BlendMode2D.dstOut,
              );
              try {
                _emitInput(
                  target,
                  input2,
                  idx,
                  activeBounds,
                  isolateSource: false,
                );
              } finally {
                target.restore();
              }
            } finally {
              target.restore();
            }
          case FeCompositeOp.inOp:
            // Fast path: classic SVG/Figma drop-shadow / color-tint pattern
            // `feComposite(in: FeFlood(color), in2: input2, operator: in)`
            // collapses 2-4 nested offscreen GPU saveLayers into ONE saveLayer!
            if (_tryEmitFloodInComposite(
              target,
              input1,
              input2,
              idx,
              activeBounds,
            )) {
              return;
            }
            target.saveLayer(activeBounds, VectorPaint());
            try {
              _emitInput(
                target,
                input2,
                idx,
                activeBounds,
                isolateSource: false,
              );
              target.saveLayer(
                activeBounds,
                VectorPaint()..blendMode = BlendMode2D.srcIn,
              );
              try {
                _emitInput(
                  target,
                  input1,
                  idx,
                  activeBounds,
                  isolateSource: false,
                );
              } finally {
                target.restore();
              }
            } finally {
              target.restore();
            }
          case FeCompositeOp.atop || FeCompositeOp.xor || FeCompositeOp.lighter:
            final mode = switch (operator) {
              FeCompositeOp.atop => BlendMode2D.srcATop,
              FeCompositeOp.xor => BlendMode2D.xor,
              FeCompositeOp.lighter => BlendMode2D.plus,
              _ => BlendMode2D.srcOver,
            };
            target.saveLayer(activeBounds, VectorPaint());
            try {
              _emitInput(
                target,
                input2,
                idx,
                activeBounds,
                isolateSource: false,
              );
              target.saveLayer(activeBounds, VectorPaint()..blendMode = mode);
              try {
                _emitInput(
                  target,
                  input1,
                  idx,
                  activeBounds,
                  isolateSource: false,
                );
              } finally {
                target.restore();
              }
            } finally {
              target.restore();
            }
        }

      case FeDropShadow(
        :final input,
        :final dx,
        :final dy,
        :final stdDeviationX,
        :final stdDeviationY,
        :final color,
        :final opacity,
        :final isCurrentColor,
        :final tokenName,
      ):
        final sx = math.max(0.0, stdDeviationX * scaleX);
        final sy = math.max(0.0, stdDeviationY * scaleY);
        final offX = dx * scaleX;
        final offY = dy * scaleY;
        final base = _resolveColor(tokenName, isCurrentColor, color);
        final a = (((base.argb >>> 24) * opacity).round()).clamp(0, 255);
        if (a > 0) {
          final floodColor = Color32((a << 24) | (base.argb & 0x00FFFFFF));
          final colorFilter = VectorColorFilter.mode(
            floodColor,
            BlendMode2D.srcIn,
          );
          target.save();
          try {
            target.translate(offX, offY);
            final shadowBounds = activeBounds
                .shift(Offset2D(-offX, -offY))
                .inflate(math.max(sx, sy) * 3.0);
            if (sx > 0 || sy > 0) {
              // Single-pass combined blur + colorFilter saveLayer (eliminates
              // an extra offscreen GPU render target per drop shadow).
              target.saveBlurLayer(
                shadowBounds,
                sx,
                sy,
                colorFilter: colorFilter,
              );
              try {
                _emitInput(
                  target,
                  input,
                  idx,
                  shadowBounds,
                  isolateSource: false,
                );
              } finally {
                target.restore();
              }
            } else {
              target.saveLayer(
                shadowBounds,
                VectorPaint()..colorFilter = colorFilter,
              );
              try {
                _emitInput(
                  target,
                  input,
                  idx,
                  shadowBounds,
                  isolateSource: false,
                );
              } finally {
                target.restore();
              }
            }
          } finally {
            target.restore();
          }
        }
        _emitInput(target, input, idx, activeBounds, isolateSource: true);
    }
  }

  /// Resolves [ref] to a preceding primitive index, or `null` for keywords /
  /// implicit `SourceGraphic`.
  int? _resolveInputIndex(String? ref, int currentIdx) {
    if (ref == null || ref.isEmpty) {
      return currentIdx > 0 ? currentIdx - 1 : null;
    }
    if (ref == 'SourceGraphic' || ref == 'SourceAlpha') return null;
    return _precedingResult(namedIndex[ref], currentIdx) ??
        (currentIdx > 0 ? currentIdx - 1 : null);
  }

  /// Collapses `feComposite(in: FeFlood, in2: [offset(blur(src))], op: in)`
  /// into a single `saveBlurLayer(colorFilter: mode(flood, srcIn))` or single
  /// `saveLayer(colorFilter: mode(flood, srcIn))`.
  bool _tryEmitFloodInComposite(
    VectorCanvas target,
    String? input1,
    String? input2,
    int currentIdx,
    Rect2D activeBounds,
  ) {
    final floodIdx = _resolveInputIndex(input1, currentIdx);
    if (floodIdx == null) return false;
    final floodPrim = filter.primitives[floodIdx];
    if (floodPrim is! FeFlood) return false;

    final base = _resolveColor(
      floodPrim.tokenName,
      floodPrim.isCurrentColor,
      floodPrim.color,
    );
    final a = (((base.argb >>> 24) * floodPrim.opacity).round()).clamp(0, 255);
    if (a == 0) return true;
    final floodColor = Color32((a << 24) | (base.argb & 0x00FFFFFF));
    final colorFilter = VectorColorFilter.mode(floodColor, BlendMode2D.srcIn);

    // Unwrap optional FeOffset + FeGaussianBlur chain on input2.
    var offX = 0.0;
    var offY = 0.0;
    var blurX = 0.0;
    var blurY = 0.0;
    var curRef = input2;
    var curIdx = currentIdx;
    var unwrapped = true;
    while (unwrapped) {
      unwrapped = false;
      final nextIdx = _resolveInputIndex(curRef, curIdx);
      if (nextIdx == null) break;
      final p = filter.primitives[nextIdx];
      if (p is FeOffset) {
        offX += p.dx * scaleX;
        offY += p.dy * scaleY;
        curRef = p.input;
        curIdx = nextIdx;
        unwrapped = true;
      } else if (p is FeGaussianBlur && blurX == 0.0 && blurY == 0.0) {
        blurX = math.max(0.0, p.stdDeviationX * scaleX);
        blurY = math.max(0.0, p.stdDeviationY * scaleY);
        curRef = p.input;
        curIdx = nextIdx;
        unwrapped = true;
      }
    }

    // Because `srcIn` with floodColor uses ONLY the destination alpha channel,
    // `SourceAlpha` and `SourceGraphic` produce identical alpha masks (avoiding
    // an extra saveLayer for SourceAlpha!).
    final effectiveRef = curRef == 'SourceAlpha' ? 'SourceGraphic' : curRef;
    final hasOff = offX != 0.0 || offY != 0.0;
    final halo = math.max(blurX, blurY) * 3.0;
    final layerBounds =
        (hasOff ? activeBounds.shift(Offset2D(-offX, -offY)) : activeBounds)
            .inflate(halo);

    if (hasOff) {
      target.save();
      target.translate(offX, offY);
    }
    try {
      if (blurX > 0.0 || blurY > 0.0) {
        target.saveBlurLayer(
          layerBounds,
          blurX,
          blurY,
          colorFilter: colorFilter,
        );
      } else {
        target.saveLayer(layerBounds, VectorPaint()..colorFilter = colorFilter);
      }
      try {
        _emitInput(
          target,
          effectiveRef,
          curIdx,
          layerBounds,
          isolateSource: false,
        );
      } finally {
        target.restore();
      }
    } finally {
      if (hasOff) target.restore();
    }
    return true;
  }
}
