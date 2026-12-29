import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fastvector/fastvector.dart';

import 'css_parser.dart';
import 'value_parsers.dart';

/// Host/ancestor trigger condition extracted from a CSS selector prefix outside
/// the root `<svg>` (for example `[data-gesture="play"] .vi-icon-ai .part`).
final class CssHostCondition {
  const CssHostCondition({
    this.attributes = const {},
    this.classes = const [],
    this.id,
  });

  /// Required host attributes (`name -> expectedValue`, `null` = presence).
  final Map<String, String?> attributes;

  /// Required host CSS classes.
  final List<String> classes;

  /// Optional required host `id`.
  final String? id;

  bool matches({
    required bool triggerActive,
    Map<String, String>? hostAttributes,
    Set<String>? hostClasses,
  }) {
    if (hostAttributes != null || hostClasses != null) {
      if (attributes.isNotEmpty) {
        if (hostAttributes == null) return false;
        for (final entry in attributes.entries) {
          if (!hostAttributes.containsKey(entry.key)) return false;
          if (entry.value != null && hostAttributes[entry.key] != entry.value) {
            return false;
          }
        }
      }
      if (classes.isNotEmpty) {
        if (hostClasses == null) return false;
        for (final cls in classes) {
          if (!hostClasses.contains(cls)) return false;
        }
      }
      return true;
    }
    return triggerActive;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CssHostCondition) return false;
    if (id != other.id ||
        classes.length != other.classes.length ||
        attributes.length != other.attributes.length) {
      return false;
    }
    for (var i = 0; i < classes.length; i++) {
      if (classes[i] != other.classes[i]) return false;
    }
    for (final entry in attributes.entries) {
      if (!other.attributes.containsKey(entry.key) ||
          other.attributes[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    Object.hashAll(classes),
    Object.hashAllUnordered(
      attributes.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// CSS `animation-direction` values.
enum CssAnimationDirection { normal, reverse, alternate, alternateReverse }

/// CSS `animation-fill-mode` values.
enum CssAnimationFillMode { none, forwards, backwards, both }

/// CSS `steps(...)` jump modes.
enum CssStepJump { jumpStart, jumpEnd, jumpNone, jumpBoth }

/// CSS easing function (`linear`, `cubic-bezier(...)`, `steps(...)`).
sealed class CssEasing {
  const CssEasing();

  static const linear = CssLinearEasing();
  static const ease = CssCubicBezierEasing(0.25, 0.1, 0.25, 1.0);
  static const easeIn = CssCubicBezierEasing(0.42, 0.0, 1.0, 1.0);
  static const easeOut = CssCubicBezierEasing(0.0, 0.0, 0.58, 1.0);
  static const easeInOut = CssCubicBezierEasing(0.42, 0.0, 0.58, 1.0);
  static const stepStart = CssStepsEasing(1, CssStepJump.jumpStart);
  static const stepEnd = CssStepsEasing(1, CssStepJump.jumpEnd);

  /// Evaluates easing progress for input [t] in `[0, 1]`.
  double transform(double t);
}

final class CssLinearEasing extends CssEasing {
  const CssLinearEasing();

  @override
  double transform(double t) => t;
}

final class CssCubicBezierEasing extends CssEasing {
  const CssCubicBezierEasing(this.x1, this.y1, this.x2, this.y2);

  final double x1;
  final double y1;
  final double x2;
  final double y2;

  @override
  double transform(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    if (x1 == y1 && x2 == y2) return t;

    // Cubic polynomial coefficients for x(u) = ((ax*u + bx)*u + cx)*u.
    final cx = 3.0 * x1;
    final bx = 3.0 * (x2 - x1) - cx;
    final ax = 1.0 - cx - bx;

    final cy = 3.0 * y1;
    final by = 3.0 * (y2 - y1) - cy;
    final ay = 1.0 - cy - by;

    // Bracketed Newton-Raphson for x(u) = t.
    var lo = 0.0;
    var hi = 1.0;
    var u = t;
    for (var i = 0; i < 12; i++) {
      final x = ((ax * u + bx) * u + cx) * u - t;
      if (x.abs() < 1e-6) break;
      if (x < 0.0) {
        lo = u;
      } else {
        hi = u;
      }
      final dx = (3.0 * ax * u + 2.0 * bx) * u + cx;
      if (dx.abs() > 1e-6) {
        final next = u - x / dx;
        if (next > lo && next < hi) {
          u = next;
          continue;
        }
      }
      u = 0.5 * (lo + hi);
    }
    return ((ay * u + by) * u + cy) * u;
  }

  @override
  bool operator ==(Object other) =>
      other is CssCubicBezierEasing &&
      x1 == other.x1 &&
      y1 == other.y1 &&
      x2 == other.x2 &&
      y2 == other.y2;

  @override
  int get hashCode => Object.hash(x1, y1, x2, y2);
}

final class CssStepsEasing extends CssEasing {
  const CssStepsEasing(this.count, this.jump);

  final int count;
  final CssStepJump jump;

  @override
  double transform(double t) {
    if (count <= 0) return t;
    var currentStep = (t * count).floor();
    if (jump == CssStepJump.jumpStart || jump == CssStepJump.jumpBoth) {
      currentStep += 1;
    }
    var jumps = count;
    if (jump == CssStepJump.jumpNone) {
      jumps = math.max(1, count - 1);
    } else if (jump == CssStepJump.jumpBoth) {
      jumps = count + 1;
    }
    if (t >= 1.0) return 1.0;
    if (t <= 0.0) {
      return jump == CssStepJump.jumpStart || jump == CssStepJump.jumpBoth
          ? 1.0 / jumps
          : 0.0;
    }
    return (currentStep / jumps).clamp(0.0, 1.0);
  }

  @override
  bool operator ==(Object other) =>
      other is CssStepsEasing && count == other.count && jump == other.jump;

  @override
  int get hashCode => Object.hash(count, jump);
}

/// Parses a CSS timing function (`linear`, `ease*`, `cubic-bezier(...)`,
/// `steps(...)`, or `var(--token, fallback)`).
CssEasing? parseCssEasing(
  String? raw, {
  Map<String, String> customProps = const {},
}) {
  if (raw == null) return null;
  var s = raw.trim();
  if (s.isEmpty) return null;

  // Resolve var(--token[, fallback]) once or iteratively.
  for (var depth = 0; depth < 4; depth++) {
    final v = parseCssVarRef(s);
    if (v == null) break;
    final resolved = customProps[v.name] ?? v.fallback;
    if (resolved == null) return null;
    s = resolved.trim();
    if (s.isEmpty) return null;
  }

  final lower = s.toLowerCase();
  switch (lower) {
    case 'linear':
      return CssEasing.linear;
    case 'ease':
      return CssEasing.ease;
    case 'ease-in':
      return CssEasing.easeIn;
    case 'ease-out':
      return CssEasing.easeOut;
    case 'ease-in-out':
      return CssEasing.easeInOut;
    case 'step-start':
      return CssEasing.stepStart;
    case 'step-end':
      return CssEasing.stepEnd;
  }

  if (lower.startsWith('cubic-bezier(') && lower.endsWith(')')) {
    final inner = s.substring(13, s.length - 1);
    final nums = parseNumberList(inner);
    if (nums.length != 4) return null;
    final x1 = nums[0];
    final y1 = nums[1];
    final x2 = nums[2];
    final y2 = nums[3];
    if (x1 < 0.0 || x1 > 1.0 || x2 < 0.0 || x2 > 1.0) return null;
    return CssCubicBezierEasing(x1, y1, x2, y2);
  }

  if (lower.startsWith('steps(') && lower.endsWith(')')) {
    final inner = s.substring(6, s.length - 1);
    final parts = inner.split(',');
    if (parts.isEmpty || parts.length > 2) return null;
    final count = int.tryParse(parts[0].trim());
    if (count == null || count < 1) return null;
    var jump = CssStepJump.jumpEnd;
    if (parts.length == 2) {
      switch (parts[1].trim().toLowerCase()) {
        case 'start' || 'jump-start':
          jump = CssStepJump.jumpStart;
        case 'end' || 'jump-end':
          jump = CssStepJump.jumpEnd;
        case 'jump-none':
          if (count < 2) return null;
          jump = CssStepJump.jumpNone;
        case 'jump-both':
          jump = CssStepJump.jumpBoth;
        default:
          return null;
      }
    }
    return CssStepsEasing(count, jump);
  }

  return null;
}

/// Parses a CSS time value (`550ms`, `0.5s`, `-200ms`) into milliseconds.
double? parseCssTimeMs(String? raw) {
  if (raw == null) return null;
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return null;
  if (s.endsWith('ms')) {
    final v = double.tryParse(s.substring(0, s.length - 2).trim());
    return (v != null && v.isFinite) ? v : null;
  }
  if (s.endsWith('s')) {
    final v = double.tryParse(s.substring(0, s.length - 1).trim());
    return (v != null && v.isFinite) ? v * 1000.0 : null;
  }
  return null;
}

/// Parses a CSS angle (`90deg`, `0.25turn`, `1.57rad`, `100grad`, `0`) into
/// radians.
double? parseCssAngleRad(String? raw) {
  if (raw == null) return null;
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return null;
  if (s == '0' || s == '+0' || s == '-0') return 0.0;
  if (s.endsWith('deg')) {
    final v = double.tryParse(s.substring(0, s.length - 3).trim());
    return (v != null && v.isFinite) ? v * (math.pi / 180.0) : null;
  }
  if (s.endsWith('rad')) {
    final v = double.tryParse(s.substring(0, s.length - 3).trim());
    return (v != null && v.isFinite) ? v : null;
  }
  if (s.endsWith('grad')) {
    final v = double.tryParse(s.substring(0, s.length - 4).trim());
    return (v != null && v.isFinite) ? v * (math.pi / 200.0) : null;
  }
  if (s.endsWith('turn')) {
    final v = double.tryParse(s.substring(0, s.length - 4).trim());
    return (v != null && v.isFinite) ? v * (2.0 * math.pi) : null;
  }
  return null;
}

/// A CSS length value that may be absolute (in user units) or percentage of a
/// reference dimension.
final class CssLengthValue {
  const CssLengthValue(this.value, {this.isPercent = false});

  static const zero = CssLengthValue(0.0);

  final double value;
  final bool isPercent;

  double resolve(double reference) =>
      isPercent ? (value / 100.0) * reference : value;

  @override
  bool operator ==(Object other) =>
      other is CssLengthValue &&
      value == other.value &&
      isPercent == other.isPercent;

  @override
  int get hashCode => Object.hash(value, isPercent);
}

CssLengthValue? parseCssLengthValue(String? raw, {double fontSize = 16.0}) {
  if (raw == null) return null;
  final s = raw.trim().toLowerCase();
  if (s.isEmpty) return null;
  if (s.endsWith('%')) {
    final v = double.tryParse(s.substring(0, s.length - 1).trim());
    return (v != null && v.isFinite)
        ? CssLengthValue(v, isPercent: true)
        : null;
  }
  final resolved = parseSvgLength(s, reference: 100.0, fontSize: fontSize);
  if (resolved == null || !resolved.isFinite) return null;
  return CssLengthValue(resolved);
}

/// Structured 2D CSS transform function for smooth function-matched
/// interpolation.
enum CssTransformOpType { translate, scale, rotate, skewX, skewY, matrix }

final class CssTransformOp {
  const CssTransformOp(
    this.type, {
    this.a = 0.0,
    this.b = 0.0,
    this.c = 0.0,
    this.d = 0.0,
    this.e = 0.0,
    this.f = 0.0,
    this.aPercent = false,
    this.bPercent = false,
  });

  final CssTransformOpType type;
  final double a;
  final double b;
  final double c;
  final double d;
  final double e;
  final double f;
  final bool aPercent;
  final bool bPercent;

  CssTransformOp identityLike() => switch (type) {
    CssTransformOpType.translate => CssTransformOp(
      CssTransformOpType.translate,
      aPercent: aPercent,
      bPercent: bPercent,
    ),
    CssTransformOpType.scale => const CssTransformOp(
      CssTransformOpType.scale,
      a: 1.0,
      b: 1.0,
    ),
    CssTransformOpType.rotate => const CssTransformOp(
      CssTransformOpType.rotate,
    ),
    CssTransformOpType.skewX => const CssTransformOp(CssTransformOpType.skewX),
    CssTransformOpType.skewY => const CssTransformOp(CssTransformOpType.skewY),
    CssTransformOpType.matrix => const CssTransformOp(
      CssTransformOpType.matrix,
      a: 1.0,
      d: 1.0,
    ),
  };

  Affine2D toAffine(double refW, double refH) {
    switch (type) {
      case CssTransformOpType.translate:
        final tx = aPercent ? (a / 100.0) * refW : a;
        final ty = bPercent ? (b / 100.0) * refH : b;
        return Affine2D(1.0, 0.0, 0.0, 1.0, tx, ty);
      case CssTransformOpType.scale:
        return Affine2D(a, 0.0, 0.0, b, 0.0, 0.0);
      case CssTransformOpType.rotate:
        final cosA = math.cos(a);
        final sinA = math.sin(a);
        return Affine2D(cosA, sinA, -sinA, cosA, 0.0, 0.0);
      case CssTransformOpType.skewX:
        return Affine2D(1.0, 0.0, math.tan(a), 1.0, 0.0, 0.0);
      case CssTransformOpType.skewY:
        return Affine2D(1.0, math.tan(a), 0.0, 1.0, 0.0, 0.0);
      case CssTransformOpType.matrix:
        return Affine2D(a, b, c, d, e, f);
    }
  }
}

/// Parses a CSS `transform` property into a list of structured ops (`none` ->
/// empty list).
List<CssTransformOp>? parseCssTransformOps(
  String? raw, {
  double fontSize = 16.0,
}) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.toLowerCase() == 'none') return const [];

  final ops = <CssTransformOp>[];
  var p = 0;
  final len = s.length;
  while (p < len) {
    while (p < len && (s.codeUnitAt(p) <= 0x20 || s.codeUnitAt(p) == 0x2C)) {
      p++;
    }
    if (p >= len) break;
    final nameStart = p;
    while (p < len && s.codeUnitAt(p) != 0x28 && s.codeUnitAt(p) > 0x20) {
      p++;
    }
    final name = s.substring(nameStart, p).toLowerCase();
    while (p < len && s.codeUnitAt(p) <= 0x20) {
      p++;
    }
    if (p >= len || s.codeUnitAt(p) != 0x28) return null;
    final close = s.indexOf(')', p + 1);
    if (close < 0) return null;
    final inner = s.substring(p + 1, close).trim();
    p = close + 1;

    final args = _splitCssArgs(inner);
    switch (name) {
      case 'translate':
        if (args.isEmpty || args.length > 2) return null;
        final x = parseCssLengthValue(args[0], fontSize: fontSize);
        final y = args.length == 2
            ? parseCssLengthValue(args[1], fontSize: fontSize)
            : CssLengthValue.zero;
        if (x == null || y == null) return null;
        ops.add(
          CssTransformOp(
            CssTransformOpType.translate,
            a: x.value,
            b: y.value,
            aPercent: x.isPercent,
            bPercent: y.isPercent,
          ),
        );
      case 'translatex':
        if (args.length != 1) return null;
        final x = parseCssLengthValue(args[0], fontSize: fontSize);
        if (x == null) return null;
        ops.add(
          CssTransformOp(
            CssTransformOpType.translate,
            a: x.value,
            aPercent: x.isPercent,
          ),
        );
      case 'translatey':
        if (args.length != 1) return null;
        final y = parseCssLengthValue(args[0], fontSize: fontSize);
        if (y == null) return null;
        ops.add(
          CssTransformOp(
            CssTransformOpType.translate,
            b: y.value,
            bPercent: y.isPercent,
          ),
        );
      case 'scale':
        if (args.isEmpty || args.length > 2) return null;
        final sx = _parseScaleComponent(args[0]);
        final sy = args.length == 2 ? _parseScaleComponent(args[1]) : sx;
        if (sx == null || sy == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.scale, a: sx, b: sy));
      case 'scalex':
        if (args.length != 1) return null;
        final sx = _parseScaleComponent(args[0]);
        if (sx == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.scale, a: sx, b: 1.0));
      case 'scaley':
        if (args.length != 1) return null;
        final sy = _parseScaleComponent(args[0]);
        if (sy == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.scale, a: 1.0, b: sy));
      case 'rotate':
        if (args.length == 1) {
          final rad = parseCssAngleRad(args[0]);
          if (rad == null) return null;
          ops.add(CssTransformOp(CssTransformOpType.rotate, a: rad));
        } else if (args.length == 3) {
          final rad = parseCssAngleRad(args[0]);
          final cx = double.tryParse(args[1]);
          final cy = double.tryParse(args[2]);
          if (rad == null || cx == null || cy == null) return null;
          ops.add(CssTransformOp(CssTransformOpType.translate, a: cx, b: cy));
          ops.add(CssTransformOp(CssTransformOpType.rotate, a: rad));
          ops.add(CssTransformOp(CssTransformOpType.translate, a: -cx, b: -cy));
        } else {
          return null;
        }
      case 'skewx':
        if (args.length != 1) return null;
        final rad = parseCssAngleRad(args[0]);
        if (rad == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.skewX, a: rad));
      case 'skewy':
        if (args.length != 1) return null;
        final rad = parseCssAngleRad(args[0]);
        if (rad == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.skewY, a: rad));
      case 'skew':
        if (args.isEmpty || args.length > 2) return null;
        final ax = parseCssAngleRad(args[0]);
        final ay = args.length == 2 ? parseCssAngleRad(args[1]) : 0.0;
        if (ax == null || ay == null) return null;
        ops.add(CssTransformOp(CssTransformOpType.skewX, a: ax));
        if (ay != 0.0) {
          ops.add(CssTransformOp(CssTransformOpType.skewY, a: ay));
        }
      case 'matrix':
        final nums = parseNumberList(inner);
        if (nums.length != 6) return null;
        ops.add(
          CssTransformOp(
            CssTransformOpType.matrix,
            a: nums[0],
            b: nums[1],
            c: nums[2],
            d: nums[3],
            e: nums[4],
            f: nums[5],
          ),
        );
      default:
        return null;
    }
  }
  return ops;
}

