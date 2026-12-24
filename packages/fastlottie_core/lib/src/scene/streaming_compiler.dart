part of '../renderer/raster_core.dart';

/// Sentinel exception for cleanly falling back from the zero-DOM streaming
/// compiler to the full DOM parser + `_Compiler` (for expressions, rare
/// features, lenient warnings, or exact `_JsonPath` error reporting).
final class _StreamingBailout implements Exception {
  const _StreamingBailout();
}

const _StreamingBailout _streamBail = _StreamingBailout();

/// Attempts to compile UTF-8 Lottie JSON bytes directly into a [RasterScene]
/// without allocating intermediate `Map`, `List`, `Packed*`, or `_JsonPath`
/// DOM objects. Returns `null` to trigger fallback to `parseLottieJsonBytes` +
/// `RasterScene.compile` on any unsupported/rare feature or malformed input.
RasterScene? _tryCompileLottieBytesStreaming(
  Uint8List utf8Json,
  FastLottieOptions options, {
  Map<String, Uint8List> bundleImages = const <String, Uint8List>{},
}) {
  final reader = _StreamingLottieCompiler(
    utf8Json,
    options,
    bundleImages: bundleImages,
  );
  try {
    final comp = reader.compileRoot();
    return RasterScene._(comp);
  } on _StreamingBailout {
    return null;
  } on FormatException {
    return null;
  }
}

final class _StreamingAsset {
  _StreamingAsset({
    required this.layersPos,
    required this.ip,
    required this.op,
    required this.fr,
    required this.hasIp,
    required this.hasOp,
    required this.hasFr,
    this.w = 0.0,
    this.h = 0.0,
    this.dir = '',
    this.pathPos = -1,
  });

  final int layersPos;
  final double ip;
  final double op;
  final double fr;
  final bool hasIp;
  final bool hasOp;
  final bool hasFr;
  final double w;
  final double h;
  final String dir;
  final int pathPos;
}

final class _StreamingLottieCompiler {
  _StreamingLottieCompiler(
    this._b,
    this.options, {
    this.bundleImages = const <String, Uint8List>{},
  }) : _len = _b.length;

