import 'dart:math' as math;

import 'package:fastvector/fastvector.dart';

import 'css_parser.dart';

/// Parsed SVG `preserveAspectRatio` setting.
final class SvgPreserveAspectRatio {
  const SvgPreserveAspectRatio({
    this.alignX = 0.5,
    this.alignY = 0.5,
    this.slice = false,
    this.none = false,
  });

  static const defaultValue = SvgPreserveAspectRatio();

  final double alignX;
  final double alignY;
  final bool slice;
  final bool none;

  /// Computes the transform mapping [viewBox] into [viewport].
  Affine2D computeTransform(Rect2D viewBox, Rect2D viewport) {
    if (viewBox.width <= 0 || viewBox.height <= 0) return Affine2D.identity;
    final sx = viewport.width / viewBox.width;
    final sy = viewport.height / viewBox.height;
    if (none) {
      return Affine2D(
        sx,
        0,
        0,
        sy,
        viewport.left - viewBox.left * sx,
        viewport.top - viewBox.top * sy,
      );
    }
    final scale = slice ? math.max(sx, sy) : math.min(sx, sy);
    final tx =
        viewport.left -
        viewBox.left * scale +
        (viewport.width - viewBox.width * scale) * alignX;
    final ty =
        viewport.top -
        viewBox.top * scale +
        (viewport.height - viewBox.height * scale) * alignY;
    return Affine2D(scale, 0, 0, scale, tx, ty);
  }
}

@pragma('vm:prefer-inline')
bool _isWs(int ch) => ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D;

@pragma('vm:prefer-inline')
bool _isSep(int ch) =>
    ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D || ch == 0x2C;

SvgPreserveAspectRatio parsePreserveAspectRatio(String? raw) {
  if (raw == null || raw.isEmpty) return SvgPreserveAspectRatio.defaultValue;
  final len = raw.length;
  var p = 0;

  String? nextToken() {
    while (p < len && _isWs(raw.codeUnitAt(p))) {
      p++;
    }
    if (p >= len) return null;
    final start = p;
    while (p < len && !_isWs(raw.codeUnitAt(p))) {
      p++;
    }
    return raw.substring(start, p);
  }

  var tok = nextToken();
  if (tok == 'defer') tok = nextToken();
  if (tok == null) return SvgPreserveAspectRatio.defaultValue;
  if (tok == 'none') return const SvgPreserveAspectRatio(none: true);

  final ax = switch (tok.length >= 4 ? tok.substring(0, 4) : tok) {
    'xMin' => 0.0,
    'xMid' => 0.5,
    'xMax' => 1.0,
    _ => 0.5,
  };
  final ay = tok.length >= 8
      ? switch (tok.substring(4, 8)) {
          'YMin' => 0.0,
          'YMid' => 0.5,
          'YMax' => 1.0,
          _ => 0.5,
        }
      : 0.5;
  final slice = nextToken() == 'slice';
  return SvgPreserveAspectRatio(alignX: ax, alignY: ay, slice: slice);
}

Rect2D? parseViewBox(String? raw) {
  if (raw == null) return null;
  final nums = parseNumberList(raw);
  if (nums.length != 4 || nums[2] < 0 || nums[3] < 0) return null;
  return Rect2D.fromLTWH(nums[0], nums[1], nums[2], nums[3]);
}

const _pow10 = <double>[
  1.0,
  1e1,
  1e2,
  1e3,
  1e4,
  1e5,
  1e6,
  1e7,
  1e8,
  1e9,
  1e10,
  1e11,
  1e12,
];