double? _parseScaleComponent(String raw) {
  final s = raw.trim();
  if (s.endsWith('%')) {
    final v = double.tryParse(s.substring(0, s.length - 1).trim());
    return (v != null && v.isFinite) ? v / 100.0 : null;
  }
  final v = double.tryParse(s);
  return (v != null && v.isFinite) ? v : null;
}

/// Parses individual CSS `translate` property (`none`, `tx`, `tx ty`).
(CssLengthValue, CssLengthValue)? parseCssTranslateProperty(
  String? raw, {
  double fontSize = 16.0,
}) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.toLowerCase() == 'none') {
    return (CssLengthValue.zero, CssLengthValue.zero);
  }
  final parts = _splitWsTokens(s);
  if (parts.isEmpty || parts.length > 3) return null;
  final x = parseCssLengthValue(parts[0], fontSize: fontSize);
  final y = parts.length >= 2
      ? parseCssLengthValue(parts[1], fontSize: fontSize)
      : CssLengthValue.zero;
  if (x == null || y == null) return null;
  return (x, y);
}

/// Parses individual CSS `scale` property (`none`, `s`, `sx sy`).
(double, double)? parseCssScaleProperty(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.toLowerCase() == 'none') return (1.0, 1.0);
  final parts = _splitWsTokens(s);
  if (parts.isEmpty || parts.length > 3) return null;
  final sx = _parseScaleComponent(parts[0]);
  final sy = parts.length >= 2 ? _parseScaleComponent(parts[1]) : sx;
  if (sx == null || sy == null) return null;
  return (sx, sy);
}

