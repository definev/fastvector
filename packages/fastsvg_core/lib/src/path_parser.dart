import 'package:fastvector/fastvector.dart';

import 'diagnostics.dart';

/// Parses an SVG `d="..."` path string directly into [DartVectorPath]
/// per W3C SVG 2 Path Data grammar, enforcing [maxSegments].
///
/// Returns the number of segments emitted.
int parseSvgPathData(
  String d,
  DartVectorPath out, {
  int maxSegments = 200000,
  void Function(SvgDiagnostic)? onDiagnostic,
  int? line,
  int? column,
  String? elementId,
}) {
  final s = _PathScanner(d);
  var cx = 0.0, cy = 0.0;
  var sx = 0.0, sy = 0.0;
  var lastCtrlX = 0.0, lastCtrlY = 0.0;
  var lastCmd = 0;
  var cmd = 0;
  var segments = 0;
  var pendingMove = false;

  // A moveto without a drawing command has neither bounds nor stroke caps.
  void beginSegment() {
    if (pendingMove) {
      out.moveTo(sx, sy);
      pendingMove = false;
    }
  }

  void checkBudget() {
    if (++segments > maxSegments) {
      throw SvgParseException(
        SvgDiagnostic(
          code: SvgDiagnosticCode.resourceLimitExceeded,
          message: 'Path segment count exceeds limit ($maxSegments)',
          line: line,
          column: column,
          elementId: elementId,
          attribute: 'd',
          severity: SvgDiagnosticSeverity.error,
        ),
      );
    }
  }

  void invalid(String msg) {
    onDiagnostic?.call(
      SvgDiagnostic(
        code: SvgDiagnosticCode.invalidValue,
        message: msg,
        line: line,
        column: column,
        elementId: elementId,
        attribute: 'd',
      ),
    );
  }

  while (true) {
    s.skipWhitespace();
    if (s.eof) break;
    if (s.peek() == 44) {
      s.pos++;
      s.skipWhitespace();
      if (cmd == 0 || s.eof || s.peek() == 44 || _isCommand(s.peek())) {
        invalid('Unexpected comma in path');
        break;
      }
    }

    final ch = s.peek();
    if (segments == 0 && ch != 0x4D && ch != 0x6D) {
      invalid('Path data must begin with M/m');
      break;
    }
    if (_isCommand(ch)) {
      cmd = ch;
      s.pos++;
      s.skipWhitespace();
      if (s.peek() == 44) {
        invalid('Unexpected comma after command');
        break;
      }
    } else if (cmd == 0) {
      invalid('Path data must start with a command');
      break;
    }

    switch (cmd) {
      case 0x4D: // M
      case 0x6D: // m
        final rel = cmd == 0x6D;
        final x = s.readNumber();
        final y = s.readNumber();
        if (x == null || y == null) {
          invalid('Incomplete M/m coordinates');
          return segments;
        }
        cx = rel ? cx + x : x;
        cy = rel ? cy + y : y;
        sx = cx;
        sy = cy;
        if (!cx.isFinite || !cy.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        pendingMove = true;
        checkBudget();
        lastCmd = cmd;
        // Subsequent coordinate pairs are treated as implicit L/l.
        cmd = rel ? 0x6C : 0x4C;

      case 0x4C: // L
      case 0x6C: // l
        final rel = cmd == 0x6C;
        final x = s.readNumber();
        final y = s.readNumber();
        if (x == null || y == null) {
          invalid('Incomplete L/l coordinates');
          return segments;
        }
        cx = rel ? cx + x : x;
        cy = rel ? cy + y : y;
        if (!cx.isFinite || !cy.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.lineTo(cx, cy);
        checkBudget();
        lastCmd = cmd;

      case 0x48: // H
      case 0x68: // h
        final rel = cmd == 0x68;
        final x = s.readNumber();
        if (x == null) {
          invalid('Incomplete H/h coordinate');
          return segments;
        }
        cx = rel ? cx + x : x;
        if (!cx.isFinite || !cy.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.lineTo(cx, cy);
        checkBudget();
        lastCmd = cmd;

      case 0x56: // V
      case 0x76: // v
        final rel = cmd == 0x76;
        final y = s.readNumber();
        if (y == null) {
          invalid('Incomplete V/v coordinate');
          return segments;
        }
        cy = rel ? cy + y : y;
        if (!cx.isFinite || !cy.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.lineTo(cx, cy);
        checkBudget();
        lastCmd = cmd;

      case 0x43: // C
      case 0x63: // c
        final rel = cmd == 0x63;
        final x1 = s.readNumber();
        final y1 = s.readNumber();
        final x2 = s.readNumber();
        final y2 = s.readNumber();
        final x = s.readNumber();
        final y = s.readNumber();
        if (x1 == null ||
            y1 == null ||
            x2 == null ||
            y2 == null ||
            x == null ||
            y == null) {
          invalid('Incomplete C/c coordinates');
          return segments;
        }
        final ax1 = rel ? cx + x1 : x1;
        final ay1 = rel ? cy + y1 : y1;
        final ax2 = rel ? cx + x2 : x2;
        final ay2 = rel ? cy + y2 : y2;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        if (!ax1.isFinite ||
            !ay1.isFinite ||
            !ax2.isFinite ||
            !ay2.isFinite ||
            !ax.isFinite ||
            !ay.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.cubicTo(ax1, ay1, ax2, ay2, ax, ay);
        checkBudget();
        lastCtrlX = ax2;
        lastCtrlY = ay2;
        cx = ax;
        cy = ay;
        lastCmd = cmd;

      case 0x53: // S
      case 0x73: // s
        final rel = cmd == 0x73;
        final x2 = s.readNumber();
        final y2 = s.readNumber();
        final x = s.readNumber();
        final y = s.readNumber();
        if (x2 == null || y2 == null || x == null || y == null) {
          invalid('Incomplete S/s coordinates');
          return segments;
        }
        final isPrevCubic =
            lastCmd == 0x43 ||
            lastCmd == 0x63 ||
            lastCmd == 0x53 ||
            lastCmd == 0x73;
        final ax1 = isPrevCubic ? 2.0 * cx - lastCtrlX : cx;
        final ay1 = isPrevCubic ? 2.0 * cy - lastCtrlY : cy;
        final ax2 = rel ? cx + x2 : x2;
        final ay2 = rel ? cy + y2 : y2;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        if (!ax1.isFinite ||
            !ay1.isFinite ||
            !ax2.isFinite ||
            !ay2.isFinite ||
            !ax.isFinite ||
            !ay.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.cubicTo(ax1, ay1, ax2, ay2, ax, ay);
        checkBudget();
        lastCtrlX = ax2;
        lastCtrlY = ay2;
        cx = ax;
        cy = ay;
        lastCmd = cmd;

      case 0x51: // Q
      case 0x71: // q
        final rel = cmd == 0x71;
        final x1 = s.readNumber();
        final y1 = s.readNumber();
        final x = s.readNumber();
        final y = s.readNumber();
        if (x1 == null || y1 == null || x == null || y == null) {
          invalid('Incomplete Q/q coordinates');
          return segments;
        }
        final ax1 = rel ? cx + x1 : x1;
        final ay1 = rel ? cy + y1 : y1;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        if (!ax1.isFinite || !ay1.isFinite || !ax.isFinite || !ay.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.quadraticTo(ax1, ay1, ax, ay);
        checkBudget();
        lastCtrlX = ax1;
        lastCtrlY = ay1;
        cx = ax;
        cy = ay;
        lastCmd = cmd;

      case 0x54: // T
      case 0x74: // t
        final rel = cmd == 0x74;
        final x = s.readNumber();
        final y = s.readNumber();
        if (x == null || y == null) {
          invalid('Incomplete T/t coordinates');
          return segments;
        }
        final isPrevQuad =
            lastCmd == 0x51 ||
            lastCmd == 0x71 ||
            lastCmd == 0x54 ||
            lastCmd == 0x74;
        final ax1 = isPrevQuad ? 2.0 * cx - lastCtrlX : cx;
        final ay1 = isPrevQuad ? 2.0 * cy - lastCtrlY : cy;
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        if (!ax1.isFinite || !ay1.isFinite || !ax.isFinite || !ay.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.quadraticTo(ax1, ay1, ax, ay);
        checkBudget();
        lastCtrlX = ax1;
        lastCtrlY = ay1;
        cx = ax;
        cy = ay;
        lastCmd = cmd;

      case 0x41: // A
      case 0x61: // a
        final rel = cmd == 0x61;
        final rx = s.readNumber();
        final ry = s.readNumber();
        final rot = s.readNumber();
        final largeArc = s.readFlag();
        final sweep = s.readFlag();
        final x = s.readNumber();
        final y = s.readNumber();
        if (rx == null ||
            ry == null ||
            rot == null ||
            largeArc == null ||
            sweep == null ||
            x == null ||
            y == null) {
          invalid('Incomplete A/a arc arguments');
          return segments;
        }
        final ax = rel ? cx + x : x;
        final ay = rel ? cy + y : y;
        if (!ax.isFinite || !ay.isFinite) {
          invalid('Path coordinate overflow');
          return segments;
        }
        beginSegment();
        out.arcToSvg(rx, ry, rot, largeArc, sweep, ax, ay);
        checkBudget();
        cx = ax;
        cy = ay;
        lastCmd = cmd;

      case 0x5A: // Z
      case 0x7A: // z
        beginSegment();
        out.close();
        checkBudget();
        cx = sx;
        cy = sy;
        lastCmd = cmd;
        cmd = 0;

      default:
        invalid('Unknown path command "${String.fromCharCode(cmd)}"');
        return segments;
    }
  }
  return segments;
}

bool _isCommand(int ch) => switch (ch) {
  0x4D ||
  0x6D ||
  0x4C ||
  0x6C ||
  0x48 ||
  0x68 ||
  0x56 ||
  0x76 ||
  0x43 ||
  0x63 ||
  0x53 ||
  0x73 ||
  0x51 ||
  0x71 ||
  0x54 ||
  0x74 ||
  0x41 ||
  0x61 ||
  0x5A ||
  0x7A => true,
  _ => false,
};

final class _PathScanner {
  _PathScanner(this.src) : len = src.length;

  final String src;
  final int len;
  int pos = 0;

  bool get eof => pos >= len;
  int peek() => pos < len ? src.codeUnitAt(pos) : -1;

  void skipSeparators() {
    skipWhitespace();
    if (peek() == 44) {
      pos++;
      skipWhitespace();
    }
  }

  void skipWhitespace() {
    while (pos < len) {
      final ch = src.codeUnitAt(pos);
      if (ch == 0x20 || ch == 0x09 || ch == 0x0A || ch == 0x0D) {
        pos++;
      } else {
        break;
      }
    }
  }

  /// SVG arc flags are single `'0'` or `'1'` digits and need no separator
  /// before the next flag or number (e.g. `a25,25 0 0150,0`).
  bool? readFlag() {
    skipSeparators();
    if (pos >= len) return null;
    final ch = src.codeUnitAt(pos);
    if (ch == 0x30) {
      pos++;
      return false;
    }
    if (ch == 0x31) {
      pos++;
      return true;
    }
    return null;
  }

  static const _pow10 = <double>[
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

  @pragma('vm:prefer-inline')
  double? readNumber() {
    skipSeparators();
    var p = pos;
    if (p >= len) return null;
    final start = p;
    var negative = false;
    var ch = src.codeUnitAt(p);
    if (ch == 0x2D) {
      negative = true;
      p++;
    } else if (ch == 0x2B) {
      p++;
    }
    var intPart = 0;
    var digits = 0;
    while (p < len) {
      ch = src.codeUnitAt(p);
      final d = ch - 0x30;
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
    if (p < len && src.codeUnitAt(p) == 0x2E) {
      p++;
      while (p < len) {
        ch = src.codeUnitAt(p);
        final d = ch - 0x30;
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
    if (digits == 0 && fracDigits == 0) {
      return null;
    }
    // Scientific notation or very long precision falls back to double.tryParse.
    var hasExp = false;
    if (p < len) {
      ch = src.codeUnitAt(p);
      if (ch == 0x65 || ch == 0x45) {
        final expPos = p++;
        if (p < len) {
          final sign = src.codeUnitAt(p);
          if (sign == 0x2B || sign == 0x2D) p++;
        }
        var expDigits = false;
        while (p < len) {
          final d = src.codeUnitAt(p) - 0x30;
          if (d >= 0 && d <= 9) {
            expDigits = true;
            p++;
          } else {
            break;
          }
        }
        if (expDigits) {
          hasExp = true;
        } else {
          p = expPos;
        }
      }
    }
    pos = p;
    if (!hasExp && fracDigits <= 12 && digits + fracDigits <= 15) {
      final val = fracDigits == 0
          ? intPart.toDouble()
          : (intPart * _pow10[fracDigits] + fracPart) / _pow10[fracDigits];
      return negative ? -val : val;
    }
    final value = double.tryParse(src.substring(start, p));
    if (value == null || !value.isFinite) return null;
    return value;
  }
}