/// Fast allocation-free float parser over `[start, end)` of [s].
double? _parseFastDouble(String s, int start, int end) {
  if (start >= end) return null;
  var p = start;
  var neg = false;
  var ch = s.codeUnitAt(p);
  if (ch == 0x2D) {
    neg = true;
    p++;
  } else if (ch == 0x2B) {
    p++;
  }
  var intPart = 0;
  var digits = 0;
  while (p < end) {
    final d = s.codeUnitAt(p) - 0x30;
    if (d >= 0 && d <= 9) {
      if (digits < 15) intPart = intPart * 10 + d;
      digits++;
      p++;
    } else {
      break;
    }
  }
  var fracPart = 0;
  var fracDigits = 0;
  if (p < end && s.codeUnitAt(p) == 0x2E) {
    p++;
    while (p < end) {
      final d = s.codeUnitAt(p) - 0x30;
      if (d >= 0 && d <= 9) {
        if (fracDigits < 12 && digits + fracDigits < 15) {
          fracPart = fracPart * 10 + d;
        }
        fracDigits++;
        p++;
      } else {
        break;
      }
    }
  }
  if (digits == 0 && fracDigits == 0) return null;
  if (p == end && fracDigits <= 12 && digits + fracDigits <= 15) {
    final v = fracDigits == 0
        ? intPart.toDouble()
        : (intPart * _pow10[fracDigits] + fracPart) / _pow10[fracDigits];
    return neg ? -v : v;
  }
  final parsed = double.tryParse(s.substring(start, end));
  return (parsed != null && parsed.isFinite) ? parsed : null;
}

/// Parses a length with CSS/SVG units (`px`, `%`, `pt`, `pc`, `in`, `cm`, `mm`,
/// `Q`, `em`, `rem`) relative to [reference] (used for `%`) and [fontSize].
double? parseSvgLength(
  String? raw, {
  required double reference,
  double fontSize = 16.0,
  double? rootFontSize,
  double? viewportWidth,
  double? viewportHeight,
}) {
  if (raw == null || raw.isEmpty) return null;
  var start = 0;
  var end = raw.length;
  while (start < end && _isWs(raw.codeUnitAt(start))) {
    start++;
  }
  while (end > start && _isWs(raw.codeUnitAt(end - 1))) {
    end--;
  }
  if (start >= end) return null;

  final last = raw.codeUnitAt(end - 1);
  // Fast path: plain unitless number (most common in SVG).
  if ((last >= 0x30 && last <= 0x39) || last == 0x2E) {
    return _parseFastDouble(raw, start, end);
  }
  if (last == 0x25) {
    // %
    final v = _parseFastDouble(raw, start, end - 1);
    final value = v == null ? null : (v / 100.0) * reference;
    return value != null && value.isFinite ? value : null;
  }
  double factor = 1.0;
  var numEnd = end;
  final span = end - start;
  if (viewportWidth != null && viewportHeight != null && last >= 97) {
    for (final unit in const ['vw', 'vh', 'vmin', 'vmax']) {
      if (span <= unit.length || !raw.startsWith(unit, end - unit.length)) {
        continue;
      }
      final v = _parseFastDouble(raw, start, end - unit.length);
      final size = switch (unit) {
        'vw' => viewportWidth,
        'vh' => viewportHeight,
        'vmin' => math.min(viewportWidth, viewportHeight),
        _ => math.max(viewportWidth, viewportHeight),
      };
      final result = v == null ? null : v / 100 * size;
      return result != null && result.isFinite ? result : null;
    }
  }
  if (span >= 3 &&
      raw.codeUnitAt(end - 3) == 0x72 &&
      raw.codeUnitAt(end - 2) == 0x65 &&
      last == 0x6D) {
    // rem
    factor = rootFontSize ?? fontSize;
    numEnd = end - 3;
  } else if (span >= 2) {
    final c1 = raw.codeUnitAt(end - 2);
    if (c1 == 0x70 && last == 0x78) {
      // px
      numEnd = end - 2;
    } else if (c1 == 0x70 && last == 0x74) {
      // pt
      factor = 96.0 / 72.0;
      numEnd = end - 2;
    } else if (c1 == 0x70 && last == 0x63) {
      // pc
      factor = 16.0;
      numEnd = end - 2;
    } else if (c1 == 0x69 && last == 0x6E) {
      // in
      factor = 96.0;
      numEnd = end - 2;
    } else if (c1 == 0x63 && last == 0x6D) {
      // cm
      factor = 96.0 / 2.54;
      numEnd = end - 2;
    } else if (c1 == 0x6D && last == 0x6D) {
      // mm
      factor = 96.0 / 25.4;
      numEnd = end - 2;
    } else if (c1 == 0x65 && last == 0x6D) {
      // em
      factor = fontSize;
      numEnd = end - 2;
    } else if (c1 == 0x65 && last == 0x78) {
      // ex
      factor = fontSize * 0.5;
      numEnd = end - 2;
    }
  }
  if (last == 0x51 || last == 0x71) {
    factor = 96.0 / (25.4 * 4.0);
    numEnd = end - 1;
  }
  while (numEnd > start && _isWs(raw.codeUnitAt(numEnd - 1))) {
    numEnd--;
  }
  final v = _parseFastDouble(raw, start, numEnd);
  final value = v == null ? null : v * factor;
  return value != null && value.isFinite ? value : null;
}