/// Parses individual CSS `rotate` property (`none`, `90deg`, `0.25turn`).
double? parseCssRotateProperty(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;
  if (s.toLowerCase() == 'none') return 0.0;
  return parseCssAngleRad(s);
}

/// Parsed CSS `clip-path: inset(top right bottom left)`.
final class CssClipInset {
  const CssClipInset(this.top, this.right, this.bottom, this.left);

  static const zero = CssClipInset(
    CssLengthValue.zero,
    CssLengthValue.zero,
    CssLengthValue.zero,
    CssLengthValue.zero,
  );

  final CssLengthValue top;
  final CssLengthValue right;
  final CssLengthValue bottom;
  final CssLengthValue left;

  Rect2D resolveRect(Rect2D box) {
    final t = top.resolve(box.height);
    final r = right.resolve(box.width);
    final b = bottom.resolve(box.height);
    final l = left.resolve(box.width);
    final leftX = box.left + l;
    final topY = box.top + t;
    final rightX = box.right - r;
    final bottomY = box.bottom - b;
    if (rightX <= leftX || bottomY <= topY) return Rect2D.zero;
    return Rect2D.fromLTRB(leftX, topY, rightX, bottomY);
  }
}

/// Parses `clip-path: inset(...)` (ignoring optional `round ...` radii for now).
CssClipInset? parseCssClipInset(String? raw, {double fontSize = 16.0}) {
  if (raw == null) return null;
  final s = raw.trim();
  final lower = s.toLowerCase();
  if (lower == 'none') return CssClipInset.zero;
  if (!lower.startsWith('inset(') || !lower.endsWith(')')) return null;
  var inner = s.substring(6, s.length - 1).trim();
  final roundIdx = inner.toLowerCase().indexOf('round');
  if (roundIdx >= 0) {
    inner = inner.substring(0, roundIdx).trim();
  }
  final parts = _splitWsTokens(inner);
  if (parts.isEmpty || parts.length > 4) return null;
  final vals = <CssLengthValue>[];
  for (final part in parts) {
    final len = parseCssLengthValue(part, fontSize: fontSize);
    if (len == null) return null;
    vals.add(len);
  }
  return switch (vals.length) {
    1 => CssClipInset(vals[0], vals[0], vals[0], vals[0]),
    2 => CssClipInset(vals[0], vals[1], vals[0], vals[1]),
    3 => CssClipInset(vals[0], vals[1], vals[2], vals[1]),
    _ => CssClipInset(vals[0], vals[1], vals[2], vals[3]),
  };
}

