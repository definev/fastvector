import 'dart:convert';
import 'dart:typed_data';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Compact unboxed storage for Lottie Bezier vertex/tangent arrays (`[[x,y], ...]`).
/// Replaces `N + 1` boxed `List`s and `2N` boxed `double`s with a single `Float32List`.
final class PackedPointList {
  PackedPointList(this.xy, this.offset, this.length);

  final Float32List xy;
  final int offset;
  final int length;
}

/// Compact zero-Map representation for Lottie property objects `{a, k, x}`.
final class PackedProp {
  PackedProp(this.a, this.k, this.x);

  final Object? a;
  final Object? k;
  final Object? x;
}

/// Compact zero-Map representation for Lottie easing handle objects `{x, y}`.
final class PackedEase {
  PackedEase(this.x, this.y);

  final Object? x;
  final Object? y;
}

/// Compact zero-Map representation for Lottie Bezier shape objects `{c, v, i, o}`.
final class PackedBezier {
  PackedBezier(
    this.c,
    this.v,
    this.i,
    this.o, {
    this.vxy,
    this.vOff = 0,
    this.ixy,
    this.iOff = 0,
    this.oxy,
    this.oOff = 0,
    this.pointCount = -1,
  });

  final Object? c;
  final Object? v;
  final Object? i;
  final Object? o;
  final Float32List? vxy;
  final int vOff;
  final Float32List? ixy;
  final int iOff;
  final Float32List? oxy;
  final int oOff;
  final int pointCount;
}

/// Compact zero-Map representation for Lottie keyframe objects
/// `{t, s, e, h, i: {x, y}, o: {x, y}, ti, to}`.
final class PackedKeyframe {
  PackedKeyframe({
    this.t,
    this.s,
    this.e,
    this.h,
    this.i,
    this.o,
    this.ti,
    this.to,
  });

  final Object? t;
  final Object? s;
  final Object? e;
  final Object? h;
  final Object? i;
  final Object? o;
  final Object? ti;
  final Object? to;
}

/// Lottie-specialized UTF-8 JSON parser.
///
/// Decodes UTF-8 JSON bytes directly without allocating an intermediate UTF-16
/// document string, interns common Lottie field names, packs Bezier `v`/`i`/`o`
/// `[[x, y], ...]` arrays into flat [PackedPointList] slabs, and packs flat
/// numeric arrays into unboxed `Float32List` / `Float64List` views.
final Expando<bool> _lottieExprHint = Expando<bool>('lottieExprHint');

/// Returns cached hint from [parseLottieJsonBytes] on whether [root] may
/// contain string expressions (`"x": "..."`), or null if unknown.
bool? lottieJsonMayHaveExpressions(Map<String, dynamic> root) =>
    _lottieExprHint[root];