/// Parses an SVG opacity or stop-offset (unitless `0..1` or percentage `0%..100%`).
double? parseFractionOrPercent(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  var start = 0;
  var end = raw.length;
  while (start < end && _isWs(raw.codeUnitAt(start))) {
    start++;
  }
  while (end > start && _isWs(raw.codeUnitAt(end - 1))) {
    end--;
  }
  if (start >= end) return null;
  if (raw.codeUnitAt(end - 1) == 0x25) {
    final v = _parseFastDouble(raw, start, end - 1);
    return v == null ? null : (v / 100.0).clamp(0.0, 1.0);
  }
  final v = _parseFastDouble(raw, start, end);
  return v?.clamp(0.0, 1.0);
}

double? parseSvgAngle(String raw) {
  final s = raw.trim().toLowerCase();
  for (final unit in const ['grad', 'rad', 'turn', 'deg', '']) {
    if (!s.endsWith(unit)) continue;
    final v = double.tryParse(s.substring(0, s.length - unit.length));
    if (v == null) return null;
    final degrees =
        v *
        switch (unit) {
          'grad' => 0.9,
          'rad' => 180 / math.pi,
          'turn' => 360.0,
          _ => 1.0,
        };
    return degrees.isFinite ? degrees : null;
  }
  return null;
}

/// Zero-`RegExp` number list parser (`viewBox`, `points`, `transform` args, etc.).
List<double> parseNumberList(String raw, [int start = 0, int? end]) =>
    _numberList(raw, start, end, strict: false);

List<double> _numberList(
  String raw,
  int start,
  int? end, {
  required bool strict,
}) {
  final limit = end ?? raw.length;
  final out = <double>[];
  var p = start;
  while (p < limit) {
    final sepStart = p;
    var comma = false;
    while (p < limit && _isSep(raw.codeUnitAt(p))) {
      if (strict && raw.codeUnitAt(p) == 44) {
        if (comma || out.isEmpty) return const [];
        comma = true;
      }
      p++;
    }
    if (p >= limit) {
      if (comma) return const [];
      break;
    }
    if (strict && out.isNotEmpty && p == sepStart) return const [];
    final numStart = p;
    var ch = raw.codeUnitAt(p);
    if (ch == 0x2B || ch == 0x2D) p++;
    var hasDigits = false;
    while (p < limit) {
      final d = raw.codeUnitAt(p) - 0x30;
      if (d >= 0 && d <= 9) {
        hasDigits = true;
        p++;
      } else {
        break;
      }
    }
    if (p < limit && raw.codeUnitAt(p) == 0x2E) {
      p++;
      while (p < limit) {
        final d = raw.codeUnitAt(p) - 0x30;
        if (d >= 0 && d <= 9) {
          hasDigits = true;
          p++;
        } else {
          break;
        }
      }
    }
    if (!hasDigits) {
      if (strict) return const [];
      p++;
      continue;
    }
    if (p < limit) {
      ch = raw.codeUnitAt(p);
      if (ch == 0x65 || ch == 0x45) {
        final expPos = p++;
        if (p < limit) {
          final sign = raw.codeUnitAt(p);
          if (sign == 0x2B || sign == 0x2D) p++;
        }
        var expDigits = false;
        while (p < limit) {
          final d = raw.codeUnitAt(p) - 0x30;
          if (d >= 0 && d <= 9) {
            expDigits = true;
            p++;
          } else {
            break;
          }
        }
        if (!expDigits) p = expPos;
      }
    }
    final v = _parseFastDouble(raw, numStart, p);
    if (strict && v == null) return const [];
    if (v != null) out.add(v);
  }
  return out;
}