/// Parsed CSS animation specification attached to an element (before binding to
/// `@keyframes`).
final class CssAnimationSpec {
  const CssAnimationSpec({
    required this.name,
    this.durationMs = 0.0,
    this.delayMs = 0.0,
    this.easing = CssEasing.ease,
    this.iterationCount = 1.0,
    this.direction = CssAnimationDirection.normal,
    this.fillMode = CssAnimationFillMode.none,
    this.paused = false,
    this.hostCondition,
  });

  final String name;
  final double durationMs;
  final double delayMs;
  final CssEasing easing;
  final double iterationCount;
  final CssAnimationDirection direction;
  final CssAnimationFillMode fillMode;
  final bool paused;
  final CssHostCondition? hostCondition;
}

/// Parses CSS `animation` shorthand and `animation-*` longhands from a resolved
/// declaration map.
List<CssAnimationSpec> parseCssAnimationSpecs(
  Map<String, String> decls, {
  Map<String, String> customProps = const {},
  CssHostCondition? hostCondition,
}) {
  final hasShorthand = decls.containsKey('animation');
  final hasName = decls.containsKey('animation-name');
  if (!hasShorthand && !hasName) return const [];

  final specs = <CssAnimationSpec>[];
  if (hasShorthand) {
    final raw = decls['animation']!;
    if (raw.trim().toLowerCase() == 'none') return const [];
    for (final item in _splitTopLevelComma(raw)) {
      final parsed = _parseSingleAnimationShorthand(
        item,
        customProps: customProps,
        hostCondition: hostCondition,
      );
      if (parsed != null) specs.add(parsed);
    }
  }

  // Apply longhand overrides (or construct from longhands alone).
  final names = hasName
      ? _splitTopLevelComma(decls['animation-name']!)
      : specs.map((s) => s.name).toList();
  if (names.isEmpty) return const [];

  final durations = decls['animation-duration'] != null
      ? _splitTopLevelComma(decls['animation-duration']!)
      : null;
  final delays = decls['animation-delay'] != null
      ? _splitTopLevelComma(decls['animation-delay']!)
      : null;
  final easings = decls['animation-timing-function'] != null
      ? _splitTopLevelComma(decls['animation-timing-function']!)
      : null;
  final iterations = decls['animation-iteration-count'] != null
      ? _splitTopLevelComma(decls['animation-iteration-count']!)
      : null;
  final directions = decls['animation-direction'] != null
      ? _splitTopLevelComma(decls['animation-direction']!)
      : null;
  final fillModes = decls['animation-fill-mode'] != null
      ? _splitTopLevelComma(decls['animation-fill-mode']!)
      : null;
  final playStates = decls['animation-play-state'] != null
      ? _splitTopLevelComma(decls['animation-play-state']!)
      : null;

  final out = <CssAnimationSpec>[];
  for (var i = 0; i < names.length; i++) {
    final name = names[i].trim();
    if (name.isEmpty || name.toLowerCase() == 'none') continue;
    final base = i < specs.length ? specs[i] : CssAnimationSpec(name: name);

    final durationMs = durations != null && durations.isNotEmpty
        ? (parseCssTimeMs(durations[i % durations.length]) ?? base.durationMs)
        : base.durationMs;
    final delayMs = delays != null && delays.isNotEmpty
        ? (parseCssTimeMs(delays[i % delays.length]) ?? base.delayMs)
        : base.delayMs;
    final easing = easings != null && easings.isNotEmpty
        ? (parseCssEasing(
                easings[i % easings.length],
                customProps: customProps,
              ) ??
              base.easing)
        : base.easing;
    final iterCount = iterations != null && iterations.isNotEmpty
        ? (_parseIterationCount(iterations[i % iterations.length]) ??
              base.iterationCount)
        : base.iterationCount;
    final dir = directions != null && directions.isNotEmpty
        ? (_parseDirection(directions[i % directions.length]) ?? base.direction)
        : base.direction;
    final fill = fillModes != null && fillModes.isNotEmpty
        ? (_parseFillMode(fillModes[i % fillModes.length]) ?? base.fillMode)
        : base.fillMode;
    final paused = playStates != null && playStates.isNotEmpty
        ? playStates[i % playStates.length].trim().toLowerCase() == 'paused'
        : base.paused;

    out.add(
      CssAnimationSpec(
        name: name,
        durationMs: durationMs < 0 ? 0.0 : durationMs,
        delayMs: delayMs,
        easing: easing,
        iterationCount: iterCount,
        direction: dir,
        fillMode: fill,
        paused: paused,
        hostCondition: hostCondition,
      ),
    );
  }
  return out;
}

CssAnimationSpec? _parseSingleAnimationShorthand(
  String raw, {
  required Map<String, String> customProps,
  CssHostCondition? hostCondition,
}) {
  final tokens = _splitTopLevelWhitespace(raw);
  if (tokens.isEmpty) return null;

  String? name;
  double? durationMs;
  double? delayMs;
  CssEasing? easing;
  double? iterationCount;
  CssAnimationDirection? direction;
  CssAnimationFillMode? fillMode;
  bool? paused;

  for (final tok in tokens) {
    final lower = tok.toLowerCase();
    if (lower == 'none' && name == null && tokens.length == 1) {
      return null;
    }
    if (durationMs == null) {
      final t = parseCssTimeMs(tok);
      if (t != null) {
        durationMs = t < 0 ? 0.0 : t;
        continue;
      }
    } else if (delayMs == null) {
      final t = parseCssTimeMs(tok);
      if (t != null) {
        delayMs = t;
        continue;
      }
    }
    if (easing == null) {
      final e = parseCssEasing(tok, customProps: customProps);
      if (e != null) {
        easing = e;
        continue;
      }
    }
    if (iterationCount == null) {
      final ic = _parseIterationCount(tok);
      if (ic != null) {
        iterationCount = ic;
        continue;
      }
    }
    if (direction == null) {
      final d = _parseDirection(tok);
      if (d != null) {
        direction = d;
        continue;
      }
    }
    if (fillMode == null) {
      final f = _parseFillMode(tok);
      if (f != null) {
        fillMode = f;
        continue;
      }
    }
    if (paused == null && (lower == 'running' || lower == 'paused')) {
      paused = lower == 'paused';
      continue;
    }
    name ??= tok;
  }

  if (name == null || name.isEmpty || name.toLowerCase() == 'none') return null;
  return CssAnimationSpec(
    name: name,
    durationMs: durationMs ?? 0.0,
    delayMs: delayMs ?? 0.0,
    easing: easing ?? CssEasing.ease,
    iterationCount: iterationCount ?? 1.0,
    direction: direction ?? CssAnimationDirection.normal,
    fillMode: fillMode ?? CssAnimationFillMode.none,
    paused: paused ?? false,
    hostCondition: hostCondition,
  );
}