  static const int _maxDepth = 256;
  static const double _maxFloat32 = Track.maxFiniteFloat32;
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
    1e16,
  ];

  final Uint8List _b;
  final int _len;
  final FastLottieOptions options;
  final Map<String, Uint8List> bundleImages;
  final Map<String, LottieImageAsset> _compiledImages =
      <String, LottieImageAsset>{};
  int _pos = 0;
  int _depth = 0;

  // Shared command budget across root + precomps.
  int _budget = 1;

  // Reusable scratch buffers across the entire compilation (0 per-track allocs).
  Float32List _f32Scratch = Float32List(256);
  // Only the optional Z component needs comparison before Float32 rounding.
  double _sampleZ = 0;
  final Float64List _oxScratch = Float64List(8);
  final Float64List _oyScratch = Float64List(8);
  final Float64List _ixScratch = Float64List(8);
  final Float64List _iyScratch = Float64List(8);
  Float64List _easeScratch = Float64List(32);

  // Asset table & precomp template cache.
  final Map<String, _StreamingAsset> _assets = <String, _StreamingAsset>{};
  final Map<(String, double, double, double, double), _Compiler> _precomps =
      <(String, double, double, double, double), _Compiler>{};
  final Set<String> _precompStack = <String>{};

  // Current active _Compiler being populated.
  _Compiler? _activeComp;
  _Compiler get _comp => _activeComp!;

  void _charge(int count) {
    _comp.commands += count;
    _budget += count;
    if (_budget > _Compiler._maxCompiledCommands) {
      throw _streamBail;
    }
  }

  // ---------------------------------------------------------------------------
  // Low-level UTF-8 JSON scanner (zero heap allocations)
  // ---------------------------------------------------------------------------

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

  @pragma('vm:prefer-inline')
  void _expectByte(int code) {
    if (_pos >= _len || _b[_pos] != code) throw _streamBail;
    _pos++;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  void _skipString() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p >= len || b[p] != 0x22) throw _streamBail;
    p++;
    while (p < len) {
      final c = b[p++];
      if (c == 0x22) {
        _pos = p;
        return;
      }
      if (c == 0x5C) {
        if (p >= len) throw _streamBail;
        p++;
      } else if (c < 0x20) {
        throw _streamBail;
      }
    }
    throw _streamBail;
  }

  /// Reads a JSON string key bounds `[start, end)` without allocating a String.
  /// Bails on backslash escapes inside keys.
  @pragma('vm:prefer-inline')
  int _readKeyStart() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p >= len || b[p] != 0x22) throw _streamBail;
    return p + 1;
  }

  @pragma('vm:prefer-inline')
  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  int _readKeyEnd(int start) {
    final b = _b;
    final len = _len;
    var p = start;
    while (p < len) {
      final c = b[p];
      if (c == 0x22) {
        _pos = p + 1;
        return p;
      }
      if (c == 0x5C || c < 0x20) throw _streamBail;
      p++;
    }
    throw _streamBail;
  }

  @pragma('vm:prefer-inline')
  bool _keyEq1(int s, int e, int c0) => (e - s) == 1 && _b[s] == c0;

  @pragma('vm:prefer-inline')
  bool _keyEq2(int s, int e, int c0, int c1) =>
      (e - s) == 2 && _b[s] == c0 && _b[s + 1] == c1;

  @pragma('vm:prefer-inline')
  bool _keyEq3(int s, int e, int c0, int c1, int c2) =>
      (e - s) == 3 && _b[s] == c0 && _b[s + 1] == c1 && _b[s + 2] == c2;

  bool _keyEqStr(int s, int e, String lit) {
    final n = lit.length;
    if (e - s != n) return false;
    final b = _b;
    for (var i = 0; i < n; i++) {
      if (b[s + i] != lit.codeUnitAt(i)) return false;
    }
    return true;
  }

  String _readString() {
    final start = _readKeyStart();
    final end = _readKeyEnd(start);
    return String.fromCharCodes(_b, start, end);
  }

  bool _readBool() {
    if (_pos + 4 <= _len &&
        _b[_pos] == 0x74 &&
        _b[_pos + 1] == 0x72 &&
        _b[_pos + 2] == 0x75 &&
        _b[_pos + 3] == 0x65) {
      _pos += 4;
      return true;
    }
    if (_pos + 5 <= _len &&
        _b[_pos] == 0x66 &&
        _b[_pos + 1] == 0x61 &&
        _b[_pos + 2] == 0x6C &&
        _b[_pos + 3] == 0x73 &&
        _b[_pos + 4] == 0x65) {
      _pos += 5;
      return false;
    }
    throw _streamBail;
  }

  bool _tryConsumeNull() {
    if (_pos + 4 <= _len &&
        _b[_pos] == 0x6E &&
        _b[_pos + 1] == 0x75 &&
        _b[_pos + 2] == 0x6C &&
        _b[_pos + 3] == 0x6C) {
      _pos += 4;
      return true;
    }
    return false;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  double _readDouble() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p >= len) throw _streamBail;
    final start = p;
    var neg = false;
    if (b[p] == 0x2D) {
      neg = true;
      p++;
      if (p >= len) throw _streamBail;
    }
    final first = b[p];
    if (first < 0x30 || first > 0x39) throw _streamBail;
    var mantissa = 0;
    var digits = 0;
    if (first == 0x30) {
      p++;
      if (p < len && b[p] >= 0x30 && b[p] <= 0x39) throw _streamBail;
    } else {
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 16) mantissa = mantissa * 10 + d;
        digits++;
        p++;
      }
    }
    var fracDigits = 0;
    if (p < len && b[p] == 0x2E) {
      p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 16) {
          mantissa = mantissa * 10 + d;
          fracDigits++;
        }
        digits++;
        p++;
      }
    }
    if (p < len && (b[p] == 0x65 || b[p] == 0x45)) {
      p++;
      if (p < len && (b[p] == 0x2B || b[p] == 0x2D)) p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
      return _parseLongNumber(start, p);
    }
    // Division rounds once when both operands are exact binary64
    // integers. Some 16-digit mantissas still fit the 53-bit significand.
    if (digits > 16 || mantissa > 9007199254740991) {
      return _parseLongNumber(start, p);
    }
    _pos = p;
    final val = fracDigits == 0
        ? mantissa.toDouble()
        : mantissa / _pow10[fracDigits];
    return neg ? -val : val;
  }

  @pragma('vm:never-inline')
  double _parseLongNumber(int start, int end) {
    final parsed = double.tryParse(String.fromCharCodes(_b, start, end));
    if (parsed == null || !parsed.isFinite) throw _streamBail;
    _pos = end;
    return parsed;
  }

  @pragma('vm:prefer-inline')
  double _readFloat32() {
    final v = _readDouble();
    if (v.abs() > _maxFloat32) throw _streamBail;
    return v;
  }

  @pragma('vm:prefer-inline')
  int _readInt() {
    final bytes = _b;
    var p = _pos;
    if (p >= _len) throw _streamBail;
    final negative = bytes[p] == 0x2d;
    if (negative && ++p >= _len) throw _streamBail;
    final first = bytes[p] - 0x30;
    if (first < 0 || first > 9) throw _streamBail;
    var value = first;
    p++;
    while (p < _len) {
      final digit = bytes[p] - 0x30;
      if (digit < 0 || digit > 9) break;
      if (first == 0 || value > 900719925474099) throw _streamBail;
      value = value * 10 + digit;
      p++;
    }
    if (value > 9007199254740991 ||
        (p < _len && (bytes[p] == 0x2e || (bytes[p] | 0x20) == 0x65))) {
      throw _streamBail;
    }
    _pos = p;
    return negative ? -value : value;
  }

  @pragma('vm:prefer-inline')
  void _skipNumber() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p < len && b[p] == 0x2D) p++;
    if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
    if (b[p++] == 0x30) {
      if (p < len && b[p] >= 0x30 && b[p] <= 0x39) throw _streamBail;
    } else {
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
    }
    if (p < len && b[p] == 0x2E) {
      p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
    }
    if (p < len && (b[p] == 0x65 || b[p] == 0x45)) {
      p++;
      if (p < len && (b[p] == 0x2B || b[p] == 0x2D)) p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
    }
    _pos = p;
  }

  // compileRoot validates every nested value before indexing or compiling
  // a layer. On subsequent visits we only need its end offset. Fold '['
  // and '{' together (likewise ']' and '}') outside quoted strings.
  void _skipValue() {
    final bytes = _b, len = _len;
    var p = _pos;
    if (p >= len) throw _streamBail;
    if ((bytes[p] | 0x20) != 0x7b) {
      if (bytes[p] == 0x22) {
        _skipString();
        return;
      }
      while (++p < len) {
        final c = bytes[p];
        if (c <= 0x20 || c == 0x2c || (c | 0x20) == 0x7d) break;
      }
      _pos = p;
      return;
    }
    final jumps = _jumps;
    if (jumps != null) {
      final skip = _indexedLength(jumps, p);
      if (skip != 0) {
        _pos = p + skip;
        return;
      }
    }
    var depth = 1;
    while (++p < len) {
      final c = bytes[p];
      if (c < 0x5b && c != 0x22) continue;
      if (c == 0x22) {
        while (++p < len && bytes[p] != 0x22) {
          if (bytes[p] == 0x5c) p++;
        }
      } else if ((c | 0x20) == 0x7b) {
        if (jumps != null) {
          final skip = _indexedLength(jumps, p);
          if (skip != 0) {
            p += skip - 1;
            continue;
          }
        }
        depth++;
      } else if ((c | 0x20) == 0x7d && --depth == 0) {
        _pos = p + 1;
        return;
      }
    }
    throw _streamBail;
  }

  // Only a trim modifier can mutate shape aliases in the streaming
  // subset. Detect its literal during validation. Escaped type strings
  // already fall back to the DOM compiler.
  bool _mayTrim = false;

  // Reuse validation work when a layer, property and track all skip the
  // same data. Each 32-byte block indexes one complete array or object.
  // Its start offset occupies five bits and its byte length eleven. An
  // exact offset match is required, so collisions just cost a linear scan.
  // Even when a parent is too long to index we can skip indexed children.
  static const _blockShift = 5;
  static const _offsetMask = (1 << _blockShift) - 1;
  late final Uint16List? _jumps = _len < 4096 || _len > (1 << 21)
      ? null
      : Uint16List((_len + _offsetMask) >> _blockShift);

  @pragma('vm:prefer-inline')
  static int _indexedLength(Uint16List jumps, int start) {
    final entry = jumps[start >> _blockShift];
    return (entry & _offsetMask) == (start & _offsetMask)
        ? entry >>> _blockShift
        : 0;
  }

  @pragma('vm:prefer-inline')
  void _rememberEnd(int start) {
    final length = _pos - start;
    if (length < 32 || length >= (1 << (16 - _blockShift))) return;
    final jumps = _jumps;
    if (jumps == null) return;
    final slot = start >> _blockShift;
    if ((jumps[slot] >>> _blockShift) < length) {
      jumps[slot] = (length << _blockShift) | (start & _offsetMask);
    }
  }

  void _validateValue() {
    if (_pos >= _len) throw _streamBail;
    final start = _pos;
    final c = _b[start];
    if (c == 0x22) {
      if (_pos + 3 < _len &&
          _b[_pos + 1] == 0x74 &&
          _b[_pos + 2] == 0x6d &&
          _b[_pos + 3] == 0x22) {
        _mayTrim = true;
      }
      _skipString();
      return;
    }
    if ((c >= 0x30 && c <= 0x39) || c == 0x2D) {
      _skipNumber();
      return;
    }
    if (c == 0x74 || c == 0x66) {
      _readBool();
      return;
    }
    if (c == 0x6E) {
      if (!_tryConsumeNull()) throw _streamBail;
      return;
    }
    if (c == 0x5B) {
      if (++_depth > _maxDepth) throw _streamBail;
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x5D) {
        _pos++;
        _depth--;
        return;
      }
      // Bezier point arrays and numeric samples dominate the token count.
      // Validate their numbers here so the recursive dispatcher only runs
      // for nested containers, strings, booleans and null.
      while (true) {
        if (_pos >= _len) throw _streamBail;
        final token = _b[_pos];
        if ((token >= 0x30 && token <= 0x39) || token == 0x2d) {
          _skipNumber();
        } else {
          _validateValue();
        }
        _skipWs();
        if (_pos >= _len) throw _streamBail;
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x5D) {
          _pos++;
          _rememberEnd(start);
          _depth--;
          return;
        }
        throw _streamBail;
      }
    }
    if (c == 0x7B) {
      if (++_depth > _maxDepth) throw _streamBail;
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x7D) {
        _pos++;
        _depth--;
        return;
      }
      while (true) {
        _skipString();
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        _validateValue();
        _skipWs();
        if (_pos >= _len) throw _streamBail;
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          _rememberEnd(start);
          _depth--;
          return;
        }
        throw _streamBail;
      }
    }
    throw _streamBail;
  }

  /// Checks that the JSON value at `_pos` is empty (`[]`, `{}`, `null`, `""`).
  void _expectEmpty() {
    if (_pos >= _len) throw _streamBail;
    final c = _b[_pos];
    if (c == 0x6E) {
      if (!_tryConsumeNull()) throw _streamBail;
      return;
    }
    if (c == 0x5B) {
      _pos++;
      _skipWs();
      _expectByte(0x5D);
      return;
    }
    if (c == 0x7B) {
      _pos++;
      _skipWs();
      _expectByte(0x7D);
      return;
    }
    if (c == 0x22) {
      _pos++;
      _expectByte(0x22);
      return;
    }
    throw _streamBail;
  }

  /// Checks that the JSON value at `_pos` is 0 or false or null.
  void _expectZero() {
    if (_pos >= _len) throw _streamBail;
    if (_tryConsumeNull()) return;
    final c = _b[_pos];
    if (c == 0x66) {
      _readBool();
      return;
    }
    final v = _readDouble();
    if (v != 0.0) throw _streamBail;
  }

  // ---------------------------------------------------------------------------
  // Root & Composition Compilation
  // ---------------------------------------------------------------------------

  _Compiler compileRoot() {
    if (_len >= 3 && _b[0] == 0xEF && _b[1] == 0xBB && _b[2] == 0xBF) {
      _pos = 3;
    }
    _skipWs();
    _expectByte(0x7B);
    _skipWs();

    double? w, h, ip, op, fr;
    var assetsPos = -1;
    var compsPos = -1;
    var layersPos = -1;
    var markersPos = -1;

    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x77)) {
          // w
          w = _readDouble();
        } else if (_keyEq1(ks, ke, 0x68)) {
          // h
          h = _readDouble();
        } else if (_keyEq2(ks, ke, 0x69, 0x70)) {
          // ip
          ip = _readDouble();
        } else if (_keyEq2(ks, ke, 0x6F, 0x70)) {
          // op
          op = _readDouble();
        } else if (_keyEq2(ks, ke, 0x66, 0x72)) {
          // fr
          fr = _readDouble();
        } else if (_keyEq3(ks, ke, 0x64, 0x64, 0x64)) {
          // ddd
          _expectZero();
        } else if (_keyEqStr(ks, ke, 'layers')) {
          layersPos = _pos;
          _validateValue();
        } else if (_keyEqStr(ks, ke, 'assets')) {
          assetsPos = _pos;
          _validateValue();
        } else if (_keyEqStr(ks, ke, 'comps')) {
          compsPos = _pos;
          _validateValue();
        } else if (_keyEqStr(ks, ke, 'fonts') ||
            _keyEqStr(ks, ke, 'chars') ||
            _keyEqStr(ks, ke, 'slots') ||
            _keyEqStr(ks, ke, 'props')) {
          _expectEmpty();
        } else if (_keyEqStr(ks, ke, 'markers')) {
          markersPos = _pos;
          _validateValue();
        } else if (_keyEq1(ks, ke, 0x76) || // v
            _keyEq2(ks, ke, 0x6E, 0x6D) || // nm
            _keyEq3(ks, ke, 0x74, 0x67, 0x73) || // tgs
            _keyEqStr(ks, ke, 'meta') ||
            _keyEqStr(ks, ke, 'metadata') ||
            _keyEqStr(ks, ke, 'fitz')) {
          _validateValue();
        } else {
          throw _streamBail;
        }
        _skipWs();
        if (_pos >= _len) throw _streamBail;
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }
    _skipWs();
    if (_pos != _len) throw _streamBail;

    if (w == null || h == null || ip == null || op == null || fr == null) {
      throw _streamBail;
    }
    if (layersPos < 0) throw _streamBail;
    final span = op - ip;
    if (w <= 0 ||
        h <= 0 ||
        fr < _Compiler._minFrameRate ||
        fr > _Compiler._maxFrameRate ||
        span <= 0 ||
        span > _Compiler._maxFrameSpan) {
      throw _streamBail;
    }

    if (assetsPos >= 0) _indexAssets(assetsPos);
    if (compsPos >= 0) _indexAssets(compsPos);

    final root = _Compiler(options);
    _compileComposition(root, w, h, ip, op, fr, layersPos);
    if (_compiledImages.isNotEmpty) {
      root.imageAssets = List<LottieImageAsset>.unmodifiable(
        _compiledImages.values,
      );
    }
    if (markersPos >= 0) {
      root.markers = _parseMarkers(markersPos);
    }
    return root;
  }

  List<LottieMarker> _parseMarkers(int arrayPos) {
    _pos = arrayPos;
    _skipWs();
    if (_pos >= _len || _b[_pos] != 0x5B) return const <LottieMarker>[];
    _pos++;
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      return const <LottieMarker>[];
    }
    final out = <LottieMarker>[];
    while (true) {
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x7B) {
        _pos++;
        _skipWs();
        String? cm;
        double? tm;
        double dr = 0.0;
        if (_pos < _len && _b[_pos] != 0x7D) {
          while (true) {
            final ks = _readKeyStart();
            final ke = _readKeyEnd(ks);
            _skipWs();
            _expectByte(0x3A);
            _skipWs();
            if (_keyEq2(ks, ke, 0x63, 0x6D) &&
                _pos < _len &&
                _b[_pos] == 0x22) {
              cm = _readString();
            } else if (_keyEq2(ks, ke, 0x74, 0x6D)) {
              tm = _readDouble();
            } else if (_keyEq2(ks, ke, 0x64, 0x72)) {
              final v = _readDouble();
              if (v.isFinite && v >= 0.0) dr = v;
            } else {
              _validateValue();
            }
            _skipWs();
            if (_pos < _len && _b[_pos] == 0x2C) {
              _pos++;
              _skipWs();
              continue;
            }
            if (_pos < _len && _b[_pos] == 0x7D) {
              _pos++;
              break;
            }
            throw _streamBail;
          }
        } else {
          _expectByte(0x7D);
        }
        if (cm != null && tm != null && tm.isFinite) {
          out.add(LottieMarker(name: cm, startFrame: tm, durationFrames: dr));
        }
      } else {
        _validateValue();
      }
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x2C) {
        _pos++;
        continue;
      }
      if (_pos < _len && _b[_pos] == 0x5D) {
        _pos++;
        break;
      }
      throw _streamBail;
    }
    return out.isEmpty
        ? const <LottieMarker>[]
        : List<LottieMarker>.unmodifiable(out);
  }

  void _indexAssets(int arrayPos) {
    _pos = arrayPos;
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      return;
    }
    while (true) {
      _expectByte(0x7B);
      _skipWs();
      String? id;
      var layersPos = -1;
      var ip = 0.0, op = 0.0, fr = 0.0;
      var hasIp = false, hasOp = false, hasFr = false;
      var aw = 0.0, ah = 0.0;
      var dir = '';
      var pathPos = -1;
      if (_pos < _len && _b[_pos] != 0x7D) {
        while (true) {
          final ks = _readKeyStart();
          final ke = _readKeyEnd(ks);
          _skipWs();
          _expectByte(0x3A);
          _skipWs();
          if (_keyEq2(ks, ke, 0x69, 0x64)) {
            id = _readString();
          } else if (_keyEqStr(ks, ke, 'layers')) {
            layersPos = _pos;
            _skipValue();
          } else if (_keyEq2(ks, ke, 0x69, 0x70)) {
            ip = _readDouble();
            hasIp = true;
          } else if (_keyEq2(ks, ke, 0x6F, 0x70)) {
            op = _readDouble();
            hasOp = true;
          } else if (_keyEq2(ks, ke, 0x66, 0x72)) {
            fr = _readDouble();
            hasFr = true;
          } else if (_keyEq1(ks, ke, 0x77)) {
            aw = _readDouble();
          } else if (_keyEq1(ks, ke, 0x68)) {
            ah = _readDouble();
          } else if (_keyEq1(ks, ke, 0x75)) {
            dir = _readString();
          } else if (_keyEq1(ks, ke, 0x70)) {
            pathPos = _pos;
            _skipString();
          } else {
            _skipValue();
          }
          _skipWs();
          final sep = _b[_pos];
          if (sep == 0x2C) {
            _pos++;
            _skipWs();
            continue;
          }
          if (sep == 0x7D) {
            _pos++;
            break;
          }
          throw _streamBail;
        }
      } else {
        _expectByte(0x7D);
      }
      if (id == null) throw _streamBail;
      _assets[id] = _StreamingAsset(
        layersPos: layersPos,
        ip: ip,
        op: op,
        fr: fr,
        hasIp: hasIp,
        hasOp: hasOp,
        hasFr: hasFr,
        w: aw,
        h: ah,
        dir: dir,
        pathPos: pathPos,
      );
      _skipWs();
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        return;
      }
      throw _streamBail;
    }
  }

  void _compileComposition(
    _Compiler comp,
    double w,
    double h,
    double ip,
    double op,
    double fr,
    int layersPos,
  ) {
    final prevComp = _activeComp;
    _activeComp = comp;
    comp.width = w;
    comp.height = h;
    comp.start = ip;
    comp.end = op;
    comp.fps = fr;

    final byId = <int, _Layer>{};
    final parents = <_Layer, int>{};

    _pos = layersPos;
    _expectByte(0x5B);
    _skipWs();
    var layerIdx = 0;
    if (_pos < _len && _b[_pos] != 0x5D) {
      while (true) {
        _charge(1);
        final layerStart = _pos;
        _compileLayer(layerStart, layerIdx, byId, parents);
        layerIdx++;
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x5D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x5D);
    }

    // Link track mattes (tt 1..4 use preceding layer i - 1).
    final layers = comp.layers;
    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      if (layer.matteType != 0) {
        if (i == 0) throw _streamBail;
        final source = layers[i - 1];
        if (source.matteType != 0) throw _streamBail;
        layer.matte = source;
        source.isMatteSource = true;
        _charge(4);
      }
    }

    // Link parents & detect cycles / shared parents.
    if (parents.isNotEmpty) {
      for (final entry in parents.entries) {
        final parent = byId[entry.value];
        if (parent == null) throw _streamBail;
        comp._attachParent(entry.key, parent);
      }
      if (comp._hasParentCycle()) throw _streamBail;
    }

    comp._pruneHiddenLayers();
    comp._finalizeCompilePools();
    _activeComp = prevComp;
  }

  void _compileLayer(
    int objPos,
    int index,
    Map<int, _Layer> byId,
    Map<_Layer, int> parents,
  ) {
    _pos = objPos;
    _expectByte(0x7B);
    _skipWs();

    int? ty;
    int? ind;
    int? parentId;
    var bm = 0;
    var tt = 0;
    var hd = false;
    var ip = _comp.start;
    var op = _comp.end;
    var st = 0.0;
    var sr = 1.0;
    double? cw, ch;
    String? refId;
    var ksPos = -1;
    var shapesPos = -1;
    var tmPos = -1;

    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();

        if (_keyEq2(ks, ke, 0x74, 0x79)) {
          // ty
          ty = _readInt();
        } else if (_keyEq3(ks, ke, 0x69, 0x6E, 0x64)) {
          // ind
          ind = _readInt();
        } else if (_keyEqStr(ks, ke, 'parent')) {
          parentId = _readInt();
        } else if (_keyEq2(ks, ke, 0x6B, 0x73)) {
          // ks
          ksPos = _pos;
          _skipValue();
        } else if (_keyEqStr(ks, ke, 'shapes')) {
          shapesPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x69, 0x70)) {
          // ip
          ip = _readDouble();
        } else if (_keyEq2(ks, ke, 0x6F, 0x70)) {
          // op
          op = _readDouble();
        } else if (_keyEq2(ks, ke, 0x73, 0x74)) {
          // st
          st = _readDouble();
        } else if (_keyEq2(ks, ke, 0x73, 0x72)) {
          // sr
          sr = _readDouble();
        } else if (_keyEq2(ks, ke, 0x62, 0x6D)) {
          // bm
          bm = _readInt();
          if (bm < 0 || bm > 16) throw _streamBail;
        } else if (_keyEq2(ks, ke, 0x74, 0x74)) {
          // tt
          tt = _readInt();
          if (tt < 0 || tt > 4) throw _streamBail;
        } else if (_keyEq2(ks, ke, 0x68, 0x64)) {
          // hd
          hd = _readBool();
        } else if (_keyEq2(ks, ke, 0x74, 0x6D)) {
          // tm
          if (!_tryConsumeNull()) {
            tmPos = _pos;
            _skipValue();
          }
        } else if (_keyEq1(ks, ke, 0x77)) {
          // w
          cw = _readDouble();
        } else if (_keyEq1(ks, ke, 0x68)) {
          // h
          ch = _readDouble();
        } else if (_keyEqStr(ks, ke, 'refId')) {
          refId = _readString();
        } else if (_keyEq3(ks, ke, 0x64, 0x64, 0x64) ||
            _keyEq2(ks, ke, 0x61, 0x6F)) {
          // ddd, ao
          _expectZero();
        } else if (_keyEqStr(ks, ke, 'hasMask')) {
          if (_b[_pos] == 0x74) throw _streamBail; // true -> bail to DOM
          _skipValue();
        } else if (_keyEqStr(ks, ke, 'masksProperties') ||
            _keyEq2(ks, ke, 0x65, 0x66) || // ef
            _keyEq2(ks, ke, 0x73, 0x79) || // sy
            _keyEq2(ks, ke, 0x74, 0x70)) {
          // tp (explicit matte parent)
          _expectEmpty();
        } else if (_keyEq2(ks, ke, 0x6E, 0x6D) || // nm
            _keyEq2(ks, ke, 0x74, 0x64) || // td
            _keyEq2(ks, ke, 0x63, 0x6C) || // cl
            _keyEq2(ks, ke, 0x6C, 0x6E) || // ln
            _keyEq2(ks, ke, 0x63, 0x74)) {
          _skipValue();
        } else if (_keyEq3(ks, ke, 0x68, 0x69, 0x78)) {
          // hix (standard integer hierarchy index; non-int bails to DOM)
          _readInt();
        } else {
          throw _streamBail;
        }

        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }
    final afterLayerPos = _pos;

    if (sr <= 0) throw _streamBail;
    if (ty != 0 && ty != 2 && ty != 3 && ty != 4) throw _streamBail;

    final transform = ksPos >= 0
        ? _compileTransformAt(ksPos)
        : _Transform.identity();

    _Group? group;
    _Compiler? child;
    LottieImageAsset? imageAsset;
    if (ty == 4) {
      if (shapesPos < 0) throw _streamBail;
      group = _compileGroupAt(shapesPos, 0);
    } else if (ty == 2) {
      if (refId == null) throw _streamBail;
      imageAsset = _compiledImages[refId];
      if (imageAsset == null) {
        final asset = _assets[refId];
        if (asset == null || asset.pathPos < 0) throw _streamBail;
        Uint8List? encoded = LottieImageAsset.decodeDataUriUtf8(
          _b,
          asset.pathPos,
        );
        if (encoded == null) {
          _pos = asset.pathPos;
          final rawPath = _readString();
          if (rawPath.isEmpty) throw _streamBail;
          encoded = LottieImageAsset.lookupBundleImage(
            bundleImages,
            asset.dir,
            rawPath,
          );
        }
        if (encoded == null) throw _streamBail;
        final decoded = LottieImageAsset.decodeFromBytes(
          id: refId,
          bytes: encoded,
          authoredWidth: asset.w,
          authoredHeight: asset.h,
        );
        if (decoded == null) throw _streamBail;
        imageAsset = _compiledImages[refId] = decoded;
      }
    } else if (ty == 0) {
      if (refId == null) throw _streamBail;
      final asset = _assets[refId];
      if (asset == null || asset.layersPos < 0) throw _streamBail;
      if (_precompStack.contains(refId)) throw _streamBail;
      final w = cw ?? _comp.width;
      final h = ch ?? _comp.height;
      final assetIp = asset.hasIp ? asset.ip : 0.0;
      final rawOp = asset.hasOp
          ? asset.op
          : assetIp + (_comp.end - _comp.start);
      final assetOp = rawOp > assetIp
          ? rawOp
          : assetIp + (_comp.end - _comp.start);
      final assetFr = asset.hasFr ? asset.fr : _comp.fps;
      if (assetFr < _Compiler._minFrameRate ||
          assetFr > _Compiler._maxFrameRate) {
        throw _streamBail;
      }
      final key = (refId, w, h, assetIp, assetOp);
      var template = _precomps[key];
      if (template == null) {
        _precompStack.add(refId);
        template = _Compiler(options);
        _compileComposition(
          template,
          w,
          h,
          assetIp,
          assetOp,
          _comp.fps,
          asset.layersPos,
        );
        _precompStack.remove(refId);
        _precomps[key] = template;
        child = template;
        _comp.commands += child.commands;
      } else {
        _charge(template.commands);
        child = _Fork().scene(template);
      }
      _comp.hasStroke |= child.hasStroke;
    }

    final timeRemap = tmPos >= 0 ? _compileTrackAt(tmPos, 1) : null;
    final layer = _Layer(
      transform,
      group,
      ip,
      op,
      hd,
      child: child,
      image: imageAsset,
      offset: st,
      stretch: sr,
      timeRemap: timeRemap,
      matteType: tt,
      blendMode: bm,
    );
    _comp.layers.add(layer);
    final layerId = ind ?? index;
    if (byId.containsKey(layerId)) throw _streamBail;
    byId[layerId] = layer;
    if (parentId != null) {
      parents[layer] = parentId;
    }
    _pos = afterLayerPos;
  }

  // ---------------------------------------------------------------------------
  // Transform Compilation
  // ---------------------------------------------------------------------------

  _Transform _compileTransformAt(int objPos) {
    _pos = objPos;
    _expectByte(0x7B);
    _skipWs();

    var aPos = -1, pPos = -1, sPos = -1, rPos = -1, oPos = -1;
    var skPos = -1, saPos = -1;

    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();

        if (_keyEq1(ks, ke, 0x61)) {
          aPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x70)) {
          pPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x73)) {
          sPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x72)) {
          rPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x6F)) {
          oPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x73, 0x6B)) {
          skPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x73, 0x61)) {
          saPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x74, 0x79) ||
            _keyEq2(ks, ke, 0x6E, 0x6D) ||
            _keyEq2(ks, ke, 0x6D, 0x6E) ||
            _keyEq2(ks, ke, 0x69, 0x78) ||
            _keyEq2(ks, ke, 0x68, 0x64) ||
            _keyEq2(ks, ke, 0x62, 0x6D) ||
            _keyEq3(ks, ke, 0x63, 0x69, 0x78)) {
          _skipValue();
        } else {
          // rx, ry, rz, or, or unknown key
          throw _streamBail;
        }

        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }

    final sk = skPos < 0 ? Track.zero : _compileTrackAt(skPos, 1);
    final sa = saPos < 0 ? Track.zero : _compileTrackAt(saPos, 1);

    Track? xTrack, yTrack;
    Track posTrack = Track.zero2;
    if (pPos >= 0) {
      final split = _tryCompileSplitPosition(pPos);
      if (split != null) {
        xTrack = split.$1;
        yTrack = split.$2;
      } else {
        posTrack = _compileTrackAt(pPos, 2, separateEasing: true);
      }
    }

    final anchor = aPos < 0
        ? Track.zero2
        : _compileTrackAt(aPos, 2, separateEasing: true);
    final scale = sPos < 0 ? Track.hundred2 : _compileTrackAt(sPos, 2, z: 100);
    final rot = rPos < 0 ? Track.zero : _compileTrackAt(rPos, 1);
    final opacity = oPos < 0 ? Track.hundred : _compileTrackAt(oPos, 1);
    final skTrack = identical(sk, Track.zero) ? null : sk;
    final saTrack = identical(sa, Track.zero) ? null : sa;

    if (identical(anchor, Track.zero2) &&
        identical(posTrack, Track.zero2) &&
        identical(scale, Track.hundred2) &&
        identical(rot, Track.zero) &&
        identical(opacity, Track.hundred) &&
        xTrack == null &&
        yTrack == null &&
        skTrack == null &&
        saTrack == null) {
      return _Transform.identity();
    }
    final res = _Transform(
      anchor,
      posTrack,
      scale,
      rot,
      opacity,
      xTrack,
      yTrack,
      skTrack,
      saTrack,
    );
    return _comp._internTransform(res);
  }

  (Track, Track)? _tryCompileSplitPosition(int pPos) {
    _pos = pPos;
    if (_b[_pos] != 0x7B) return null;
    _pos++;
    _skipWs();
    var isSplit = false;
    var xPos = -1, yPos = -1;
    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x73)) {
          if (_b[_pos] == 0x74) {
            isSplit = _readBool();
          } else {
            return null;
          }
        } else if (_keyEq1(ks, ke, 0x78)) {
          xPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x79)) {
          yPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x69, 0x78)) {
          _skipValue();
        } else {
          return null;
        }
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    }
    if (!isSplit) return null;
    final x = xPos < 0 ? Track.zero : _compileTrackAt(xPos, 1);
    final y = yPos < 0 ? Track.zero : _compileTrackAt(yPos, 1);
    return (x, y);
  }

  // ---------------------------------------------------------------------------
  // Shape Group Compilation
  // ---------------------------------------------------------------------------

  // _Group and _Style snapshot their inputs. Reuse the builders after
  // each sibling, keeping the parent's lists live during nested groups.
  final _sourceStack = <List<_PathSource>>[];
  final _drawStack = <List<_Draw>>[];

  _Group _compileGroupAt(int arrPos, int depth) {
    if (depth > _Compiler._maxGroupDepth) throw _streamBail;
    _pos = arrPos;
    _expectByte(0x5B);
    _skipWs();

    if (depth == _sourceStack.length) {
      _sourceStack.add(<_PathSource>[]);
      _drawStack.add(<_Draw>[]);
    }
    final sources = _sourceStack[depth];
    final draws = _drawStack[depth];
    _Transform? transform;

    if (_pos < _len && _b[_pos] != 0x5D) {
      while (true) {
        _charge(1);
        transform = _compileShapeItem(_pos, depth, sources, draws);
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x5D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x5D);
    }

    final group = _Group(sources, draws, transform ?? _Transform.identity());
    sources.clear();
    draws.clear();
    if (depth == 0 && _mayTrim) _Compiler._unwrapGroupShapes(group);
    return group;
  }

  _PathSource _alias(_PathSource source) => _mayTrim ? _Shape(source) : source;

  void _collectTrimTargets(_PathSource source, List<_Shape> targets) {
    if (source is _Shape) {
      targets.add(source);
      _charge(1);
    } else if (source is _Group) {
      for (var i = 0; i < source.sourceCount; i++) {
        _collectTrimTargets(source.sourceAt(i), targets);
      }
    }
  }

  /// Leaves the cursor after the item. Only the last item may be a transform.
  _Transform? _compileShapeItem(
    int objPos,
    int depth,
    List<_PathSource> sources,
    List<_Draw> draws,
  ) {
    _pos = objPos;
    _expectByte(0x7B);
    _skipWs();

    int tyS = -1, tyE = -1;
    var hd = false;
    var bm = 0;
    var dVal = 0;
    var rVal = 1;
    var lc = 1, lj = 1;
    var ml = 4.0;
    var tVal = 1;
    var mVal = 1;
    var mmVal = 1;
    var syVal = 1;
    var ksPos = -1, itPos = -1, cPos = -1, oPos = -1, wPos = -1;
    var pPos = -1, sPos = -1, rPos = -1, ePos = -1, gPos = -1;
    var hPos = -1, aPos = -1, dArrPos = -1;
    var ptPos = -1, orPos = -1, osPos = -1, irPos = -1, isPos = -1;

    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();

        if (_keyEq2(ks, ke, 0x74, 0x79)) {
          tyS = _readKeyStart();
          tyE = _readKeyEnd(tyS);
        } else if (_keyEq2(ks, ke, 0x68, 0x64)) {
          hd = _readBool();
        } else if (_keyEq2(ks, ke, 0x62, 0x6D)) {
          bm = _readInt();
          if (bm < 0 || bm > 16) throw _streamBail;
        } else if (_keyEq2(ks, ke, 0x6B, 0x73)) {
          ksPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x69, 0x74)) {
          itPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x63)) {
          cPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x6F)) {
          oPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x77)) {
          wPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x70)) {
          pPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x73)) {
          sPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x72)) {
          if (_b[_pos] == 0x7B) {
            rPos = _pos;
            _skipValue();
          } else {
            rVal = _readInt();
          }
        } else if (_keyEq1(ks, ke, 0x65)) {
          ePos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x67)) {
          gPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x68)) {
          hPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x61)) {
          aPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x64)) {
          if (_b[_pos] == 0x5B) {
            dArrPos = _pos;
            _skipValue();
          } else {
            dVal = _readInt();
          }
        } else if (_keyEq2(ks, ke, 0x6C, 0x63)) {
          lc = _readInt();
        } else if (_keyEq2(ks, ke, 0x6C, 0x6A)) {
          lj = _readInt();
        } else if (_keyEq2(ks, ke, 0x6D, 0x6C)) {
          ml = _readDouble();
        } else if (_keyEq1(ks, ke, 0x74)) {
          tVal = _readInt();
        } else if (_keyEq1(ks, ke, 0x6D)) {
          mVal = _readInt();
        } else if (_keyEq2(ks, ke, 0x6D, 0x6D)) {
          mmVal = _readInt();
        } else if (_keyEq2(ks, ke, 0x73, 0x79)) {
          syVal = _readInt();
        } else if (_keyEq2(ks, ke, 0x70, 0x74)) {
          ptPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x6F, 0x72)) {
          orPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x6F, 0x73)) {
          osPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x69, 0x72)) {
          irPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x69, 0x73)) {
          isPos = _pos;
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x6E, 0x6D) || // nm
            _keyEq2(ks, ke, 0x6D, 0x6E) || // mn
            _keyEq2(ks, ke, 0x69, 0x78) || // ix
            _keyEq2(ks, ke, 0x6E, 0x70) || // np
            _keyEq3(ks, ke, 0x63, 0x69, 0x78) || // cix
            _keyEq3(ks, ke, 0x69, 0x6E, 0x64) || // ind
            _keyEq2(ks, ke, 0x6D, 0x6C) ||
            _keyEq3(ks, ke, 0x73, 0x6B, 0x00)) {
          _skipValue();
        } else if (_keyEq2(ks, ke, 0x73, 0x6B) || _keyEq2(ks, ke, 0x73, 0x61)) {
          // sk / sa on tr
          _skipValue();
        } else {
          throw _streamBail;
        }

        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }
    final afterItemPos = _pos;

    if (tyS < 0 || tyE - tyS != 2) throw _streamBail;
    final b0 = _b[tyS], b1 = _b[tyS + 1];

    // 'tr'
    if (b0 == 0x74 && b1 == 0x72) {
      // Ensure 'tr' is the last item in the group array.
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x5D) throw _streamBail;
      final transform = _compileTransformAt(objPos);
      _pos = afterItemPos;
      return transform;
    }
    // 'gr'
    if (b0 == 0x67 && b1 == 0x72) {
      if (itPos < 0) throw _streamBail;
      final sub = _compileGroupAt(itPos, depth + 1);
      if (!hd) {
        sources.add(sub);
        draws.add(sub);
      }
      _pos = afterItemPos;
      return null;
    }
    // 'sh'
    if (b0 == 0x73 && b1 == 0x68) {
      if (ksPos < 0) throw _streamBail;
      final reverse = dVal == 3;
      final geom = _compileBezierTrackAt(ksPos, reverse: reverse);
      if (!hd) sources.add(_alias(geom));
      _pos = afterItemPos;
      return null;
    }
    // 'fl' or 'st'
    if ((b0 == 0x66 && b1 == 0x6C) || (b0 == 0x73 && b1 == 0x74)) {
      final stroke = b0 == 0x73;
      if (stroke) _comp.hasStroke = true;
      if (lc < 1 || lc > 3 || lj < 1 || lj > 3) throw _streamBail;
      final color = cPos < 0
          ? Track.zero3Gamma
          : _compileTrackAt(cPos, 3, gamma: true);
      final opacity = oPos < 0 ? Track.hundred : _compileTrackAt(oPos, 1);
      final width = wPos < 0 ? Track.one : _compileTrackAt(wPos, 1);
      final dash = stroke && dArrPos >= 0 ? _compileDashAt(dArrPos) : null;
      if (!hd) {
        _charge(sources.length + 2);
        draws.add(
          _Style(
            sources,
            color,
            opacity,
            width,
            stroke,
            rVal == 2,
            lc,
            lj,
            ml,
            dash: dash,
          ),
        );
      } else {
        _charge(2);
      }
      _pos = afterItemPos;
      return null;
    }
    // 'gf' or 'gs'
    if (b0 == 0x67 && (b1 == 0x66 || b1 == 0x73)) {
      final stroke = b1 == 0x73;
      if (stroke) _comp.hasStroke = true;
      if (lc < 1 || lc > 3 || lj < 1 || lj > 3) throw _streamBail;
      if (gPos < 0) throw _streamBail;
      final grad = _compileGradient(tVal, gPos, sPos, ePos, hPos, aPos);
      final opacity = oPos < 0 ? Track.hundred : _compileTrackAt(oPos, 1);
      final width = wPos < 0 ? Track.one : _compileTrackAt(wPos, 1);
      final dash = stroke && dArrPos >= 0 ? _compileDashAt(dArrPos) : null;
      if (!hd) {
        _charge(sources.length + 2);
        draws.add(
          _Style(
            sources,
            Track.zero3Gamma,
            opacity,
            width,
            stroke,
            rVal == 2,
            lc,
            lj,
            ml,
            gradient: grad,
            dash: dash,
          ),
        );
      } else {
        _charge(2);
      }
      _pos = afterItemPos;
      return null;
    }
    // 'rc' or 'el'
    if ((b0 == 0x72 && b1 == 0x63) || (b0 == 0x65 && b1 == 0x6C)) {
      final ellipse = b0 == 0x65;
      final pos = pPos < 0
          ? Track.zero2
          : _compileTrackAt(pPos, 2, separateEasing: true);
      final size = sPos < 0 ? Track.zero2 : _compileTrackAt(sPos, 2);
      final radius = ellipse || rPos < 0
          ? Track.zero
          : _compileTrackAt(rPos, 1);
      if (!hd) {
        _charge(8);
        sources.add(_alias(_Primitive(ellipse, pos, size, radius, dVal == 3)));
      }
      _pos = afterItemPos;
      return null;
    }
    // 'sr' (polystar)
    if (b0 == 0x73 && b1 == 0x72) {
      final isStar = syVal != 2;
      final points = ptPos < 0
          ? (_comp._staticTrackPool ??= _StaticTrackPool()).intern1(5.0)
          : _compileTrackAt(ptPos, 1);
      final pos = pPos < 0
          ? Track.zero2
          : _compileTrackAt(pPos, 2, separateEasing: true);
      final rot = rPos < 0 ? Track.zero : _compileTrackAt(rPos, 1);
      final outerRadius = orPos < 0 ? Track.zero : _compileTrackAt(orPos, 1);
      final outerRoundness = osPos < 0 ? Track.zero : _compileTrackAt(osPos, 1);
      final innerRadius = isStar && irPos >= 0
          ? _compileTrackAt(irPos, 1)
          : null;
      final innerRoundness = isStar && isPos >= 0
          ? _compileTrackAt(isPos, 1)
          : null;
      if (!hd) {
        _charge(12);
        sources.add(
          _alias(
            _PolyStarGeometry(
              isStar,
              points,
              pos,
              rot,
              outerRadius,
              outerRoundness,
              innerRadius,
              innerRoundness,
              dVal == 3,
            ),
          ),
        );
      }
      _pos = afterItemPos;
      return null;
    }
    // 'tm' (trim path)
    if (b0 == 0x74 && b1 == 0x6D) {
      if (mVal != 1 && mVal != 2) throw _streamBail;
      final startT = sPos < 0 ? Track.zero : _compileTrackAt(sPos, 1);
      final endT = ePos < 0 ? Track.hundred : _compileTrackAt(ePos, 1);
      final offsetT = oPos < 0 ? Track.zero : _compileTrackAt(oPos, 1);
      if (!hd && sources.isNotEmpty) {
        final targets = <_Shape>[];
        for (final source in sources) {
          _collectTrimTargets(source, targets);
        }
        if (targets.isNotEmpty) {
          final trim = _Trim(
            [for (final t in targets) t.content],
            startT,
            endT,
            offsetT,
            mVal == 2,
          );
          for (var i = 0; i < targets.length; i++) {
            targets[i].content = _TrimPart(trim, i);
          }
        }
      }
      _charge(1);
      _pos = afterItemPos;
      return null;
    }
    // 'mm' (merge paths)
    if (b0 == 0x6D && b1 == 0x6D) {
      if (mmVal < 1 || mmVal > 5) throw _streamBail;
      if (!hd && sources.isNotEmpty) {
        _charge(sources.length + 1);
        final operands = <_PathSource>[];
        for (var i = 0; i < sources.length; i++) {
          final s = sources[i];
          if (s is! _Group || s.hasPathContent) operands.add(s);
        }
        sources.clear();
        if (operands.length == 1) {
          if (mmVal != 3) sources.add(operands[0]);
        } else if (operands.length > 1) {
          sources.add(_alias(_MergePathSource(operands, mmVal)));
        }
      } else {
        _charge(1);
      }
      _pos = afterItemPos;
      return null;
    }

    throw _streamBail;
  }

  _Dash? _compileDashAt(int arrPos) {
    _pos = arrPos;
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      return null;
    }
    final intervals = <Track>[];
    Track? offset;
    while (true) {
      _expectByte(0x7B);
      _skipWs();
      int nCode = -1;
      var vPos = -1;
      if (_pos < _len && _b[_pos] != 0x7D) {
        while (true) {
          final ks = _readKeyStart();
          final ke = _readKeyEnd(ks);
          _skipWs();
          _expectByte(0x3A);
          _skipWs();
          if (_keyEq1(ks, ke, 0x6E)) {
            final s = _readKeyStart();
            final e = _readKeyEnd(s);
            if (e - s != 1) throw _streamBail;
            nCode = _b[s];
          } else if (_keyEq1(ks, ke, 0x76)) {
            vPos = _pos;
            _skipValue();
          } else if (_keyEq2(ks, ke, 0x6E, 0x6D)) {
            _skipValue();
          } else {
            throw _streamBail;
          }
          _skipWs();
          final sep = _b[_pos];
          if (sep == 0x2C) {
            _pos++;
            _skipWs();
            continue;
          }
          if (sep == 0x7D) {
            _pos++;
            break;
          }
          throw _streamBail;
        }
      } else {
        _expectByte(0x7D);
      }
      final saved = _pos;
      final track = vPos < 0 ? Track.zero : _compileTrackAt(vPos, 1);
      _pos = saved;
      if (nCode == 0x6F) {
        if (offset != null) throw _streamBail;
        offset = track;
      } else if (nCode == (intervals.length.isEven ? 0x64 : 0x67)) {
        intervals.add(track);
      } else {
        throw _streamBail;
      }
      _skipWs();
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        break;
      }
      throw _streamBail;
    }
    if (intervals.isEmpty) return null;
    if (intervals.length.isOdd) intervals.add(intervals.last);
    return _Dash(intervals, offset ?? Track.zero);
  }

  _GradientSpec _compileGradient(
    int tVal,
    int gPos,
    int sPos,
    int ePos,
    int hPos,
    int aPos,
  ) {
    if (tVal != 1 && tVal != 2) throw _streamBail;
    _pos = gPos;
    _expectByte(0x7B);
    _skipWs();
    int? stopCount;
    var kPos = -1;
    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x70)) {
          stopCount = _readInt();
        } else if (_keyEq1(ks, ke, 0x6B)) {
          kPos = _pos;
          _skipValue();
        } else {
          throw _streamBail;
        }
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }
    if (stopCount == null || stopCount <= 0 || kPos < 0) throw _streamBail;

    final stops = _compileTrackAt(kPos, -1, gradientStopCount: stopCount);
    final start = sPos < 0
        ? Track.zero2
        : _compileTrackAt(sPos, 2, separateEasing: true);
    final end = ePos < 0
        ? Track.zero2
        : _compileTrackAt(ePos, 2, separateEasing: true);
    final hl = hPos < 0 ? null : _compileTrackAt(hPos, 1);
    final ha = aPos < 0 ? null : _compileTrackAt(aPos, 1);
    return _GradientSpec(stopCount, stops, start, end, tVal == 2, hl, ha);
  }

  // ---------------------------------------------------------------------------
  // Track & Bezier Track Compilation (zero DOM allocations!)
  // ---------------------------------------------------------------------------

  // Tracks are decoded serially. Only allocate per-key closure state
  // when a path actually changes between open and closed.
  bool? _firstClosed;
  Uint8List? _closureFlags;

  void _recordClosure(int key, bool isEnd, int count, bool closed) {
    final first = _firstClosed ??= closed;
    var flags = _closureFlags;
    if (flags == null) {
      if (closed == first) return;
      flags = _closureFlags = Uint8List(count * 2);
      for (var k = 0; k < key; k++) {
        flags[k * 2] = first ? 1 : 2;
      }
      if (isEnd) flags[key * 2] = first ? 1 : 2;
    }
    flags[key * 2 + (isEnd ? 1 : 0)] = closed ? 1 : 2;
  }

  _BezierGeometry _compileBezierTrackAt(int propPos, {bool reverse = false}) {
    _firstClosed = null;
    final track = _compileTrackAt(propPos, 0, isBezier: true);
    final closed = _firstClosed ?? true;
    final closures = _closureFlags;
    _closureFlags = null;
    final closureKeys = _comp._closureKeys(track, closed, closures);
    _charge(track.valueCount ~/ 6);
    return _BezierGeometry(track, closed, closureKeys, reverse);
  }

  Track _compileTrackAt(
    int propPos,
    int dimensions, {
    double z = 0,
    bool separateEasing = false,
    bool gamma = false,
    bool isBezier = false,
    int gradientStopCount = 0,
  }) {
    _pos = propPos;
    _expectByte(0x7B);
    _skipWs();

    int? aVal;
    var kPos = -1;
    var count = 0, explicitEnds = 0;

    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();

        if (_keyEq1(ks, ke, 0x61)) {
          aVal = _readInt();
          if (aVal != 0 && aVal != 1) throw _streamBail;
        } else if (_keyEq1(ks, ke, 0x6B)) {
          if (kPos >= 0) throw _streamBail;
          kPos = _pos;
          if (_b[_pos] == 0x5B) {
            _pos++;
            _skipWs();
            if (_b[_pos] == 0x7B && (aVal == 1 || _objectHasKeyT(_pos))) {
              (count, explicitEnds) = _countKeys(kPos);
            } else {
              _pos = kPos;
              _skipValue();
            }
          } else {
            _skipValue();
          }
        } else if (_keyEq1(ks, ke, 0x78)) {
          if (_b[_pos] == 0x22) {
            final s = _readKeyStart();
            final e = _readKeyEnd(s);
            if (e != s) throw _streamBail; // non-empty expression
          } else if (!_tryConsumeNull()) {
            throw _streamBail;
          }
        } else if (_keyEq2(ks, ke, 0x69, 0x78) || _keyEq1(ks, ke, 0x6C)) {
          _skipValue();
        } else {
          throw _streamBail;
        }

        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }

    if (kPos < 0) throw _streamBail;

    if (count == 0) {
      if (aVal == 1) throw _streamBail;
      return _compileStaticTrack(
        kPos,
        dimensions,
        z: z,
        gamma: gamma,
        isBezier: isBezier,
        gradientStopCount: gradientStopCount,
      );
    }

    return _compileAnimatedTrack(
      kPos,
      count,
      explicitEnds,
      dimensions,
      z: z,
      separateEasing: separateEasing,
      gamma: gamma,
      isBezier: isBezier,
      gradientStopCount: gradientStopCount,
    );
  }

  bool _objectHasKeyT(int objPos) {
    final saved = _pos;
    _pos = objPos + 1;
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x7D) {
      _pos = saved;
      return false;
    }
    while (_pos < _len) {
      final ks = _readKeyStart();
      final ke = _readKeyEnd(ks);
      _skipWs();
      _expectByte(0x3A);
      _skipWs();
      if (_keyEq1(ks, ke, 0x74)) {
        final hasT = !_tryConsumeNull();
        _pos = saved;
        return hasT;
      }
      _skipValue();
      _skipWs();
      if (_pos >= _len) break;
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      break;
    }
    _pos = saved;
    return false;
  }

  Track _compileStaticTrack(
    int kPos,
    int dimensions, {
    required double z,
    required bool gamma,
    required bool isBezier,
    required int gradientStopCount,
  }) {
    _pos = kPos;
    if (isBezier) {
      final width = _decodeBezierInto(kPos, null, 0, -1, -1, false, 0);
      final out = Float32List(width);
      out.setRange(0, width, _f32Scratch);
      return Track.constantValues(out, gamma: gamma);
    }
    if (gradientStopCount > 0) {
      final width = _decodeGradientStopsInto(kPos, gradientStopCount, null, 0);
      final out = Float32List(width);
      out.setRange(0, width, _f32Scratch);
      return Track.constantValues(out, gamma: gamma);
    }
    final pool = _comp._staticTrackPool ??= _StaticTrackPool();
    if (_b[_pos] == 0x5B) {
      final count = _readFloat32ArrayIntoScratch();
      if (count < dimensions) throw _streamBail;
      if (dimensions == 1) {
        return pool.intern1(_f32Scratch[0], gamma: gamma);
      }
      if (dimensions == 2) {
        if (count > 2 && _sampleZ != z) throw _streamBail;
        return pool.intern2(_f32Scratch[0], _f32Scratch[1], gamma: gamma);
      }
      // dimensions == 3 (RGB color)
      return pool.intern3(
        _f32Scratch[0],
        _f32Scratch[1],
        _f32Scratch[2],
        gamma: gamma,
      );
    } else {
      if (dimensions != 1) throw _streamBail;
      final v0 = _readFloat32();
      return pool.intern1(v0, gamma: gamma);
    }
  }

  /// Reads a numeric array into `_f32Scratch`, preserving the exact Z value.
  int _readFloat32ArrayIntoScratch() {
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      return 0;
    }
    var count = 0;
    while (true) {
      final d = _readDouble();
      if (d.abs() > _maxFloat32) throw _streamBail;
      if (count >= _f32Scratch.length) {
        final next32 = Float32List(_f32Scratch.length * 2);
        next32.setRange(0, count, _f32Scratch);
        _f32Scratch = next32;
      }
      if (count == 2) _sampleZ = d;
      _f32Scratch[count] = d;
      count++;
      _skipWs();
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        return count;
      }
      throw _streamBail;
    }
  }

  /// Decodes a Bezier sample `{ c, v, i, o }` (or `[ { c, v, i, o } ]`) straight
  /// into `dst[offset .. offset + count*6)` (or `_f32Scratch` if `dst == null`).
  int _decodeBezierInto(
    int samplePos,
    Float32List? dst,
    int offset,
    int expectedWidth,
    int keyIdx,
    bool isEnd,
    int kfCount,
  ) {
    _pos = samplePos;
    var wrapped = false;
    if (_b[_pos] == 0x5B) {
      wrapped = true;
      _pos++;
      _skipWs();
    }
    _expectByte(0x7B);
    _skipWs();

    bool? cVal;
    // Decode in document order. The first column determines the width
    // for all three, regardless of which of v/i/o appears first.
    const allFields = (1 << 0) | (1 << 2) | (1 << 4);
    var fields = 0, width = expectedWidth;
    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x63)) {
          cVal = _readBool();
        } else if (ke - ks == 1) {
          final field = switch (_b[ks]) {
            0x76 => 0, // v
            0x69 => 2, // i
            0x6f => 4, // o
            _ => throw _streamBail,
          };
          if ((fields & (1 << field)) != 0) throw _streamBail;
          fields |= 1 << field;
          final n = _readPointListStrided(dst, offset, field, width);
          if (width >= 0 && n * 6 != width) throw _streamBail;
          width = n * 6;
        } else {
          throw _streamBail;
        }
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    } else {
      _expectByte(0x7D);
    }
    if (wrapped) {
      _skipWs();
      _expectByte(0x5D);
    }
    if (cVal == null || fields != allFields) throw _streamBail;
    _recordClosure(keyIdx, isEnd, kfCount, cVal);
    return width;
  }

  /// Parses `[[x, y], ...]` straight into `dst[baseOffset + n*6 + fieldOff]`.
  /// When `dst == null`, writes into `_f32Scratch` (growing as needed).
  int _readPointListStrided(
    Float32List? dst,
    int baseOffset,
    int fieldOff,
    int expectedWidth,
  ) {
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) {
      _pos++;
      return 0;
    }
    var count = 0;
    var out = dst ?? _f32Scratch;
    final maxPoints = expectedWidth >= 0 ? expectedWidth ~/ 6 : -1;
    while (true) {
      _expectByte(0x5B);
      _skipWs();
      final x = _readFloat32();
      _skipWs();
      _expectByte(0x2C);
      _skipWs();
      final y = _readFloat32();
      _skipWs();
      _expectByte(0x5D);

      if (maxPoints >= 0 && count >= maxPoints) throw _streamBail;
      final point = baseOffset + count * 6;
      if (dst == null && point + 6 > out.length) {
        var nextCap = out.length * 2;
        while (nextCap < point + 6) {
          nextCap *= 2;
        }
        final next = Float32List(nextCap);
        next.setRange(0, out.length, out);
        out = _f32Scratch = next;
      }
      final idx = point + fieldOff;
      out[idx] = x;
      out[idx + 1] = y;
      count++;

      _skipWs();
      final sep = _b[_pos];
      if (sep == 0x2C) {
        _pos++;
        _skipWs();
        continue;
      }
      if (sep == 0x5D) {
        _pos++;
        return count;
      }
      throw _streamBail;
    }
  }

  int _decodeGradientStopsInto(
    int samplePos,
    int stopCount,
    Float32List? dst,
    int offset,
  ) {
    _pos = samplePos;
    final count = _readFloat32ArrayIntoScratch();
    if (count < stopCount * 4 || (count - stopCount * 4).isOdd) {
      throw _streamBail;
    }
    _linearizeGradientColors(_f32Scratch, 0, stopCount);
    if (dst != null) {
      if (offset + count > dst.length) throw _streamBail;
      dst.setRange(offset, offset + count, _f32Scratch);
    }
    return count;
  }

  int _decodeNumericSampleInto(
    int samplePos,
    int dimensions,
    double z,
    bool gamma,
    Float32List? dst,
    int offset,
  ) {
    _pos = samplePos;
    final out = dst ?? _f32Scratch;
    if (_b[_pos] == 0x5B) {
      final count = _readFloat32ArrayIntoScratch();
      if (count < dimensions) throw _streamBail;
      if (dimensions == 2 && count > 2 && _sampleZ != z) {
        throw _streamBail;
      }
      for (var i = 0; i < dimensions; i++) {
        out[offset + i] = _f32Scratch[i];
      }
      return dimensions;
    } else {
      if (dimensions != 1) throw _streamBail;
      out[offset] = _readFloat32();
      return 1;
    }
  }

  int _readEaseInto(int pos, Float64List dst) {
    _pos = pos;
    if (_b[_pos] == 0x5B) {
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x5D) throw _streamBail;
      var n = 0;
      while (true) {
        final v = _readDouble();
        if (n >= dst.length) throw _streamBail; // >8 components -> bail
        dst[n++] = v;
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x5D) {
          _pos++;
          return n;
        }
        throw _streamBail;
      }
    } else {
      dst[0] = _readDouble();
      return 1;
    }
  }

  Float32List _ensureTangents(int count) {
    var t = _comp._tangentsScratch;
    final needed = count * 4;
    if (t == null || t.length < needed) {
      t = _comp._tangentsScratch = Float32List(math.max(64, needed));
    } else {
      t.fillRange(0, needed, 0.0);
    }
    return t;
  }

  // Size the track while advancing past k. Decode the fields in a
  // second pass and keep only the next key offset, regardless of length.
  (int, int) _countKeys(int arrPos) {
    _pos = arrPos;
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) throw _streamBail;

    var count = 0, explicitEnds = 0;
    while (true) {
      count++;
      _expectByte(0x7B);
      _skipWs();
      var hasE = false, isHold = false;
      if (_pos < _len && _b[_pos] != 0x7D) {
        while (true) {
          final ks = _readKeyStart();
          final ke = _readKeyEnd(ks);
          _skipWs();
          _expectByte(0x3A);
          _skipWs();
          if (_keyEq1(ks, ke, 0x65)) {
            if (!_tryConsumeNull()) {
              hasE = true;
              _skipValue();
            }
          } else if (_keyEq1(ks, ke, 0x68)) {
            if (!_tryConsumeNull()) {
              isHold = _readDouble() == 1.0;
            }
          } else {
            _skipValue();
          }
          _skipWs();
          final sep = _b[_pos];
          if (sep == 0x2C) {
            _pos++;
            _skipWs();
            continue;
          }
          if (sep == 0x7D) {
            _pos++;
            break;
          }
          throw _streamBail;
        }
      } else {
        _expectByte(0x7D);
      }
      if (hasE) explicitEnds++;
      _skipWs();
      final sep = _b[_pos++];
      if (sep == 0x5D) {
        if (hasE && !isHold) throw _streamBail;
        break;
      }
      if (sep != 0x2C) throw _streamBail;
      _skipWs();
    }

    return (count, explicitEnds);
  }

  Track _compileAnimatedTrack(
    int arrPos,
    int count,
    int explicitEnds,
    int dimensions, {
    required double z,
    required bool separateEasing,
    required bool gamma,
    required bool isBezier,
    required int gradientStopCount,
  }) {
    var nextKey = arrPos + 1;
    var times = _comp._timesScratch;
    if (times == null || times.length < count) {
      times = _comp._timesScratch = Float64List(math.max(16, count));
    }
    var metadata = _comp._metaScratch;
    final metaCap = count * 3;
    if (metadata == null || metadata.length < metaCap) {
      metadata = _comp._metaScratch = Int32List(math.max(48, metaCap));
    }

    Float32List? tangents;
    var hasNonZeroTangent = false;
    late Float32List values;
    late int width, stride, valLen;
    var endIndex = count;
    var previousValue = 0;
    var hasAnyEase = false;
    var easingSafe = true;
    var maxEaseCount = 0;
    var maxEaseOffset = 0;

    for (var i = 0; i < count; i++) {
      _pos = nextKey;
      _skipWs();
      _expectByte(0x7B);
      _skipWs();

      // _readDouble only accepts finite values. Keep the missing-time
      // sentinel in the same unboxed register as a decoded timestamp.
      var tVal = double.nan;
      var sPos = -1, ePos = -1, oPos = -1, iPos = -1, toPos = -1, tiPos = -1;
      var hold = false;

      if (_pos < _len && _b[_pos] != 0x7D) {
        while (true) {
          final ks = _readKeyStart();
          final ke = _readKeyEnd(ks);
          _skipWs();
          _expectByte(0x3A);
          _skipWs();
          if (_keyEq1(ks, ke, 0x74)) {
            tVal = _readDouble();
          } else if (_keyEq1(ks, ke, 0x73)) {
            if (!_tryConsumeNull()) {
              sPos = _pos;
              _skipValue();
            }
          } else if (_keyEq1(ks, ke, 0x65)) {
            if (!_tryConsumeNull()) {
              ePos = _pos;
              _skipValue();
            }
          } else if (_keyEq1(ks, ke, 0x68)) {
            if (!_tryConsumeNull()) {
              hold = _readDouble() == 1.0;
            }
          } else if (_keyEq1(ks, ke, 0x6F)) {
            if (!_tryConsumeNull()) {
              oPos = _pos;
              _skipValue();
            }
          } else if (_keyEq1(ks, ke, 0x69)) {
            if (!_tryConsumeNull()) {
              iPos = _pos;
              _skipValue();
            }
          } else if (_keyEq2(ks, ke, 0x74, 0x6F)) {
            if (!_tryConsumeNull()) {
              toPos = _pos;
              _skipValue();
            }
          } else if (_keyEq2(ks, ke, 0x74, 0x69)) {
            if (!_tryConsumeNull()) {
              tiPos = _pos;
              _skipValue();
            }
          } else if (_keyEq1(ks, ke, 0x6E)) {
            _skipValue();
          } else {
            throw _streamBail;
          }
          _skipWs();
          final sep = _b[_pos];
          if (sep == 0x2C) {
            _pos++;
            _skipWs();
            continue;
          }
          if (sep == 0x7D) {
            _pos++;
            break;
          }
          throw _streamBail;
        }
      }

      if (tVal.isNaN) throw _streamBail;
      _skipWs();
      nextKey = _pos + 1;
      if (i != 0 && tVal <= times[i - 1]) throw _streamBail;
      times[i] = tVal;

      if ((toPos < 0) != (tiPos < 0)) throw _streamBail;
      if (toPos >= 0) {
        _pos = toPos;
        final n = _readFloat32ArrayIntoScratch();
        if (n < 2) throw _streamBail;
        if (dimensions != 2) {
          for (var k = 0; k < n; k++) {
            if (_f32Scratch[k] != 0.0) throw _streamBail;
          }
        }
        final tx = _f32Scratch[0], ty = _f32Scratch[1];
        if (tx != 0.0 || ty != 0.0) {
          final dst = tangents ??= _ensureTangents(count);
          dst[i * 4] = tx;
          dst[i * 4 + 1] = ty;
          hasNonZeroTangent = true;
        }
      }
      if (tiPos >= 0) {
        _pos = tiPos;
        final n = _readFloat32ArrayIntoScratch();
        if (n < 2) throw _streamBail;
        if (dimensions != 2) {
          for (var k = 0; k < n; k++) {
            if (_f32Scratch[k] != 0.0) throw _streamBail;
          }
        }
        final tx = _f32Scratch[0], ty = _f32Scratch[1];
        if (tx != 0.0 || ty != 0.0) {
          final dst = tangents ??= _ensureTangents(count);
          dst[i * 4 + 2] = tx;
          dst[i * 4 + 3] = ty;
          hasNonZeroTangent = true;
        }
      }

      if (i == 0) {
        if (sPos < 0) throw _streamBail;
        if (isBezier) {
          width = _decodeBezierInto(sPos, null, 0, -1, 0, false, count);
        } else if (gradientStopCount > 0) {
          width = _decodeGradientStopsInto(sPos, gradientStopCount, null, 0);
        } else {
          width = _decodeNumericSampleInto(sPos, dimensions, z, gamma, null, 0);
        }
        if (count == 1) {
          final out = Float32List(width);
          out.setRange(0, width, _f32Scratch);
          return Track.constantValues(out, gamma: gamma);
        }
        stride = options.useSimd && width >= 32 ? (width + 3) & ~3 : width;
        valLen = (count + explicitEnds) * stride;
        values = _comp._sampleStorage(valLen);
        values.setRange(0, width, _f32Scratch);
        if (stride > width) values.fillRange(width, stride, 0.0);
      } else {
        final offset = i * stride;
        if (sPos < 0) {
          values.setRange(offset, offset + width, values, previousValue);
        } else if (isBezier) {
          _decodeBezierInto(sPos, values, offset, width, i, false, count);
        } else if (gradientStopCount > 0) {
          final w = _decodeGradientStopsInto(
            sPos,
            gradientStopCount,
            values,
            offset,
          );
          if (w != width) throw _streamBail;
        } else {
          _decodeNumericSampleInto(sPos, dimensions, z, gamma, values, offset);
        }
        if (stride > width) {
          values.fillRange(offset + width, offset + stride, 0.0);
        }
      }

      var flags = (hold ? Keyframes.holdFlag : 0) | Keyframes.linearFlag;
      if (toPos >= 0) flags |= Keyframes.tangentFlag;
      previousValue = i * stride;
      if (ePos >= 0) {
        final offset = endIndex++ * stride;
        if (isBezier) {
          _decodeBezierInto(ePos, values, offset, width, i, true, count);
        } else if (gradientStopCount > 0) {
          final w = _decodeGradientStopsInto(
            ePos,
            gradientStopCount,
            values,
            offset,
          );
          if (w != width) throw _streamBail;
        } else {
          _decodeNumericSampleInto(ePos, dimensions, z, gamma, values, offset);
        }
        if (stride > width) {
          values.fillRange(offset + width, offset + stride, 0.0);
        }
        metadata[count + i] = previousValue = offset;
        flags |= Keyframes.endFlag;
      } else {
        metadata[count + i] = math.min(i + 1, count - 1) * stride;
      }
      metadata[2 * count + i] = 0;

      if (!hold && oPos >= 0 && iPos >= 0) {
        final oxLen = _parseEaseObj(oPos, _oxScratch, _oyScratch);
        final oyLen = _lastEaseYLen;
        final ixLen = _parseEaseObj(iPos, _ixScratch, _iyScratch);
        final iyLen = _lastEaseYLen;
        final components = math.max(
          math.max(oxLen, oyLen),
          math.max(ixLen, iyLen),
        );
        if (components != 1 &&
            components != width &&
            !(dimensions == 2 && components == 3)) {
          throw _streamBail;
        }
        if ((oxLen != 1 && oxLen != components) ||
            (oyLen != 1 && oyLen != components) ||
            (ixLen != 1 && ixLen != components) ||
            (iyLen != 1 && iyLen != components)) {
          throw _streamBail;
        }
        var n = math.min(
          separateEasing ? width : math.min(width, 1),
          components,
        );
        if (_easeScratch.length < n * 4) {
          _easeScratch = Float64List(math.max(8, n * 4));
        }
        for (var j = 0; j < n; j++) {
          final x1 = _oxScratch[oxLen == 1 ? 0 : j].clamp(0.0, 1.0);
          final y1 = _oyScratch[oyLen == 1 ? 0 : j];
          final x2 = _ixScratch[ixLen == 1 ? 0 : j].clamp(0.0, 1.0);
          final y2 = _iyScratch[iyLen == 1 ? 0 : j];
          final base = j * 4;
          _easeScratch[base] = x1;
          _easeScratch[base + 1] = y1;
          _easeScratch[base + 2] = x2;
          _easeScratch[base + 3] = y2;
          if (x1 != y1 || x2 != y2) flags &= ~Keyframes.linearFlag;
        }
        if ((flags & Keyframes.linearFlag) == 0) {
          if (n > 1) {
            var same = true;
            for (var j = 1; j < n; j++) {
              final base = j * 4;
              if (_easeScratch[base] != _easeScratch[0] ||
                  _easeScratch[base + 1] != _easeScratch[1] ||
                  _easeScratch[base + 2] != _easeScratch[2] ||
                  _easeScratch[base + 3] != _easeScratch[3]) {
                same = false;
                break;
              }
            }
            if (same) n = 1;
          }
          for (var j = 0; j < n; j++) {
            final y1 = _easeScratch[j * 4 + 1];
            final y2 = _easeScratch[j * 4 + 3];
            if (!y1.isFinite ||
                y1.abs() > 1e15 ||
                !y2.isFinite ||
                y2.abs() > 1e15) {
              easingSafe = false;
            }
          }
          final pool = _comp._easingPool ??= _EasingPool();
          final easeOff = n == 1
              ? pool.internQuad(
                  _easeScratch[0],
                  _easeScratch[1],
                  _easeScratch[2],
                  _easeScratch[3],
                )
              : pool.appendRange(_easeScratch, n * 4);
          metadata[2 * count + i] = easeOff;
          flags |= n << 4;
          hasAnyEase = true;
          if (n > maxEaseCount) maxEaseCount = n;
          if (easeOff > maxEaseOffset) maxEaseOffset = easeOff;
        }
      }
      metadata[i] = flags;
    }

    if (!hasNonZeroTangent) {
      tangents = null;
      final allowFold = _closureFlags == null;
      var anyNonHold = false;
      for (var i = 0; i < count; i++) {
        metadata[i] &= ~Keyframes.tangentFlag;
        if (i < count - 1 && (metadata[i] & Keyframes.holdFlag) == 0) {
          var eq = false;
          if (allowFold) {
            final a = i * stride;
            final b = metadata[count + i];
            eq = true;
            for (var d = 0; d < width; d++) {
              if (values[a + d] != values[b + d]) {
                eq = false;
                break;
              }
            }
          }
          if (eq) {
            metadata[i] |= Keyframes.holdFlag;
          } else {
            anyNonHold = true;
          }
        }
      }
      if (!anyNonHold) {
        hasAnyEase = false;
        easingSafe = true;
        maxEaseCount = 0;
        maxEaseOffset = 0;
        for (var i = 0; i < count; i++) {
          metadata[i] &= 0xF;
          metadata[2 * count + i] = 0;
        }
      }
    }

    final compactMeta =
        explicitEnds == 0 &&
        maxEaseCount < 16 &&
        (maxEaseOffset >> 2) < 0x800000;
    final int metaLen;
    if (compactMeta) {
      metaLen = count;
      for (var i = 0; i < count; i++) {
        metadata[i] =
            (metadata[i] & 0xFF) | ((metadata[2 * count + i] >> 2) << 8);
      }
    } else {
      metaLen = count * 3;
    }

    final easingTable = hasAnyEase
        ? _comp._easingPool!.table
        : EasingTable.empty;
    final slabPool = _comp._keyframeSlabPool ??= _KeyframeSlabPool(easingTable);
    final timesOff = slabPool.appendTimes(times, count);
    final direct = valLen >= _KeyframeSlabPool.directValues;
    final valuesOff = direct
        ? 0
        : slabPool.appendValues(
            values,
            valLen,
            align4: options.useSimd && width >= 32,
          );
    final metaOff = slabPool.appendMetadata(metadata, metaLen);
    final tangentsOff = tangents != null
        ? slabPool.appendTangents(tangents, count * 4)
        : -1;
    final valuesSafe = Keyframes.valuesRangeSimdSafe(values, 0, valLen);
    return Track.animated(
      Keyframes.slab(
        direct ? slabPool.ownValues(values) : slabPool.slab,
        count: count,
        width: width,
        stride: stride,
        timesOffset: timesOff,
        valuesOffset: valuesOff,
        valuesLength: valLen,
        metaOffset: metaOff,
        tangentsOffset: tangentsOff,
        simd: options.useSimd,
        compactMeta: compactMeta,
        valuesSafe: valuesSafe,
        easingSafe: easingSafe,
      ),
      options.useSimd,
      gamma: gamma,
    );
  }

  int _lastEaseYLen = 0;

  int _parseEaseObj(int objPos, Float64List xDst, Float64List yDst) {
    _pos = objPos;
    _expectByte(0x7B);
    _skipWs();
    var xLen = -1, yLen = -1;
    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x78)) {
          xLen = _readEaseInto(_pos, xDst);
        } else if (_keyEq1(ks, ke, 0x79)) {
          yLen = _readEaseInto(_pos, yDst);
        } else {
          throw _streamBail;
        }
        _skipWs();
        final sep = _b[_pos];
        if (sep == 0x2C) {
          _pos++;
          _skipWs();
          continue;
        }
        if (sep == 0x7D) {
          _pos++;
          break;
        }
        throw _streamBail;
      }
    }
    if (xLen <= 0 || yLen <= 0) throw _streamBail;
    _lastEaseYLen = yLen;
    return xLen;
  }
}