@pragma('vm:prefer-inline')
bool _checkQuoteExprAt(Uint8List b, int i, int n) {
  var j = i + 1;
  // Conservatively bail out on unicode escapes (\u0078 etc.) inside keys.
  if (j + 1 < n && b[j] == 0x5C) return true;
  if (b[j] == 0x78 && j + 1 < n && b[j + 1] == 0x22) {
    j += 2;
    while (j < n &&
        (b[j] == 0x20 || b[j] == 0x09 || b[j] == 0x0A || b[j] == 0x0D)) {
      j++;
    }
    if (j < n && b[j] == 0x3A) {
      j++;
      while (j < n &&
          (b[j] == 0x20 || b[j] == 0x09 || b[j] == 0x0A || b[j] == 0x0D)) {
        j++;
      }
      if (j < n && b[j] == 0x22) return true;
    }
  }
  return false;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _scanQuotesRangeUnchecked(Uint8List b, int start, int limit, int n) {
  for (var i = start; i < limit; i++) {
    if (b[i] == 0x22 && _checkQuoteExprAt(b, i, n)) return true;
  }
  return false;
}

@pragma('vm:unsafe:no-bounds-checks')
@pragma('vm:unsafe:no-interrupts')
bool _scanQuotesSwarUnchecked(
  Uint8List b,
  Uint64List words,
  int wordCount,
  int head,
  int limit,
  int n,
) {
  // Every string expression ("x": "..." or "\u...") contains 'x' (0x78) or
  // '\' (0x5C), which are ~10x rarer in Lottie JSON than '"' (0x22).
  const xMask = (0x78787878 << 32) | 0x78787878;
  const sMask = (0x5C5C5C5C << 32) | 0x5C5C5C5C;
  const lo = (0x01010101 << 32) | 0x01010101;
  const hi = (0x80808080 << 32) | 0x80808080;
  var wi = 0;
  final end4 = wordCount - 3;
  while (wi < end4) {
    final v0 = words[wi];
    final v1 = words[wi + 1];
    final v2 = words[wi + 2];
    final v3 = words[wi + 3];
    final a0 = v0 ^ xMask;
    final a1 = v1 ^ xMask;
    final a2 = v2 ^ xMask;
    final a3 = v3 ^ xMask;
    final b0 = v0 ^ sMask;
    final b1 = v1 ^ sMask;
    final b2 = v2 ^ sMask;
    final b3 = v3 ^ sMask;
    final hx =
        (((a0 - lo) & ~a0) | ((a1 - lo) & ~a1)) |
        (((a2 - lo) & ~a2) | ((a3 - lo) & ~a3));
    final hs =
        (((b0 - lo) & ~b0) | ((b1 - lo) & ~b1)) |
        (((b2 - lo) & ~b2) | ((b3 - lo) & ~b3));
    if (((hx | hs) & hi) != 0) {
      final base = head + (wi << 3);
      final s = base > 0 ? base - 1 : 0;
      final chunkEnd = base + 32 < limit ? base + 32 : limit;
      if (_scanQuotesRangeUnchecked(b, s, chunkEnd, n)) return true;
    }
    wi += 4;
  }
  while (wi < wordCount) {
    final v = words[wi];
    final a = v ^ xMask;
    final s0 = v ^ sMask;
    if ((((a - lo) & ~a) | ((s0 - lo) & ~s0)) & hi != 0) {
      final base = head + (wi << 3);
      final s = base > 0 ? base - 1 : 0;
      final chunkEnd = base + 8 < limit ? base + 8 : limit;
      if (_scanQuotesRangeUnchecked(b, s, chunkEnd, n)) return true;
    }
    wi++;
  }
  return false;
}

bool scanBytesForStringExpression(Uint8List b) {
  final n = b.length;
  final limit = n - 4;
  if (limit <= 0) return false;
  if (!_isWeb && limit >= 32) {
    final head = (-b.offsetInBytes) & 7;
    final safeHead = head < limit ? head : limit;
    if (safeHead > 0 && _scanQuotesRangeUnchecked(b, 0, safeHead, n)) {
      return true;
    }
    final wordCount = (n - safeHead) >>> 3;
    if (wordCount > 0) {
      final words = b.buffer.asUint64List(
        b.offsetInBytes + safeHead,
        wordCount,
      );
      if (_scanQuotesSwarUnchecked(b, words, wordCount, safeHead, limit, n)) {
        return true;
      }
    }
    final tailStart = safeHead + (wordCount << 3);
    final safeTailStart = tailStart > 0 ? tailStart - 1 : 0;
    if (safeTailStart < limit &&
        _scanQuotesRangeUnchecked(b, safeTailStart, limit, n)) {
      return true;
    }
    return false;
  }
  return _scanQuotesRangeUnchecked(b, 0, limit, n);
}

Map<String, dynamic> parseLottieJsonBytes(
  Uint8List bytes, {
  bool skipUnusedNames = false,
}) => parseScannedLottieJsonBytes(
  bytes,
  skipUnusedNames: skipUnusedNames,
  mayExpr: scanBytesForStringExpression(bytes),
);

/// Internal entry for the streaming fallback. The hint must come from
/// [scanBytesForStringExpression] on the same, unchanged input.
Map<String, dynamic> parseScannedLottieJsonBytes(
  Uint8List bytes, {
  required bool skipUnusedNames,
  required bool mayExpr,
}) {
  final parser = _LottieUtf8JsonParser(
    bytes,
    skipNames: skipUnusedNames && !mayExpr,
  );
  final root = parser.parseRoot();
  if (root is! Map<String, dynamic>) {
    throw const FormatException('Expected JSON object at root');
  }
  _lottieExprHint[root] = mayExpr;
  return root;
}

final class _LottieUtf8JsonParser {
  _LottieUtf8JsonParser(this._b, {this.skipNames = false}) : _len = _b.length;

  static const int _maxDepth = 256;
  static const double _maxFloat32 = 3.4028234663852886e+38;

  final Uint8List _b;
  final int _len;
  final bool skipNames;
  int _pos = 0;
  int _depth = 0;

  static const _pow10 = <double>[
    1e0,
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
    1e13,
    1e14,
    1e15,
  ];

  // Reusable scratch buffer for growing packed arrays without extra intermediates.
  Float32List _f32Scratch = Float32List(256);
  Float64List _f64Scratch = Float64List(64);

  // Chunked point slab for PackedPointList: avoids thousands of tiny Float32List allocations.
  static const int _ptChunkCap = 2048;
  Float32List? _ptChunk;
  int _ptPos = 0;
  Float32List? _lastPtSlab;
  int _lastPtOff = 0;
  int _lastPtCnt = 0;

  // Per-document interning table for scalar PackedEase(double x, double y).
  final Map<int, Object> _easeIntern = <int, Object>{};
  final ByteData _easeBits = ByteData(8);

  int _hashDouble(double v) {
    _easeBits.setFloat64(0, v == 0.0 ? 0.0 : v, Endian.little);
    return (_easeBits.getUint32(0, Endian.little) * 0x9e3779b1) ^
        _easeBits.getUint32(4, Endian.little);
  }

  PackedEase _internEase(Object? x, Object? y) {
    if (x is double && y is double) {
      final h = (_hashDouble(x) * 0x01000193) ^ _hashDouble(y);
      final existing = _easeIntern[h];
      if (existing is PackedEase) {
        if (existing.x == x && existing.y == y) return existing;
        final created = PackedEase(x, y);
        _easeIntern[h] = <PackedEase>[existing, created];
        return created;
      } else if (existing is List<PackedEase>) {
        for (var i = 0; i < existing.length; i++) {
          final e = existing[i];
          if (e.x == x && e.y == y) return e;
        }
        final created = PackedEase(x, y);
        existing.add(created);
        return created;
      }
      final created = PackedEase(x, y);
      _easeIntern[h] = created;
      return created;
    }
    return PackedEase(x, y);
  }

  Object? parseRoot() {
    // Skip optional UTF-8 BOM.
    if (_len >= 3 && _b[0] == 0xEF && _b[1] == 0xBB && _b[2] == 0xBF) {
      _pos = 3;
    }
    _skipWs();
    final value = _parseValue(null);
    _skipWs();
    if (_pos != _len) {
      throw FormatException('Unexpected trailing character at $_pos');
    }
    return value;
  }

  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  void _skipWs() {
    final b = _b;
    final len = _len;
    var p = _pos;
    while (p < len) {
      final c = b[p];
      if (c != 0x20 && c != 0x09 && c != 0x0A && c != 0x0D) break;
      p++;
    }
    _pos = p;
  }

  Object? _parseValue(String? parentKey) {
    if (_pos >= _len) {
      throw FormatException('Unexpected end of JSON at $_pos');
    }
    final c = _b[_pos];
    if (c == 0x7B) return _parseObject(parentKey); // '{'
    if (c == 0x5B) return _parseArray(parentKey); // '['
    if (c == 0x22) {
      if (skipNames && parentKey == 'nm') {
        _skipStringValue();
        return '';
      }
      if (parentKey == 'ty' || parentKey == 'mode') {
        return _parseString(intern: true, internValues: true);
      }
      return _parseString(intern: false);
    }
    if (c == 0x74) return _parseTrue(); // 't'
    if (c == 0x66) return _parseFalse(); // 'f'
    if (c == 0x6E) return _parseNull(); // 'n'
    if ((c >= 0x30 && c <= 0x39) || c == 0x2D) return _parseNumber();
    throw FormatException('Unexpected byte $c at $_pos');
  }

  void _skipValue() {
    if (_pos >= _len) {
      throw FormatException('Unexpected end of JSON at $_pos');
    }
    final c = _b[_pos];
    if (c == 0x22) {
      _skipStringValue();
      return;
    }
    if ((c >= 0x30 && c <= 0x39) || c == 0x2D) {
      _parseNumber();
      return;
    }
    if (c == 0x74) {
      _parseTrue();
      return;
    }
    if (c == 0x66) {
      _parseFalse();
      return;
    }
    if (c == 0x6E) {
      _parseNull();
      return;
    }
    if (c == 0x5B) {
      if (++_depth > _maxDepth) {
        throw FormatException('JSON nesting depth exceeds $_maxDepth at $_pos');
      }
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x5D) {
        _pos++;
        _depth--;
        return;
      }
      while (true) {
        _skipValue();
        _skipWs();
        if (_pos >= _len) throw FormatException('Unterminated array at $_pos');
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x5D) {
          _pos++;
          _depth--;
          return;
        }
        throw FormatException('Expected "," or "]" at $_pos');
      }
    }
    if (c == 0x7B) {
      if (++_depth > _maxDepth) {
        throw FormatException('JSON nesting depth exceeds $_maxDepth at $_pos');
      }
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x7D) {
        _pos++;
        _depth--;
        return;
      }
      while (true) {
        if (_pos >= _len || _b[_pos] != 0x22) {
          throw FormatException('Expected object key at $_pos');
        }
        _skipStringValue();
        _skipWs();
        if (_pos >= _len || _b[_pos] != 0x3A) {
          throw FormatException('Expected ":" at $_pos');
        }
        _pos++;
        _skipWs();
        _skipValue();
        _skipWs();
        if (_pos >= _len) throw FormatException('Unterminated object at $_pos');
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          _depth--;
          return;
        }
        throw FormatException('Expected "," or "}" at $_pos');
      }
    }
    throw FormatException('Unexpected byte $c at $_pos');
  }

  Map<String, dynamic> _finishMap(Map<String, dynamic> map) {
    while (true) {
      if (_pos >= _len) {
        throw FormatException('Unterminated object at $_pos');
      }
      final sep = _b[_pos];
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        return map;
      }
      if (sep != 0x2C) {
        throw FormatException('Expected "," or "}" at $_pos');
      }
      _pos++;
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x22) {
        throw FormatException('Expected object key at $_pos');
      }
      final key = _parseString(intern: true);
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      if (skipNames &&
          (key == 'nm' || key == 'ix' || key == 'np' || key == 'cix')) {
        _skipValue();
      } else {
        map[key] = _parseValue(key);
      }
      _skipWs();
    }
  }

  Object _parseEaseOrMap() {
    Object? x, y;
    var hasX = false, hasY = false;
    while (true) {
      if (_pos >= _len || _b[_pos] != 0x22) {
        throw FormatException('Expected object key at $_pos');
      }
      final key = _parseString(intern: true);
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      final val = _parseValue(key == 'x' || key == 'y' ? '_easeXY' : key);
      _skipWs();
      if (key == 'x') {
        x = val;
        hasX = true;
      } else if (key == 'y') {
        y = val;
        hasY = true;
      } else {
        final map = <String, dynamic>{};
        if (hasX) map['x'] = x;
        if (hasY) map['y'] = y;
        map[key] = val;
        return _finishMap(map);
      }
      if (_pos >= _len) throw FormatException('Unterminated object at $_pos');
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        return _internEase(x, y);
      }
      throw FormatException('Expected "," or "}" at $_pos');
    }
  }

  Object _parseBezierOrMap([String? firstKey]) {
    Object? c, v, i, o;
    Float32List? vxy, ixy, oxy;
    var vOff = 0, iOff = 0, oOff = 0;
    var vCnt = -1, iCnt = -1, oCnt = -1;
    var hasC = false, hasV = false, hasI = false, hasO = false;
    var pendingKey = firstKey;
    while (true) {
      final String key;
      if (pendingKey != null) {
        key = pendingKey;
        pendingKey = null;
      } else {
        if (_pos >= _len || _b[_pos] != 0x22) {
          throw FormatException('Expected object key at $_pos');
        }
        key = _parseString(intern: true);
      }
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      if ((key == 'v' || key == 'i' || key == 'o') &&
          _pos < _len &&
          _b[_pos] == 0x5B) {
        final startPos = _pos;
        if (++_depth > _maxDepth) {
          throw FormatException(
            'JSON nesting depth exceeds $_maxDepth at $_pos',
          );
        }
        _pos++;
        _skipWs();
        if (_pos < _len && _b[_pos] == 0x5B) {
          if (_tryParsePackedPointsRaw()) {
            _depth--;
            final slab = _lastPtSlab!;
            final off = _lastPtOff;
            final cnt = _lastPtCnt;
            if (key == 'v') {
              vxy = slab;
              vOff = off;
              vCnt = cnt;
              hasV = true;
            } else if (key == 'i') {
              ixy = slab;
              iOff = off;
              iCnt = cnt;
              hasI = true;
            } else {
              oxy = slab;
              oOff = off;
              oCnt = cnt;
              hasO = true;
            }
            _skipWs();
            if (_pos >= _len) {
              throw FormatException('Unterminated object at $_pos');
            }
            final sep = _b[_pos];
            if (sep == 0x2C) {
              _pos++;
              _skipWs();
              continue;
            }
            if (sep == 0x7D) {
              _pos++;
              _depth--;
              if (vxy != null &&
                  ixy != null &&
                  oxy != null &&
                  vCnt == iCnt &&
                  vCnt == oCnt) {
                return PackedBezier(
                  c,
                  null,
                  null,
                  null,
                  vxy: vxy,
                  vOff: vOff,
                  ixy: ixy,
                  iOff: iOff,
                  oxy: oxy,
                  oOff: oOff,
                  pointCount: vCnt,
                );
              }
              return PackedBezier(
                c,
                v ?? (vxy != null ? PackedPointList(vxy, vOff, vCnt) : null),
                i ?? (ixy != null ? PackedPointList(ixy, iOff, iCnt) : null),
                o ?? (oxy != null ? PackedPointList(oxy, oOff, oCnt) : null),
              );
            }
            throw FormatException('Expected "," or "}" at $_pos');
          }
        }
        _depth--;
        _pos = startPos;
      }
      final val = _parseValue(key);
      _skipWs();
      if (key == 'c') {
        c = val;
        hasC = true;
      } else if (key == 'v') {
        v = val;
        hasV = true;
      } else if (key == 'i') {
        i = val;
        hasI = true;
      } else if (key == 'o') {
        o = val;
        hasO = true;
      } else {
        final map = <String, dynamic>{};
        if (hasC) map['c'] = c;
        if (hasV) {
          map['v'] =
              v ?? (vxy != null ? PackedPointList(vxy, vOff, vCnt) : null);
        }
        if (hasI) {
          map['i'] =
              i ?? (ixy != null ? PackedPointList(ixy, iOff, iCnt) : null);
        }
        if (hasO) {
          map['o'] =
              o ?? (oxy != null ? PackedPointList(oxy, oOff, oCnt) : null);
        }
        map[key] = val;
        return _finishMap(map);
      }
      if (_pos >= _len) throw FormatException('Unterminated object at $_pos');
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        if (vxy != null &&
            ixy != null &&
            oxy != null &&
            vCnt == iCnt &&
            vCnt == oCnt) {
          return PackedBezier(
            c,
            null,
            null,
            null,
            vxy: vxy,
            vOff: vOff,
            ixy: ixy,
            iOff: iOff,
            oxy: oxy,
            oOff: oOff,
            pointCount: vCnt,
          );
        }
        return PackedBezier(
          c,
          v ?? (vxy != null ? PackedPointList(vxy, vOff, vCnt) : null),
          i ?? (ixy != null ? PackedPointList(ixy, iOff, iCnt) : null),
          o ?? (oxy != null ? PackedPointList(oxy, oOff, oCnt) : null),
        );
      }
      throw FormatException('Expected "," or "}" at $_pos');
    }
  }

  Object _parseKeyframeOrMap() {
    Object? t, s, e, h, iv, ov, ti, to;
    var hasT = false,
        hasS = false,
        hasE = false,
        hasH = false,
        hasI = false,
        hasO = false,
        hasTi = false,
        hasTo = false;
    while (true) {
      if (_pos >= _len || _b[_pos] != 0x22) {
        throw FormatException('Expected object key at $_pos');
      }
      final key = _parseString(intern: true);
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      if (key == 'n') {
        _skipValue();
      } else {
        final val = _parseValue(key == 'i' || key == 'o' ? '_ease' : key);
        if (key == 't') {
          t = val;
          hasT = true;
        } else if (key == 's') {
          s = val;
          hasS = true;
        } else if (key == 'e') {
          e = val;
          hasE = true;
        } else if (key == 'h') {
          h = val;
          hasH = true;
        } else if (key == 'i') {
          iv = val;
          hasI = true;
        } else if (key == 'o') {
          ov = val;
          hasO = true;
        } else if (key == 'ti') {
          ti = val;
          hasTi = true;
        } else if (key == 'to') {
          to = val;
          hasTo = true;
        } else {
          final map = <String, dynamic>{};
          if (hasT) map['t'] = t;
          if (hasS) map['s'] = s;
          if (hasE) map['e'] = e;
          if (hasH) map['h'] = h;
          if (hasI) map['i'] = iv;
          if (hasO) map['o'] = ov;
          if (hasTi) map['ti'] = ti;
          if (hasTo) map['to'] = to;
          map[key] = val;
          _skipWs();
          return _finishMap(map);
        }
      }
      _skipWs();
      if (_pos >= _len) throw FormatException('Unterminated object at $_pos');
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        return PackedKeyframe(
          t: t,
          s: s,
          e: e,
          h: h,
          i: iv,
          o: ov,
          ti: ti,
          to: to,
        );
      }
      throw FormatException('Expected "," or "}" at $_pos');
    }
  }

  Object _parsePropOrMap(String firstKey) {
    Object? a, k, x, lVal;
    var hasA = false, hasK = false, hasX = false, hasL = false;
    var key = firstKey;
    while (true) {
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      if (key == 'ix') {
        _skipValue();
      } else {
        final val = _parseValue(key);
        if (key == 'a') {
          a = val;
          hasA = true;
        } else if (key == 'k') {
          k = val;
          hasK = true;
        } else if (key == 'x') {
          x = val;
          hasX = true;
        } else if (key == 'l') {
          lVal = val;
          hasL = true;
        } else {
          final map = <String, dynamic>{};
          if (hasA) map['a'] = a;
          if (hasK) map['k'] = k;
          if (hasX) map['x'] = x;
          if (hasL) map['l'] = lVal;
          if (!(skipNames && (key == 'nm' || key == 'np' || key == 'cix'))) {
            map[key] = val;
          }
          _skipWs();
          return _finishMap(map);
        }
      }
      _skipWs();
      if (_pos >= _len) throw FormatException('Unterminated object at $_pos');
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        if (_pos >= _len || _b[_pos] != 0x22) {
          throw FormatException('Expected object key at $_pos');
        }
        key = _parseString(intern: true);
        continue;
      }
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        if (hasK) return PackedProp(a, k, x);
        final map = <String, dynamic>{};
        if (hasA) map['a'] = a;
        if (hasX) map['x'] = x;
        if (hasL) map['l'] = lVal;
        return map;
      }
      throw FormatException('Expected "," or "}" at $_pos');
    }
  }

  Object _parseObject(String? parentKey) {
    if (++_depth > _maxDepth) {
      throw FormatException('JSON nesting depth exceeds $_maxDepth at $_pos');
    }
    _pos++; // '{'
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x7D) {
      _pos++;
      _depth--;
      return <String, dynamic>{};
    }

    // Slot IDs are user data, even when they look like metadata or track keys.
    if (skipNames && parentKey != 'slots') {
      if (parentKey == '_kf') return _parseKeyframeOrMap();
      if (parentKey == '_bez') return _parseBezierOrMap();
      if (parentKey == '_ease') return _parseEaseOrMap();
      if (parentKey == 'k') {
        if (_pos >= _len || _b[_pos] != 0x22) {
          throw FormatException('Expected object key at $_pos');
        }
        final firstKey = _parseString(intern: true);
        if (firstKey == 'a' ||
            firstKey == 'k' ||
            firstKey == 'ix' ||
            firstKey == 'l') {
          return _parsePropOrMap(firstKey);
        }
        if (firstKey == 'c' ||
            firstKey == 'v' ||
            firstKey == 'i' ||
            firstKey == 'o') {
          return _parseBezierOrMap(firstKey);
        }
        _skipWs();
        if (_pos >= _len || _b[_pos] != 0x3A) {
          throw FormatException('Expected ":" at $_pos');
        }
        _pos++;
        _skipWs();
        final map = <String, dynamic>{};
        if (firstKey == 'nm' || firstKey == 'np' || firstKey == 'cix') {
          _skipValue();
        } else {
          map[firstKey] = _parseValue(firstKey);
        }
        _skipWs();
        return _finishMap(map);
      }
      if (parentKey != null) {
        if (_pos >= _len || _b[_pos] != 0x22) {
          throw FormatException('Expected object key at $_pos');
        }
        final firstKey = _parseString(intern: true);
        if (firstKey == 'a' ||
            firstKey == 'k' ||
            firstKey == 'ix' ||
            firstKey == 'l') {
          return _parsePropOrMap(firstKey);
        }
        _skipWs();
        if (_pos >= _len || _b[_pos] != 0x3A) {
          throw FormatException('Expected ":" at $_pos');
        }
        _pos++;
        _skipWs();
        final map = <String, dynamic>{};
        if (firstKey == 'nm' || firstKey == 'np' || firstKey == 'cix') {
          _skipValue();
        } else {
          map[firstKey] = _parseValue(firstKey);
        }
        _skipWs();
        return _finishMap(map);
      }
    }

    final map = <String, dynamic>{};
    while (true) {
      if (_pos >= _len || _b[_pos] != 0x22) {
        throw FormatException('Expected object key at $_pos');
      }
      final key = _parseString(intern: true);
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x3A) {
        throw FormatException('Expected ":" at $_pos');
      }
      _pos++;
      _skipWs();
      if (skipNames &&
          parentKey != 'slots' &&
          (key == 'nm' || key == 'ix' || key == 'np' || key == 'cix')) {
        _skipValue();
      } else {
        map[key] = _parseValue(parentKey == 'slots' ? null : key);
      }
      _skipWs();
      if (_pos >= _len) {
        throw FormatException('Unterminated object at $_pos');
      }
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x7D) {
        _pos++;
        _depth--;
        return map;
      }
      throw FormatException('Expected "," or "}" at $_pos');
    }
  }

  Object _parseArray(String? parentKey) {
    if (++_depth > _maxDepth) {
      throw FormatException('JSON nesting depth exceeds $_maxDepth at $_pos');
    }
    final startPos = _pos;
    _pos++; // '['
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      _depth--;
      return <dynamic>[];
    }

    // Fast path 1: Bezier 2D point list `[[x0,y0], [x1,y1], ...]` under v/i/o.
    if ((parentKey == 'v' || parentKey == 'i' || parentKey == 'o') &&
        _pos < _len &&
        _b[_pos] == 0x5B) {
      final packed = _tryParsePackedPoints();
      if (packed != null) {
        _depth--;
        return packed;
      }
      // Fallback to generic array parser on malformed/unexpected shape data.
      _pos = startPos + 1;
      _skipWs();
    }

    // Fast path 2: Flat numeric array `[n0, n1, ...]` (coordinates, colors,
    // easing tuples, gradient stops, tangents).
    final firstByte = _pos < _len ? _b[_pos] : 0;
    if ((firstByte >= 0x30 && firstByte <= 0x39) || firstByte == 0x2D) {
      final numeric = _tryParseNumericArray(
        preferFloat32:
            parentKey == 'k' ||
            parentKey == 's' ||
            parentKey == 'e' ||
            parentKey == 'to' ||
            parentKey == 'ti',
        unwrapSingle: parentKey == '_easeXY',
      );
      if (numeric != null) {
        _depth--;
        return numeric;
      }
      _pos = startPos + 1;
      _skipWs();
    }

    final elemKey = parentKey == 'k'
        ? '_kf'
        : (parentKey == 's' || parentKey == 'e' ? '_bez' : null);
    final list = <dynamic>[];
    while (true) {
      list.add(_parseValue(elemKey));
      _skipWs();
      if (_pos >= _len) {
        throw FormatException('Unterminated array at $_pos');
      }
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        _depth--;
        return list;
      }
      throw FormatException('Expected "," or "]" at $_pos');
    }
  }

  bool _tryParsePackedPointsRaw() {
    var count = 0;
    var buf = _f32Scratch;
    final b = _b;
    final len = _len;
    while (true) {
      if (_pos >= len || b[_pos] != 0x5B) return false; // '['
      _pos++;
      _skipWs();
      final x = _tryParseDoubleFast();
      if (x == null || x.abs() > _maxFloat32) return false;
      _skipWs();
      if (_pos >= len || b[_pos] != 0x2C) return false; // ','
      _pos++;
      _skipWs();
      final y = _tryParseDoubleFast();
      if (y == null || y.abs() > _maxFloat32) return false;
      _skipWs();
      if (_pos >= len || b[_pos] != 0x5D) return false; // ']'
      _pos++;

      final idx = count * 2;
      if (idx + 2 > buf.length) {
        final next = Float32List(buf.length * 2);
        next.setRange(0, idx, buf);
        buf = _f32Scratch = next;
      }
      buf[idx] = x;
      buf[idx + 1] = y;
      count++;

      _skipWs();
      if (_pos >= len) return false;
      final sep = b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        final need = count * 2;
        if (need <= _ptChunkCap) {
          var chunk = _ptChunk;
          if (chunk == null || _ptPos + need > _ptChunkCap) {
            chunk = _ptChunk = Float32List(_ptChunkCap);
            _ptPos = 0;
          }
          final off = _ptPos;
          chunk.setRange(off, off + need, buf);
          _ptPos = off + need;
          _lastPtSlab = chunk;
          _lastPtOff = off;
          _lastPtCnt = count;
          return true;
        }
        final out = Float32List(need);
        out.setRange(0, need, buf);
        _lastPtSlab = out;
        _lastPtOff = 0;
        _lastPtCnt = count;
        return true;
      }
      return false;
    }
  }

  PackedPointList? _tryParsePackedPoints() {
    if (!_tryParsePackedPointsRaw()) return null;
    return PackedPointList(_lastPtSlab!, _lastPtOff, _lastPtCnt);
  }

  Object? _tryParseNumericArray({
    required bool preferFloat32,
    bool unwrapSingle = false,
  }) {
    var count = 0;
    var buf64 = _f64Scratch;
    final b = _b;
    final len = _len;
    while (true) {
      final v = _tryParseDoubleFast();
      if (v == null) return null;
      if (count >= buf64.length) {
        final next = Float64List(buf64.length * 2);
        next.setRange(0, count, buf64);
        buf64 = _f64Scratch = next;
      }
      buf64[count++] = v;
      _skipWs();
      if (_pos >= len) return null;
      final sep = b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        if (unwrapSingle && count == 1) {
          return buf64[0];
        }
        if (preferFloat32) {
          var allFloat32 = true;
          for (var i = 0; i < count; i++) {
            if (buf64[i].abs() > _maxFloat32) {
              allFloat32 = false;
              break;
            }
          }
          if (allFloat32) {
            final out = Float32List(count);
            for (var i = 0; i < count; i++) {
              out[i] = buf64[i];
            }
            return out;
          }
        }
        final out = Float64List(count);
        out.setRange(0, count, buf64);
        return out;
      }
      return null;
    }
  }

  /// Fast unboxed double parser for numeric array fast paths.
  /// Returns null (without throwing) if the token is not a valid JSON number.
  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  double? _tryParseDoubleFast() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p >= len) return null;
    final start = p;
    var neg = false;
    if (b[p] == 0x2D) {
      neg = true;
      p++;
      if (p >= len) return null;
    }
    final first = b[p];
    if (first < 0x30 || first > 0x39) return null;
    var mantissa = 0;
    var digits = 0;
    if (first == 0x30) {
      p++;
      if (p < len && b[p] >= 0x30 && b[p] <= 0x39) return null;
    } else {
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 15) {
          mantissa = mantissa * 10 + d;
        }
        digits++;
        p++;
      }
    }
    var fracDigits = 0;
    var overflow = digits > 15;
    if (p < len && b[p] == 0x2E) {
      p++;
      final fracStart = p;
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 15) {
          mantissa = mantissa * 10 + d;
          fracDigits++;
        } else {
          overflow = true;
        }
        digits++;
        p++;
      }
      if (p == fracStart) return null;
    }
    if (p < len && (b[p] == 0x65 || b[p] == 0x45)) {
      // Scientific notation: scan full token and use exact double.parse.
      p++;
      if (p < len && (b[p] == 0x2B || b[p] == 0x2D)) p++;
      final expStart = p;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
      if (p == expStart) return null;
      final value = double.tryParse(String.fromCharCodes(b, start, p));
      if (value == null || !value.isFinite) return null;
      _pos = p;
      return value;
    }
    if (overflow) {
      final value = double.tryParse(String.fromCharCodes(b, start, p));
      if (value == null || !value.isFinite) return null;
      _pos = p;
      return value;
    }
    _pos = p;
    final value = fracDigits == 0
        ? mantissa.toDouble()
        : mantissa / _pow10[fracDigits];
    return neg ? -value : value;
  }

  num _parseNumber() {
    final b = _b;
    final len = _len;
    var p = _pos;
    final start = p;
    var neg = false;
    if (b[p] == 0x2D) {
      neg = true;
      p++;
      if (p >= len) throw FormatException('Invalid number at $start');
    }
    final first = b[p];
    if (first < 0x30 || first > 0x39) {
      throw FormatException('Invalid number at $start');
    }
    var intVal = 0;
    var digits = 0;
    if (first == 0x30) {
      p++;
      if (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        throw FormatException('Leading zero in number at $start');
      }
    } else {
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 15) intVal = intVal * 10 + d;
        digits++;
        p++;
      }
    }
    var isFloat = false;
    var fracDigits = 0;
    var overflow = digits > 15;
    if (p < len && b[p] == 0x2E) {
      isFloat = true;
      p++;
      final fracStart = p;
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 15) {
          intVal = intVal * 10 + d;
          fracDigits++;
        } else {
          overflow = true;
        }
        digits++;
        p++;
      }
      if (p == fracStart) throw FormatException('Invalid fraction at $start');
    }
    if (p < len && (b[p] == 0x65 || b[p] == 0x45)) {
      isFloat = true;
      overflow = true;
      p++;
      if (p < len && (b[p] == 0x2B || b[p] == 0x2D)) p++;
      final expStart = p;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
      if (p == expStart) throw FormatException('Invalid exponent at $start');
    }
    _pos = p;
    if (!isFloat && !overflow) {
      if (neg && intVal == 0) return -0.0;
      return neg ? -intVal : intVal;
    }
    if (overflow) {
      final str = String.fromCharCodes(b, start, p);
      if (isFloat) {
        final value = double.parse(str);
        if (!value.isFinite) {
          throw FormatException('Non-finite JSON number at $start');
        }
        return value;
      }
      final parsedInt = int.tryParse(str);
      if (parsedInt != null) return parsedInt;
      final parsedDouble = double.parse(str);
      if (!parsedDouble.isFinite) {
        throw FormatException('Non-finite JSON number at $start');
      }
      return parsedDouble;
    }
    final value = fracDigits == 0
        ? intVal.toDouble()
        : intVal / _pow10[fracDigits];
    return neg ? -value : value;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  void _skipStringValue() {
    final b = _b;
    final len = _len;
    _pos++; // '"'
    final start = _pos;
    var p = start;
    while (p < len) {
      final c = b[p];
      if (c == 0x22) {
        _pos = p + 1;
        return;
      }
      if (c == 0x5C) {
        _parseEscapedString(start - 1);
        return;
      }
      if (c < 0x20) {
        throw FormatException('Unescaped control character in string at $p');
      }
      p++;
    }
    throw FormatException('Unterminated string at $start');
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  String _parseString({required bool intern, bool internValues = false}) {
    final b = _b;
    final len = _len;
    _pos++; // '"'
    final start = _pos;
    var p = start;
    var highBits = 0;
    while (p < len) {
      final c = b[p];
      if (c == 0x22) {
        _pos = p + 1;
        final strLen = p - start;
        if (strLen == 0) return '';
        final ascii = (highBits & 0x80) == 0;
        if (intern && ascii) {
          final hit = internValues
              ? _internValue(b, start, strLen)
              : _internKey(b, start, strLen);
          if (hit != null) return hit;
        }
        if (ascii) {
          return String.fromCharCodes(b, start, p);
        }
        return utf8.decode(Uint8List.sublistView(b, start, p));
      }
      if (c == 0x5C) {
        // Escaped string: delegate to Dart's exact JSON string decoder on the
        // minimal raw slice to guarantee full RFC 8259 / surrogate parity.
        return _parseEscapedString(start - 1);
      }
      if (c < 0x20) {
        throw FormatException('Unescaped control character in string at $p');
      }
      highBits |= c;
      p++;
    }
    throw FormatException('Unterminated string at $start');
  }

  static String? _internValue(Uint8List b, int s, int len) {
    if (len == 1) {
      return switch (b[s]) {
        0x61 => 'a',
        0x73 => 's',
        0x69 => 'i',
        0x6E => 'n',
        0x66 => 'f',
        0x64 => 'd',
        _ => null,
      };
    }
    if (len == 2) {
      final pair = (b[s] << 8) | b[s + 1];
      return switch (pair) {
        0x666C => 'fl',
        0x7374 => 'st',
        0x6766 => 'gf',
        0x6773 => 'gs',
        0x7368 => 'sh',
        0x7263 => 'rc',
        0x656C => 'el',
        0x7372 => 'sr',
        0x6772 => 'gr',
        0x7472 => 'tr',
        0x746D => 'tm',
        0x7270 => 'rp',
        0x6D6D => 'mm',
        0x7264 => 'rd',
        _ => null,
      };
    }
    return null;
  }

  String _parseEscapedString(int quoteStart) {
    final b = _b;
    final len = _len;
    var p = quoteStart + 1;
    while (p < len) {
      final c = b[p];
      if (c == 0x5C) {
        p += 2;
        continue;
      }
      if (c == 0x22) {
        _pos = p + 1;
        final raw = utf8.decode(Uint8List.sublistView(b, quoteStart, _pos));
        return jsonDecode(raw) as String;
      }
      p++;
    }
    throw FormatException('Unterminated escaped string at $quoteStart');
  }

  bool _parseTrue() {
    if (_pos + 4 <= _len &&
        _b[_pos + 1] == 0x72 &&
        _b[_pos + 2] == 0x75 &&
        _b[_pos + 3] == 0x65) {
      _pos += 4;
      return true;
    }
    throw FormatException('Invalid token at $_pos');
  }

  bool _parseFalse() {
    if (_pos + 5 <= _len &&
        _b[_pos + 1] == 0x61 &&
        _b[_pos + 2] == 0x6C &&
        _b[_pos + 3] == 0x73 &&
        _b[_pos + 4] == 0x65) {
      _pos += 5;
      return false;
    }
    throw FormatException('Invalid token at $_pos');
  }

  Null _parseNull() {
    if (_pos + 4 <= _len &&
        _b[_pos + 1] == 0x75 &&
        _b[_pos + 2] == 0x6C &&
        _b[_pos + 3] == 0x6C) {
      _pos += 4;
      return null;
    }
    throw FormatException('Invalid token at $_pos');
  }

  static String? _internKey(Uint8List b, int s, int len) {
    if (len == 1) {
      return switch (b[s]) {
        0x76 => 'v',
        0x69 => 'i',
        0x6F => 'o',
        0x63 => 'c',
        0x74 => 't',
        0x73 => 's',
        0x65 => 'e',
        0x61 => 'a',
        0x6B => 'k',
        0x78 => 'x',
        0x79 => 'y',
        0x70 => 'p',
        0x72 => 'r',
        0x77 => 'w',
        0x68 => 'h',
        0x64 => 'd',
        0x67 => 'g',
        0x6C => 'l',
        0x6E => 'n',
        0x6D => 'm',
        _ => null,
      };
    }
    if (len == 2) {
      final pair = (b[s] << 8) | b[s + 1];
      return switch (pair) {
        0x7479 => 'ty',
        0x6E6D => 'nm',
        0x6D6E => 'mn',
        0x6978 => 'ix',
        0x6B73 => 'ks',
        0x6974 => 'it',
        0x746F => 'to',
        0x7469 => 'ti',
        0x6864 => 'hd',
        0x626D => 'bm',
        0x7474 => 'tt',
        0x7464 => 'td',
        0x7470 => 'tp',
        0x6970 => 'ip',
        0x6F70 => 'op',
        0x6672 => 'fr',
        0x7374 => 'st',
        0x7372 => 'sr',
        0x746D => 'tm',
        0x6566 => 'ef',
        0x7379 => 'sy',
        0x7074 => 'pt',
        0x6C63 => 'lc',
        0x6C6A => 'lj',
        0x6D6C => 'ml',
        0x6D6D => 'mm',
        0x6972 => 'ir',
        0x6973 => 'is',
        0x6F72 => 'or',
        0x6F73 => 'os',
        0x7377 => 'sw',
        0x7368 => 'sh',
        0x7363 => 'sc',
        0x616F => 'ao',
        0x636C => 'cl',
        0x6C6E => 'ln',
        0x6E70 => 'np',
        0x656E => 'en',
        0x6964 => 'id',
        0x736B => 'sk',
        0x7361 => 'sa',
        0x6368 => 'ch',
        0x6E6F => 'no',
        _ => null,
      };
    }
    if (len == 3) {
      final tri = (b[s] << 16) | (b[s + 1] << 8) | b[s + 2];
      return switch (tri) {
        0x646464 => 'ddd',
        0x696E64 => 'ind',
        0x636978 => 'cix',
        0x696E76 => 'inv',
        0x6D6C32 => 'ml2',
        0x746773 => 'tgs',
        _ => null,
      };
    }
    if (len == 6 && b[s] == 0x6C && b[s + 1] == 0x61 && b[s + 5] == 0x73) {
      if (b[s + 2] == 0x79 && b[s + 3] == 0x65 && b[s + 4] == 0x72) {
        return 'layers';
      }
    }
    if (len == 6 && b[s] == 0x73 && b[s + 1] == 0x68 && b[s + 5] == 0x73) {
      if (b[s + 2] == 0x61 && b[s + 3] == 0x70 && b[s + 4] == 0x65) {
        return 'shapes';
      }
    }
    if (len == 6 && b[s] == 0x61 && b[s + 1] == 0x73 && b[s + 5] == 0x73) {
      if (b[s + 2] == 0x73 && b[s + 3] == 0x65 && b[s + 4] == 0x74) {
        return 'assets';
      }
    }
    if (len == 6 && b[s] == 0x70 && b[s + 1] == 0x61 && b[s + 5] == 0x74) {
      if (b[s + 2] == 0x72 && b[s + 3] == 0x65 && b[s + 4] == 0x6E) {
        return 'parent';
      }
    }
    if (len == 5 && b[s] == 0x72 && b[s + 1] == 0x65 && b[s + 4] == 0x64) {
      if (b[s + 2] == 0x66 && b[s + 3] == 0x49) return 'refId';
    }
    if (len == 4 &&
        b[s] == 0x6D &&
        b[s + 1] == 0x6F &&
        b[s + 2] == 0x64 &&
        b[s + 3] == 0x65) {
      return 'mode';
    }
    return null;
  }
}