double? _parseIterationCount(String raw) {
  final s = raw.trim().toLowerCase();
  if (s == 'infinite') return double.infinity;
  final v = double.tryParse(s);
  return (v != null && v.isFinite && v >= 0.0) ? v : null;
}

CssAnimationDirection? _parseDirection(String raw) =>
    switch (raw.trim().toLowerCase()) {
      'normal' => CssAnimationDirection.normal,
      'reverse' => CssAnimationDirection.reverse,
      'alternate' => CssAnimationDirection.alternate,
      'alternate-reverse' => CssAnimationDirection.alternateReverse,
      _ => null,
    };

CssAnimationFillMode? _parseFillMode(String raw) =>
    switch (raw.trim().toLowerCase()) {
      'none' => CssAnimationFillMode.none,
      'forwards' => CssAnimationFillMode.forwards,
      'backwards' => CssAnimationFillMode.backwards,
      'both' => CssAnimationFillMode.both,
      _ => null,
    };

/// Single-property compiled keyframe channel.
final class CssKeyframeChannel<T> {
  CssKeyframeChannel({
    required this.offsets,
    required this.values,
    required this.easings,
  });

  /// Sorted normalized keyframe positions in `[0.0, 1.0]`.
  final Float64List offsets;

  /// Keyframe values corresponding 1:1 to [offsets].
  final List<T> values;

  /// Per-segment easing (`easings[i]` governs interval `[offsets[i], offsets[i+1]]`).
  final List<CssEasing> easings;

  /// Evaluates the interpolated value at normalized keyframe progress [p] in `[0, 1]`.
  T evaluate(double p, T Function(T a, T b, double t) lerp) {
    final n = offsets.length;
    if (n == 1 || p <= offsets[0]) return values[0];
    if (p >= offsets[n - 1]) return values[n - 1];
    // Linear scan is optimal for typical 2..8 keyframe stops.
    var i = 0;
    while (i + 1 < n - 1 && p > offsets[i + 1]) {
      i++;
    }
    final o0 = offsets[i];
    final o1 = offsets[i + 1];
    final span = o1 - o0;
    if (span <= 1e-9) return values[i + 1];
    final rawT = ((p - o0) / span).clamp(0.0, 1.0);
    final easedT = easings[i].transform(rawT);
    return lerp(values[i], values[i + 1], easedT);
  }
}

/// Compiled CSS `@keyframes` track bound to a specific SVG element.
final class CssAnimationTrack {
  const CssAnimationTrack({
    required this.name,
    required this.durationMs,
    required this.delayMs,
    required this.iterationCount,
    required this.direction,
    required this.fillMode,
    required this.paused,
    this.hostCondition,
    this.translate,
    this.rotate,
    this.scale,
    this.transform,
    this.opacity,
    this.strokeDashOffset,
    this.clipInset,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth,
  });

  final String name;
  final double durationMs;
  final double delayMs;
  final double iterationCount;
  final CssAnimationDirection direction;
  final CssAnimationFillMode fillMode;
  final bool paused;
  final CssHostCondition? hostCondition;

  final CssKeyframeChannel<(CssLengthValue, CssLengthValue)>? translate;
  final CssKeyframeChannel<double>? rotate;
  final CssKeyframeChannel<(double, double)>? scale;
  final CssKeyframeChannel<List<CssTransformOp>>? transform;
  final CssKeyframeChannel<double>? opacity;
  final CssKeyframeChannel<double>? strokeDashOffset;
  final CssKeyframeChannel<CssClipInset>? clipInset;
  final CssKeyframeChannel<Color32>? fillColor;
  final CssKeyframeChannel<Color32>? strokeColor;
  final CssKeyframeChannel<double>? strokeWidth;

  bool get isInfinite => iterationCount.isInfinite;

  /// End time in milliseconds for finite tracks, or `null` if infinite.
  double? get finiteEndMs =>
      isInfinite ? null : math.max(0.0, delayMs + durationMs * iterationCount);

  bool get hasTransformChannels =>
      translate != null || rotate != null || scale != null || transform != null;

  bool get isEmpty =>
      !hasTransformChannels &&
      opacity == null &&
      strokeDashOffset == null &&
      clipInset == null &&
      fillColor == null &&
      strokeColor == null &&
      strokeWidth == null;

  /// Computes normalized keyframe progress in `[0, 1]` at [timeMs], or `null`
  /// when the animation is not active at [timeMs].
  double? progressAt(double timeMs) {
    if (paused) return null;
    final localMs = timeMs - delayMs;
    if (localMs < 0.0) {
      if (fillMode == CssAnimationFillMode.backwards ||
          fillMode == CssAnimationFillMode.both) {
        return _applyDirection(0, 0.0);
      }
      return null;
    }
    if (durationMs <= 0.0) {
      if (fillMode == CssAnimationFillMode.forwards ||
          fillMode == CssAnimationFillMode.both) {
        final iter = iterationCount.isInfinite
            ? 0
            : math.max(0, iterationCount.ceil() - 1);
        return _applyDirection(iter, 1.0);
      }
      return null;
    }
    if (!iterationCount.isInfinite) {
      final totalActiveMs = durationMs * iterationCount;
      if (localMs >= totalActiveMs) {
        if (fillMode == CssAnimationFillMode.forwards ||
            fillMode == CssAnimationFillMode.both) {
          if (iterationCount == 0.0) return _applyDirection(0, 0.0);
          final whole = iterationCount.floor();
          final frac = iterationCount - whole;
          if (frac == 0.0) {
            return _applyDirection(math.max(0, whole - 1), 1.0);
          }
          return _applyDirection(whole, frac);
        }
        return null;
      }
    }
    final iterFloat = localMs / durationMs;
    final iterIndex = iterFloat.floor();
    final raw = iterFloat - iterIndex;
    return _applyDirection(iterIndex, raw);
  }

  double _applyDirection(int iterIndex, double raw) => switch (direction) {
    CssAnimationDirection.normal => raw,
    CssAnimationDirection.reverse => 1.0 - raw,
    CssAnimationDirection.alternate => iterIndex.isOdd ? 1.0 - raw : raw,
    CssAnimationDirection.alternateReverse =>
      iterIndex.isEven ? 1.0 - raw : raw,
  };
}

/// All compiled CSS animations bound to a single [SvgNode] (or root `<svg>`).
final class SvgAnimatedNodeBinding {
  const SvgAnimatedNodeBinding({
    required this.tracks,
    required this.transformOrigin,
    required this.referenceBox,
    this.baseTranslate,
    this.baseRotate = 0.0,
    this.baseScale = (1.0, 1.0),
    this.baseTransformOps,
  });

  final List<CssAnimationTrack> tracks;

  /// Precomputed `transform-origin` in local SVG user coordinates.
  final Offset2D transformOrigin;

  /// Reference box (`transform-box`, defaulting to `view-box`) for percentage
  /// translations.
  final Rect2D referenceBox;

  /// Static base CSS individual transforms (used when some axes animate and
  /// others stay at base values).
  final (CssLengthValue, CssLengthValue)? baseTranslate;
  final double baseRotate;
  final (double, double) baseScale;
  final List<CssTransformOp>? baseTransformOps;

  bool get hasAutoplay => tracks.any((t) => t.hostCondition == null);
  bool get hasTriggered => tracks.any((t) => t.hostCondition != null);
  bool get animatesTransform => tracks.any((t) => t.hasTransformChannels);