/// Zero-`RegExp` parser for `transform="..."` and `gradientTransform="..."`.
Affine2D? parseSvgTransform(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final len = raw.length;
  var p = 0;
  var result = Affine2D.identity;
  var found = false;

  while (p < len) {
    while (p < len && _isWs(raw.codeUnitAt(p))) {
      p++;
    }
    if (p == len) break;
    if (found && raw.codeUnitAt(p) == 44) {
      p++;
      while (p < len && _isWs(raw.codeUnitAt(p))) {
        p++;
      }
    }
    final open = raw.indexOf('(', p);
    if (open < 0) return null;
    final name = raw.substring(p, open).trimRight();
    final close = raw.indexOf(')', open + 1);
    if (close < 0) return null;
    var args = _numberList(raw, open + 1, close, strict: true);
    if (args.isEmpty &&
        (name == 'rotate' || name == 'skewX' || name == 'skewY')) {
      final angle = parseSvgAngle(raw.substring(open + 1, close));
      if (angle != null) args = [angle];
    }
    p = close + 1;
    final Affine2D step;
    switch ((name, args.length)) {
      case ('matrix', 6):
        step = Affine2D(args[0], args[1], args[2], args[3], args[4], args[5]);
      case ('translate', 1 || 2):
        step = Affine2D(1, 0, 0, 1, args[0], args.length == 1 ? 0 : args[1]);
      case ('scale', 1 || 2):
        step = Affine2D(args[0], 0, 0, args.last, 0, 0);
      case ('skewX' || 'skewY', 1):
        final t = math.tan(args[0] * (math.pi / 180));
        step = name == 'skewX'
            ? Affine2D(1, 0, t, 1, 0, 0)
            : Affine2D(1, t, 0, 1, 0, 0);
      case ('rotate', 1 || 3):
        final rad = args[0] * (math.pi / 180);
        final c = math.cos(rad), s = math.sin(rad);
        final rot = Affine2D(c, s, -s, c, 0, 0);
        step = args.length == 1
            ? rot
            : Affine2D(1, 0, 0, 1, args[1], args[2]) *
                  rot *
                  Affine2D(1, 0, 0, 1, -args[1], -args[2]);
      default:
        return null;
    }
    result = found ? result * step : step;
    if (!result.a.isFinite ||
        !result.b.isFinite ||
        !result.c.isFinite ||
        !result.d.isFinite ||
        !result.tx.isFinite ||
        !result.ty.isFinite) {
      return null;
    }
    found = true;
  }
  return found ? result : null;
}

/// Resolve duplicate declarations with the same rules as stylesheet styles.
Map<String, String> parseInlineStyle(String? raw) {
  if (raw == null || raw.isEmpty) return const {};
  final out = <String, String>{};
  Set<String>? important;
  for (final decl in parseInlineStyleDeclarations(raw)) {
    if (decl.important) {
      (important ??= <String>{}).add(decl.name);
    } else if (important?.contains(decl.name) == true) {
      continue;
    }
    out[decl.name] = decl.value;
  }
  return out;
}