  /// Evaluates active tracks at [timeMs] into mutable scratch [out].
  ///
  /// Returns `true` if at least one track was active and wrote animated state.
  bool evaluateInto(
    double timeMs,
    SvgAnimationSample out, {
    required bool triggerActive,
    Map<String, String>? hostAttributes,
    Set<String>? hostClasses,
  }) {
    out.reset();
    var anyActive = false;
    var hasTranslate = false;
    var hasRotate = false;
    var hasScale = false;
    var hasTransform = false;

    var tx = 0.0;
    var ty = 0.0;
    var rot = baseRotate;
    var sx = baseScale.$1;
    var sy = baseScale.$2;
    Affine2D? transformMatrix;

    final refW = referenceBox.width;
    final refH = referenceBox.height;

    if (baseTranslate case final bt?) {
      tx = bt.$1.resolve(refW);
      ty = bt.$2.resolve(refH);
    }

    for (final track in tracks) {
      final cond = track.hostCondition;
      if (cond != null &&
          !cond.matches(
            triggerActive: triggerActive,
            hostAttributes: hostAttributes,
            hostClasses: hostClasses,
          )) {
        continue;
      }
      final p = track.progressAt(timeMs);
      if (p == null) continue;
      anyActive = true;

      if (track.translate case final ch?) {
        final v = ch.evaluate(
          p,
          (a, b, t) => _lerpTranslate(a, b, t, refW, refH),
        );
        tx = v.$1.resolve(refW);
        ty = v.$2.resolve(refH);
        hasTranslate = true;
      }
      if (track.rotate case final ch?) {
        rot = ch.evaluate(p, _lerpDouble);
        hasRotate = true;
      }
      if (track.scale case final ch?) {
        final v = ch.evaluate(p, _lerpPair);
        sx = v.$1;
        sy = v.$2;
        hasScale = true;
      }
      if (track.transform case final ch?) {
        transformMatrix = _evaluateTransformChannel(ch, p, refW, refH);
        hasTransform = true;
      }
      if (track.opacity case final ch?) {
        out.opacity = ch.evaluate(p, _lerpDouble).clamp(0.0, 1.0);
      }
      if (track.strokeDashOffset case final ch?) {
        out.strokeDashOffset = ch.evaluate(p, _lerpDouble);
      }
      if (track.clipInset case final ch?) {
        out.clipInset = ch.evaluate(p, _lerpClipInset);
      }
      if (track.fillColor case final ch?) {
        out.fillColor = ch.evaluate(p, _lerpColor32);
      }
      if (track.strokeColor case final ch?) {
        out.strokeColor = ch.evaluate(p, _lerpColor32);
      }
      if (track.strokeWidth case final ch?) {
        out.strokeWidth = math.max(0.0, ch.evaluate(p, _lerpDouble));
      }
    }

    if (!anyActive) return false;

    if (hasTranslate || hasRotate || hasScale || hasTransform) {
      // Compose in CSS Transforms Level 2 order around transform-origin:
      // T(ox, oy) * Translate * Rotate * Scale * Transform * T(-ox, -oy).
      var m = Affine2D.identity;
      if (tx != 0.0 || ty != 0.0) {
        m = m * Affine2D(1.0, 0.0, 0.0, 1.0, tx, ty);
      }
      if (rot != 0.0) {
        final c = math.cos(rot);
        final s = math.sin(rot);
        m = m * Affine2D(c, s, -s, c, 0.0, 0.0);
      }
      if (sx != 1.0 || sy != 1.0) {
        m = m * Affine2D(sx, 0.0, 0.0, sy, 0.0, 0.0);
      }
      if (hasTransform) {
        if (transformMatrix != null &&
            !identical(transformMatrix, Affine2D.identity)) {
          m = m * transformMatrix;
        }
      } else if (baseTransformOps != null && baseTransformOps!.isNotEmpty) {
        m = m * _composeOps(baseTransformOps!, refW, refH);
      }
      final ox = transformOrigin.dx;
      final oy = transformOrigin.dy;
      if ((ox != 0.0 || oy != 0.0) && !identical(m, Affine2D.identity)) {
        m =
            Affine2D(1.0, 0.0, 0.0, 1.0, ox, oy) *
            m *
            Affine2D(1.0, 0.0, 0.0, 1.0, -ox, -oy);
      }
      out.transform = m;
      out.replacesBaseTransform = true;
    }

    return true;
  }
}

/// Reusable mutable scratch output for evaluating [SvgAnimatedNodeBinding].
final class SvgAnimationSample {
  Affine2D? transform;
  bool replacesBaseTransform = false;
  double? opacity;
  double? strokeDashOffset;
  CssClipInset? clipInset;
  Color32? fillColor;
  Color32? strokeColor;
  double? strokeWidth;

  void reset() {
    transform = null;
    replacesBaseTransform = false;
    opacity = null;
    strokeDashOffset = null;
    clipInset = null;
    fillColor = null;
    strokeColor = null;
    strokeWidth = null;
  }
}