/// Extracts `#id` from `url(#id)`, `url('#id')`, or `url("#id")`.
String? parseUrlRef(String? raw) {
  if (raw == null || raw.length < 6) return null;
  var start = 0;
  final len = raw.length;
  while (start < len && _isWs(raw.codeUnitAt(start))) {
    start++;
  }
  if (start + 4 >= len ||
      raw.codeUnitAt(start) != 0x75 ||
      raw.codeUnitAt(start + 1) != 0x72 ||
      raw.codeUnitAt(start + 2) != 0x6C ||
      raw.codeUnitAt(start + 3) != 0x28) {
    return null;
  }
  final close = raw.indexOf(')', start + 4);
  if (close < 0) return null;
  var a = start + 4;
  var b = close;
  while (a < b && _isWs(raw.codeUnitAt(a))) {
    a++;
  }
  while (b > a && _isWs(raw.codeUnitAt(b - 1))) {
    b--;
  }
  if (b - a >= 2) {
    final q0 = raw.codeUnitAt(a);
    final q1 = raw.codeUnitAt(b - 1);
    if ((q0 == 0x22 && q1 == 0x22) || (q0 == 0x27 && q1 == 0x27)) {
      a++;
      b--;
      while (a < b && _isWs(raw.codeUnitAt(a))) {
        a++;
      }
      while (b > a && _isWs(raw.codeUnitAt(b - 1))) {
        b--;
      }
    }
  }
  if (a < b && raw.codeUnitAt(a) == 0x23 && b - a > 1) {
    return raw.substring(a + 1, b);
  }
  return null;
}

@pragma('vm:prefer-inline')
int _hexNibble(int ch) {
  if (ch >= 0x30 && ch <= 0x39) return ch - 0x30;
  if (ch >= 0x61 && ch <= 0x66) return ch - 0x57;
  if (ch >= 0x41 && ch <= 0x46) return ch - 0x37;
  return -1;
}