/// Compiles a [CssAnimationSpec] + [CssKeyframesRule] against an element's
/// static base values into a [CssAnimationTrack].
CssAnimationTrack? compileCssAnimationTrack({
  required CssAnimationSpec spec,
  required CssKeyframesRule keyframes,
  required double baseOpacity,
  required double baseStrokeDashOffset,
  required (CssLengthValue, CssLengthValue) baseTranslate,
  required double baseRotate,
  required (double, double) baseScale,
  required List<CssTransformOp> baseTransformOps,
  Color32? baseFillColor,
  Color32? baseStrokeColor,
  double baseStrokeWidth = 1.0,
  double fontSize = 16.0,
  Map<String, String> customProps = const {},
}) {
  if (keyframes.stops.isEmpty) return null;

  // Merge stops with identical offsets (later declaration wins per CSS spec).
  final byOffset = <double, List<CssDeclaration>>{};
  for (final stop in keyframes.stops) {
    for (final rawOffset in stop.offsets) {
      final offset = rawOffset.clamp(0.0, 1.0);
      final list = byOffset[offset] ??= <CssDeclaration>[];
      list.addAll(stop.declarations);
    }
  }
  if (byOffset.isEmpty) return null;
  final sortedOffsets = byOffset.keys.toList()..sort();

  // Extract per-stop easing and merged property map.
  final stopMaps = <Map<String, String>>[];
  final stopEasings = <CssEasing>[];
  for (final offset in sortedOffsets) {
    final map = <String, String>{};
    for (final decl in byOffset[offset]!) {
      map[decl.name] = decl.value;
    }
    stopMaps.add(map);
    final rawEasing = map['animation-timing-function'];
    final parsedEasing = rawEasing != null
        ? parseCssEasing(rawEasing, customProps: customProps)
        : null;
    stopEasings.add(parsedEasing ?? spec.easing);
  }

  CssKeyframeChannel<T>? buildChannel<T>(
    String propName,
    T baseValue,
    T? Function(String raw) parseValue,
  ) {
    final chOffsets = <double>[];
    final chValues = <T>[];
    final chEasings = <CssEasing>[];

    for (var i = 0; i < sortedOffsets.length; i++) {
      final raw = stopMaps[i][propName];
      if (raw == null) continue;
      final parsed = parseValue(raw);
      if (parsed == null) continue;
      chOffsets.add(sortedOffsets[i]);
      chValues.add(parsed);
      chEasings.add(stopEasings[i]);
    }
    if (chOffsets.isEmpty) return null;

    // Insert implicit 0% and 100% stops using element base value per CSS spec.
    if (chOffsets.first > 0.0) {
      chOffsets.insert(0, 0.0);
      chValues.insert(0, baseValue);
      chEasings.insert(0, spec.easing);
    }
    if (chOffsets.last < 1.0) {
      chOffsets.add(1.0);
      chValues.add(baseValue);
      chEasings.add(spec.easing);
    }
    return CssKeyframeChannel<T>(
      offsets: Float64List.fromList(chOffsets),
      values: List<T>.unmodifiable(chValues),
      easings: List<CssEasing>.unmodifiable(chEasings),
    );
  }

  final translateCh = buildChannel<(CssLengthValue, CssLengthValue)>(
    'translate',
    baseTranslate,
    (raw) => parseCssTranslateProperty(raw, fontSize: fontSize),
  );
  final rotateCh = buildChannel<double>(
    'rotate',
    baseRotate,
    parseCssRotateProperty,
  );
  final scaleCh = buildChannel<(double, double)>(
    'scale',
    baseScale,
    parseCssScaleProperty,
  );
  final transformCh = buildChannel<List<CssTransformOp>>(
    'transform',
    baseTransformOps,
    (raw) => parseCssTransformOps(raw, fontSize: fontSize),
  );
  final opacityCh = buildChannel<double>(
    'opacity',
    baseOpacity,
    parseFractionOrPercent,
  );
  final dashOffsetCh = buildChannel<double>(
    'stroke-dashoffset',
    baseStrokeDashOffset,
    (raw) => parseSvgLength(raw, reference: 100.0, fontSize: fontSize),
  );
  final clipInsetCh = buildChannel<CssClipInset>(
    'clip-path',
    CssClipInset.zero,
    (raw) => parseCssClipInset(raw, fontSize: fontSize),
  );
  final fillCh = baseFillColor == null
      ? null
      : buildChannel<Color32>('fill', baseFillColor, parseSvgColor);
  final strokeCh = baseStrokeColor == null
      ? null
      : buildChannel<Color32>('stroke', baseStrokeColor, parseSvgColor);
  final strokeWidthCh = buildChannel<double>(
    'stroke-width',
    baseStrokeWidth,
    (raw) => parseSvgLength(raw, reference: 100.0, fontSize: fontSize),
  );

  final track = CssAnimationTrack(
    name: spec.name,
    durationMs: spec.durationMs,
    delayMs: spec.delayMs,
    iterationCount: spec.iterationCount,
    direction: spec.direction,
    fillMode: spec.fillMode,
    paused: spec.paused,
    hostCondition: spec.hostCondition,
    translate: translateCh,
    rotate: rotateCh,
    scale: scaleCh,
    transform: transformCh,
    opacity: opacityCh,
    strokeDashOffset: dashOffsetCh,
    clipInset: clipInsetCh,
    fillColor: fillCh,
    strokeColor: strokeCh,
    strokeWidth: strokeWidthCh,
  );
  return track.isEmpty ? null : track;
}

double _lerpDouble(double a, double b, double t) => a + (b - a) * t;

(double, double) _lerpPair((double, double) a, (double, double) b, double t) =>
    (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t);

(CssLengthValue, CssLengthValue) _lerpTranslate(
  (CssLengthValue, CssLengthValue) a,
  (CssLengthValue, CssLengthValue) b,
  double t,
  double refW,
  double refH,
) {
  final ax = a.$1.resolve(refW);
  final bx = b.$1.resolve(refW);
  final ay = a.$2.resolve(refH);
  final by = b.$2.resolve(refH);
  return (
    CssLengthValue(ax + (bx - ax) * t),
    CssLengthValue(ay + (by - ay) * t),
  );
}

CssClipInset _lerpClipInset(CssClipInset a, CssClipInset b, double t) {
  CssLengthValue lerpLen(CssLengthValue u, CssLengthValue v) {
    if (u.isPercent == v.isPercent) {
      return CssLengthValue(
        u.value + (v.value - u.value) * t,
        isPercent: u.isPercent,
      );
    }
    // Mixed unit fallback (rare): preserve percentage flag of non-zero side.
    if (u.value == 0.0) {
      return CssLengthValue(v.value * t, isPercent: v.isPercent);
    }
    if (v.value == 0.0) {
      return CssLengthValue(u.value * (1.0 - t), isPercent: u.isPercent);
    }
    return CssLengthValue(u.value + (v.value - u.value) * t);
  }

  return CssClipInset(
    lerpLen(a.top, b.top),
    lerpLen(a.right, b.right),
    lerpLen(a.bottom, b.bottom),
    lerpLen(a.left, b.left),
  );
}

Color32 _lerpColor32(Color32 a, Color32 b, double t) {
  final ct = t.clamp(0.0, 1.0);
  final a0 = (a.argb >>> 24) & 0xFF;
  final r0 = (a.argb >>> 16) & 0xFF;
  final g0 = (a.argb >>> 8) & 0xFF;
  final b0 = a.argb & 0xFF;
  final a1 = (b.argb >>> 24) & 0xFF;
  final r1 = (b.argb >>> 16) & 0xFF;
  final g1 = (b.argb >>> 8) & 0xFF;
  final b1 = b.argb & 0xFF;
  return Color32.fromARGB(
    (a0 + (a1 - a0) * ct).round().clamp(0, 255),
    (r0 + (r1 - r0) * ct).round().clamp(0, 255),
    (g0 + (g1 - g0) * ct).round().clamp(0, 255),
    (b0 + (b1 - b0) * ct).round().clamp(0, 255),
  );
}

Affine2D _composeOps(List<CssTransformOp> ops, double refW, double refH) {
  var m = Affine2D.identity;
  for (final op in ops) {
    m = m * op.toAffine(refW, refH);
  }
  return m;
}

Affine2D _evaluateTransformChannel(
  CssKeyframeChannel<List<CssTransformOp>> ch,
  double p,
  double refW,
  double refH,
) {
  final n = ch.offsets.length;
  if (n == 1 || p <= ch.offsets[0]) {
    return _composeOps(ch.values[0], refW, refH);
  }
  if (p >= ch.offsets[n - 1]) return _composeOps(ch.values[n - 1], refW, refH);
  var i = 0;
  while (i + 1 < n - 1 && p > ch.offsets[i + 1]) {
    i++;
  }
  final o0 = ch.offsets[i];
  final o1 = ch.offsets[i + 1];
  final span = o1 - o0;
  if (span <= 1e-9) return _composeOps(ch.values[i + 1], refW, refH);
  final rawT = ((p - o0) / span).clamp(0.0, 1.0);
  final t = ch.easings[i].transform(rawT);
  return _interpolateTransformOps(
    ch.values[i],
    ch.values[i + 1],
    t,
    refW,
    refH,
  );
}

Affine2D _interpolateTransformOps(
  List<CssTransformOp> a,
  List<CssTransformOp> b,
  double t,
  double refW,
  double refH,
) {
  if (a.isEmpty && b.isEmpty) return Affine2D.identity;
  if (a.isEmpty) {
    var m = Affine2D.identity;
    for (final op in b) {
      m = m * _lerpOp(op.identityLike(), op, t, refW, refH);
    }
    return m;
  }
  if (b.isEmpty) {
    var m = Affine2D.identity;
    for (final op in a) {
      m = m * _lerpOp(op, op.identityLike(), t, refW, refH);
    }
    return m;
  }
  if (a.length == b.length) {
    var compatible = true;
    for (var i = 0; i < a.length; i++) {
      if (a[i].type != b[i].type) {
        compatible = false;
        break;
      }
    }
    if (compatible) {
      var m = Affine2D.identity;
      for (var i = 0; i < a.length; i++) {
        m = m * _lerpOp(a[i], b[i], t, refW, refH);
      }
      return m;
    }
  }
  // Fallback: CSS Transforms Level 1 2D matrix decomposition interpolation.
  return _interpolateAffine2D(
    _composeOps(a, refW, refH),
    _composeOps(b, refW, refH),
    t,
  );
}

Affine2D _lerpOp(
  CssTransformOp a,
  CssTransformOp b,
  double t,
  double refW,
  double refH,
) {
  switch (a.type) {
    case CssTransformOpType.translate:
      final ax = a.aPercent ? (a.a / 100.0) * refW : a.a;
      final bx = b.aPercent ? (b.a / 100.0) * refW : b.a;
      final ay = a.bPercent ? (a.b / 100.0) * refH : a.b;
      final by = b.bPercent ? (b.b / 100.0) * refH : b.b;
      return Affine2D(
        1.0,
        0.0,
        0.0,
        1.0,
        ax + (bx - ax) * t,
        ay + (by - ay) * t,
      );
    case CssTransformOpType.scale:
      return Affine2D(
        a.a + (b.a - a.a) * t,
        0.0,
        0.0,
        a.b + (b.b - a.b) * t,
        0.0,
        0.0,
      );
    case CssTransformOpType.rotate:
      final rad = a.a + (b.a - a.a) * t;
      final c = math.cos(rad);
      final s = math.sin(rad);
      return Affine2D(c, s, -s, c, 0.0, 0.0);
    case CssTransformOpType.skewX:
      final rad = a.a + (b.a - a.a) * t;
      return Affine2D(1.0, 0.0, math.tan(rad), 1.0, 0.0, 0.0);
    case CssTransformOpType.skewY:
      final rad = a.a + (b.a - a.a) * t;
      return Affine2D(1.0, math.tan(rad), 0.0, 1.0, 0.0, 0.0);
    case CssTransformOpType.matrix:
      return _interpolateAffine2D(
        Affine2D(a.a, a.b, a.c, a.d, a.e, a.f),
        Affine2D(b.a, b.b, b.c, b.d, b.e, b.f),
        t,
      );
  }
}

/// 2D matrix decomposition per CSS Transforms Level 1.
({double tx, double ty, double sx, double sy, double angle, double skew})
_decomposeAffine2D(Affine2D m) {
  var row0x = m.a;
  var row0y = m.b;
  var row1x = m.c;
  var row1y = m.d;
  var sx = math.sqrt(row0x * row0x + row0y * row0y);
  var sy = math.sqrt(row1x * row1x + row1y * row1y);
  final det = row0x * row1y - row0y * row1x;
  if (det < 0) {
    if (row0x < row1y) {
      sx = -sx;
    } else {
      sy = -sy;
    }
  }
  if (sx != 0.0) {
    row0x /= sx;
    row0y /= sx;
  }
  if (sy != 0.0) {
    row1x /= sy;
    row1y /= sy;
  }
  final skew = row0x * row1x + row0y * row1y;
  final angle = math.atan2(row0y, row0x);
  return (tx: m.tx, ty: m.ty, sx: sx, sy: sy, angle: angle, skew: skew);
}

Affine2D _interpolateAffine2D(Affine2D a, Affine2D b, double t) {
  final da = _decomposeAffine2D(a);
  final db = _decomposeAffine2D(b);

  var a0 = da.angle;
  var a1 = db.angle;
  var sx0 = da.sx;
  var sy0 = da.sy;
  var sx1 = db.sx;
  var sy1 = db.sy;

  if ((sx0 < 0 && sy1 < 0) || (sx1 < 0 && sy0 < 0)) {
    sx0 = -sx0;
    sy0 = -sy0;
    a0 += a0 < 0 ? math.pi : -math.pi;
  }
  var diff = a1 - a0;
  if (diff > math.pi) {
    a0 += 2.0 * math.pi;
  } else if (diff < -math.pi) {
    a1 += 2.0 * math.pi;
  }

  final tx = da.tx + (db.tx - da.tx) * t;
  final ty = da.ty + (db.ty - da.ty) * t;
  final sx = sx0 + (sx1 - sx0) * t;
  final sy = sy0 + (sy1 - sy0) * t;
  final angle = a0 + (a1 - a0) * t;
  final skew = da.skew + (db.skew - da.skew) * t;

  final c = math.cos(angle);
  final s = math.sin(angle);
  var m =
      Affine2D(1.0, 0.0, 0.0, 1.0, tx, ty) * Affine2D(c, s, -s, c, 0.0, 0.0);
  if (skew != 0.0) {
    m = m * Affine2D(1.0, 0.0, skew, 1.0, 0.0, 0.0);
  }
  return m * Affine2D(sx, 0.0, 0.0, sy, 0.0, 0.0);
}

List<String> _splitTopLevelComma(String raw) {
  final out = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < raw.length; i++) {
    final ch = raw.codeUnitAt(i);
    if (ch == 0x28) {
      depth++;
    } else if (ch == 0x29 && depth > 0) {
      depth--;
    } else if (ch == 0x2C && depth == 0) {
      final seg = raw.substring(start, i).trim();
      if (seg.isNotEmpty) out.add(seg);
      start = i + 1;
    }
  }
  final tail = raw.substring(start).trim();
  if (tail.isNotEmpty) out.add(tail);
  return out;
}

List<String> _splitTopLevelWhitespace(String raw) {
  final out = <String>[];
  var depth = 0;
  var p = 0;
  final len = raw.length;
  while (p < len) {
    while (p < len && raw.codeUnitAt(p) <= 0x20) {
      p++;
    }
    if (p >= len) break;
    final start = p;
    while (p < len) {
      final ch = raw.codeUnitAt(p);
      if (ch == 0x28) {
        depth++;
      } else if (ch == 0x29 && depth > 0) {
        depth--;
      } else if (ch <= 0x20 && depth == 0) {
        break;
      }
      p++;
    }
    out.add(raw.substring(start, p));
  }
  return out;
}

List<String> _splitWsTokens(String raw) {
  final out = <String>[];
  var p = 0;
  final len = raw.length;
  while (p < len) {
    while (p < len && raw.codeUnitAt(p) <= 0x20) {
      p++;
    }
    if (p >= len) break;
    final start = p;
    while (p < len && raw.codeUnitAt(p) > 0x20) {
      p++;
    }
    out.add(raw.substring(start, p));
  }
  return out;
}

List<String> _splitCssArgs(String raw) {
  final out = <String>[];
  var p = 0;
  final len = raw.length;
  while (p < len) {
    while (p < len &&
        (raw.codeUnitAt(p) <= 0x20 || raw.codeUnitAt(p) == 0x2C)) {
      p++;
    }
    if (p >= len) break;
    final start = p;
    while (p < len && raw.codeUnitAt(p) > 0x20 && raw.codeUnitAt(p) != 0x2C) {
      p++;
    }
    out.add(raw.substring(start, p));
  }
  return out;
}