/// Parses an SVG/CSS color into a straight-alpha [Color32], or `null` if invalid.
Color32? parseSvgColor(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  var start = 0;
  var end = raw.length;
  while (start < end && _isWs(raw.codeUnitAt(start))) {
    start++;
  }
  while (end > start && _isWs(raw.codeUnitAt(end - 1))) {
    end--;
  }
  if (start >= end) return null;

  // Fast path: direct hex nibble decode (zero substring / toLowerCase).
  if (raw.codeUnitAt(start) == 0x23) {
    final hexLen = end - start - 1;
    final h = start + 1;
    if (hexLen == 6) {
      final r1 = _hexNibble(raw.codeUnitAt(h));
      final r2 = _hexNibble(raw.codeUnitAt(h + 1));
      final g1 = _hexNibble(raw.codeUnitAt(h + 2));
      final g2 = _hexNibble(raw.codeUnitAt(h + 3));
      final b1 = _hexNibble(raw.codeUnitAt(h + 4));
      final b2 = _hexNibble(raw.codeUnitAt(h + 5));
      if ((r1 | r2 | g1 | g2 | b1 | b2) < 0) return null;
      return Color32(
        0xFF000000 |
            ((r1 << 20) | (r2 << 16) | (g1 << 12) | (g2 << 8) | (b1 << 4) | b2),
      );
    }
    if (hexLen == 3) {
      final r = _hexNibble(raw.codeUnitAt(h));
      final g = _hexNibble(raw.codeUnitAt(h + 1));
      final b = _hexNibble(raw.codeUnitAt(h + 2));
      if ((r | g | b) < 0) return null;
      return Color32.fromARGB(255, r * 17, g * 17, b * 17);
    }
    if (hexLen == 8) {
      final r1 = _hexNibble(raw.codeUnitAt(h));
      final r2 = _hexNibble(raw.codeUnitAt(h + 1));
      final g1 = _hexNibble(raw.codeUnitAt(h + 2));
      final g2 = _hexNibble(raw.codeUnitAt(h + 3));
      final b1 = _hexNibble(raw.codeUnitAt(h + 4));
      final b2 = _hexNibble(raw.codeUnitAt(h + 5));
      final a1 = _hexNibble(raw.codeUnitAt(h + 6));
      final a2 = _hexNibble(raw.codeUnitAt(h + 7));
      if ((r1 | r2 | g1 | g2 | b1 | b2 | a1 | a2) < 0) return null;
      return Color32.fromARGB(
        (a1 << 4) | a2,
        (r1 << 4) | r2,
        (g1 << 4) | g2,
        (b1 << 4) | b2,
      );
    }
    if (hexLen == 4) {
      final r = _hexNibble(raw.codeUnitAt(h));
      final g = _hexNibble(raw.codeUnitAt(h + 1));
      final b = _hexNibble(raw.codeUnitAt(h + 2));
      final a = _hexNibble(raw.codeUnitAt(h + 3));
      if ((r | g | b | a) < 0) return null;
      return Color32.fromARGB(a * 17, r * 17, g * 17, b * 17);
    }
    return null;
  }

  final s = (start == 0 && end == raw.length ? raw : raw.substring(start, end))
      .toLowerCase();

  if (s.startsWith('rgb(') || s.startsWith('rgba(')) {
    final open = s.indexOf('(');
    final close = s.lastIndexOf(')');
    if (close <= open) return null;
    final parts = <String>[];
    var p = open + 1;
    while (p < close) {
      while (p < close) {
        final ch = s.codeUnitAt(p);
        if (_isSep(ch) || ch == 0x2F) {
          p++;
        } else {
          break;
        }
      }
      if (p >= close) break;
      final tStart = p;
      while (p < close) {
        final ch = s.codeUnitAt(p);
        if (_isSep(ch) || ch == 0x2F) break;
        p++;
      }
      parts.add(s.substring(tStart, p));
    }
    if (parts.length < 3) return null;
    int? parseChan(String p) {
      if (p.endsWith('%')) {
        final v = _parseFastDouble(p, 0, p.length - 1);
        return v == null ? null : (v.clamp(0.0, 100.0) * 255 / 100).round();
      }
      final v = _parseFastDouble(p, 0, p.length);
      return v?.round().clamp(0, 255);
    }

    final r = parseChan(parts[0]);
    final g = parseChan(parts[1]);
    final b = parseChan(parts[2]);
    if (r == null || g == null || b == null) return null;
    var a = 255;
    if (parts.length >= 4) {
      final af = parseFractionOrPercent(parts[3]);
      if (af == null) return null;
      a = (af * 255.0).round().clamp(0, 255);
    }
    return Color32.fromARGB(a, r, g, b);
  }

  if (s.startsWith('hsl(') || s.startsWith('hsla(')) {
    final open = s.indexOf('(');
    final close = s.lastIndexOf(')');
    if (close <= open) return null;
    final parts = <String>[];
    var p = open + 1;
    while (p < close) {
      while (p < close) {
        final ch = s.codeUnitAt(p);
        if (_isSep(ch) || ch == 0x2F) {
          p++;
        } else {
          break;
        }
      }
      if (p >= close) break;
      final tStart = p;
      while (p < close) {
        final ch = s.codeUnitAt(p);
        if (_isSep(ch) || ch == 0x2F) break;
        p++;
      }
      parts.add(s.substring(tStart, p));
    }
    if (parts.length < 3) return null;

    double? parseHue(String tok) {
      if (tok.endsWith('deg')) {
        return _parseFastDouble(tok, 0, tok.length - 3);
      }
      if (tok.endsWith('grad')) {
        final v = _parseFastDouble(tok, 0, tok.length - 4);
        return v == null ? null : v * 0.9;
      }
      if (tok.endsWith('rad')) {
        final v = _parseFastDouble(tok, 0, tok.length - 3);
        return v == null ? null : v * (180.0 / math.pi);
      }
      if (tok.endsWith('turn')) {
        final v = _parseFastDouble(tok, 0, tok.length - 4);
        return v == null ? null : v * 360.0;
      }
      return _parseFastDouble(tok, 0, tok.length);
    }

    final rawH = parseHue(parts[0]);
    final sat = parseFractionOrPercent(parts[1]);
    final lit = parseFractionOrPercent(parts[2]);
    if (rawH == null || !rawH.isFinite || sat == null || lit == null) {
      return null;
    }
    var a = 255;
    if (parts.length >= 4) {
      final af = parseFractionOrPercent(parts[3]);
      if (af == null) return null;
      a = (af * 255.0).round().clamp(0, 255);
    }
    final h = ((rawH % 360.0) + 360.0) % 360.0;
    final c = (1.0 - (2.0 * lit - 1.0).abs()) * sat;
    final x = c * (1.0 - ((h / 60.0) % 2.0 - 1.0).abs());
    final m = lit - c * 0.5;
    final (double r1, double g1, double b1) = switch (h ~/ 60) {
      0 => (c, x, 0.0),
      1 => (x, c, 0.0),
      2 => (0.0, c, x),
      3 => (0.0, x, c),
      4 => (x, 0.0, c),
      _ => (c, 0.0, x),
    };
    return Color32.fromARGB(
      a,
      ((r1 + m) * 255.0).round().clamp(0, 255),
      ((g1 + m) * 255.0).round().clamp(0, 255),
      ((b1 + m) * 255.0).round().clamp(0, 255),
    );
  }

  final named = _namedColors[s];
  if (named == null) return null;
  return Color32(named);
}

const _namedColors = <String, int>{
  'transparent': 0x00000000,
  'aliceblue': 0xFFF0F8FF,
  'antiquewhite': 0xFFFAEBD7,
  'aqua': 0xFF00FFFF,
  'aquamarine': 0xFF7FFFD4,
  'azure': 0xFFF0FFFF,
  'beige': 0xFFF5F5DC,
  'bisque': 0xFFFFE4C4,
  'black': 0xFF000000,
  'blanchedalmond': 0xFFFFEBCD,
  'blue': 0xFF0000FF,
  'blueviolet': 0xFF8A2BE2,
  'brown': 0xFFA52A2A,
  'burlywood': 0xFFDEB887,
  'cadetblue': 0xFF5F9EA0,
  'chartreuse': 0xFF7FFF00,
  'chocolate': 0xFFD2691E,
  'coral': 0xFFFF7F50,
  'cornflowerblue': 0xFF6495ED,
  'cornsilk': 0xFFFFF8DC,
  'crimson': 0xFFDC143C,
  'cyan': 0xFF00FFFF,
  'darkblue': 0xFF00008B,
  'darkcyan': 0xFF008B8B,
  'darkgoldenrod': 0xFFB8860B,
  'darkgray': 0xFFA9A9A9,
  'darkgreen': 0xFF006400,
  'darkgrey': 0xFFA9A9A9,
  'darkkhaki': 0xFFBDB76B,
  'darkmagenta': 0xFF8B008B,
  'darkolivegreen': 0xFF556B2F,
  'darkorange': 0xFFFF8C00,
  'darkorchid': 0xFF9932CC,
  'darkred': 0xFF8B0000,
  'darksalmon': 0xFFE9967A,
  'darkseagreen': 0xFF8FBC8F,
  'darkslateblue': 0xFF483D8B,
  'darkslategray': 0xFF2F4F4F,
  'darkslategrey': 0xFF2F4F4F,
  'darkturquoise': 0xFF00CED1,
  'darkviolet': 0xFF9400D3,
  'deeppink': 0xFFFF1493,
  'deepskyblue': 0xFF00BFFF,
  'dimgray': 0xFF696969,
  'dimgrey': 0xFF696969,
  'dodgerblue': 0xFF1E90FF,
  'firebrick': 0xFFB22222,
  'floralwhite': 0xFFFFFAF0,
  'forestgreen': 0xFF228B22,
  'fuchsia': 0xFFFF00FF,
  'gainsboro': 0xFFDCDCDC,
  'ghostwhite': 0xFFF8F8FF,
  'gold': 0xFFFFD700,
  'goldenrod': 0xFFDAA520,
  'gray': 0xFF808080,
  'green': 0xFF008000,
  'greenyellow': 0xFFADFF2F,
  'grey': 0xFF808080,
  'honeydew': 0xFFF0FFF0,
  'hotpink': 0xFFFF69B4,
  'indianred': 0xFFCD5C5C,
  'indigo': 0xFF4B0082,
  'ivory': 0xFFFFFFF0,
  'khaki': 0xFFF0E68C,
  'lavender': 0xFFE6E6FA,
  'lavenderblush': 0xFFFFF0F5,
  'lawngreen': 0xFF7CFC00,
  'lemonchiffon': 0xFFFFFACD,
  'lightblue': 0xFFADD8E6,
  'lightcoral': 0xFFF08080,
  'lightcyan': 0xFFE0FFFF,
  'lightgoldenrodyellow': 0xFFFAFAD2,
  'lightgray': 0xFFD3D3D3,
  'lightgreen': 0xFF90EE90,
  'lightgrey': 0xFFD3D3D3,
  'lightpink': 0xFFFFB6C1,
  'lightsalmon': 0xFFFFA07A,
  'lightseagreen': 0xFF20B2AA,
  'lightskyblue': 0xFF87CEFA,
  'lightslategray': 0xFF778899,
  'lightslategrey': 0xFF778899,
  'lightsteelblue': 0xFFB0C4DE,
  'lightyellow': 0xFFFFFFE0,
  'lime': 0xFF00FF00,
  'limegreen': 0xFF32CD32,
  'linen': 0xFFFAF0E6,
  'magenta': 0xFFFF00FF,
  'maroon': 0xFF800000,
  'mediumaquamarine': 0xFF66CDAA,
  'mediumblue': 0xFF0000CD,
  'mediumorchid': 0xFFBA55D3,
  'mediumpurple': 0xFF9370DB,
  'mediumseagreen': 0xFF3CB371,
  'mediumslateblue': 0xFF7B68EE,
  'mediumspringgreen': 0xFF00FA9A,
  'mediumturquoise': 0xFF48D1CC,
  'mediumvioletred': 0xFFC71585,
  'midnightblue': 0xFF191970,
  'mintcream': 0xFFF5FFFA,
  'mistyrose': 0xFFFFE4E1,
  'moccasin': 0xFFFFE4B5,
  'navajowhite': 0xFFFFDEAD,
  'navy': 0xFF000080,
  'oldlace': 0xFFFDF5E6,
  'olive': 0xFF808000,
  'olivedrab': 0xFF6B8E23,
  'orange': 0xFFFFA500,
  'orangered': 0xFFFF4500,
  'orchid': 0xFFDA70D6,
  'palegoldenrod': 0xFFEEE8AA,
  'palegreen': 0xFF98FB98,
  'paleturquoise': 0xFFAFEEEE,
  'palevioletred': 0xFFDB7093,
  'papayawhip': 0xFFFFEFD5,
  'peachpuff': 0xFFFFDAB9,
  'peru': 0xFFCD853F,
  'pink': 0xFFFFC0CB,
  'plum': 0xFFDDA0DD,
  'powderblue': 0xFFB0E0E6,
  'purple': 0xFF800080,
  'rebeccapurple': 0xFF663399,
  'red': 0xFFFF0000,
  'rosybrown': 0xFFBC8F8F,
  'royalblue': 0xFF4169E1,
  'saddlebrown': 0xFF8B4513,
  'salmon': 0xFFFA8072,
  'sandybrown': 0xFFF4A460,
  'seagreen': 0xFF2E8B57,
  'seashell': 0xFFFFF5EE,
  'sienna': 0xFFA0522D,
  'silver': 0xFFC0C0C0,
  'skyblue': 0xFF87CEEB,
  'slateblue': 0xFF6A5ACD,
  'slategray': 0xFF708090,
  'slategrey': 0xFF708090,
  'snow': 0xFFFFFAFA,
  'springgreen': 0xFF00FF7F,
  'steelblue': 0xFF4682B4,
  'tan': 0xFFD2B48C,
  'teal': 0xFF008080,
  'thistle': 0xFFD8BFD8,
  'tomato': 0xFFFF6347,
  'turquoise': 0xFF40E0D0,
  'violet': 0xFFEE82EE,
  'wheat': 0xFFF5DEB3,
  'white': 0xFFFFFFFF,
  'whitesmoke': 0xFFF5F5F5,
  'yellow': 0xFFFFFF00,
  'yellowgreen': 0xFF9ACD32,
};
