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
  FastLottieOptions options,
) {
  // Expression-bearing documents require the full expression resolver.
  if (_mayContainExpressionBytes(utf8Json)) return null;
  final reader = _StreamingLottieCompiler(utf8Json, options);
  try {
    final comp = reader.compileRoot();
    return RasterScene._(comp);
  } on _StreamingBailout {
    return null;
  } on FormatException {
    return null;
  }
}

bool _mayContainExpressionBytes(Uint8List b) {
  final n = b.length;
  for (var i = 0; i < n - 3; i++) {
    if (b[i] == 0x22) {
      var j = i + 1;
      if (b[j] == 0x5C) return true; // escaped key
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
    }
  }
  return false;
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
  });

  final int layersPos;
  final double ip;
  final double op;
  final double fr;
  final bool hasIp;
  final bool hasOp;
  final bool hasFr;
}

final class _StreamingLottieCompiler {
  _StreamingLottieCompiler(this._b, this.options) : _len = _b.length;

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
  ];

  final Uint8List _b;
  final int _len;
  final FastLottieOptions options;
  int _pos = 0;
  int _depth = 0;

  // Shared command budget across root + precomps.
  final List<int> _budget = <int>[1];

  // Reusable scratch buffers across the entire compilation (0 per-track allocs).
  Int32List _kfPosScratch = Int32List(64);
  Float32List _f32Scratch = Float32List(256);
  Float64List _f64Scratch = Float64List(64);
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
    _budget[0] += count;
    if (_budget[0] > _Compiler._maxCompiledCommands) {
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
  double _readDouble({bool integerToken = false}) {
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
        if (digits < 15) mantissa = mantissa * 10 + d;
        digits++;
        p++;
      }
    }
    var fracDigits = 0;
    if (p < len && b[p] == 0x2E) {
      if (integerToken) throw _streamBail;
      p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len) {
        final d = b[p] - 0x30;
        if (d < 0 || d > 9) break;
        if (digits < 15) {
          mantissa = mantissa * 10 + d;
          fracDigits++;
        }
        digits++;
        p++;
      }
    }
    if (p < len && (b[p] == 0x65 || b[p] == 0x45)) {
      if (integerToken) throw _streamBail;
      p++;
      if (p < len && (b[p] == 0x2B || b[p] == 0x2D)) p++;
      if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
      while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
        p++;
      }
      final s = String.fromCharCodes(b, start, p);
      final parsed = double.tryParse(s);
      if (parsed == null || !parsed.isFinite) throw _streamBail;
      _pos = p;
      return parsed;
    }
    if (digits > 15) {
      final s = String.fromCharCodes(b, start, p);
      final parsed = double.tryParse(s);
      if (parsed == null || !parsed.isFinite) throw _streamBail;
      _pos = p;
      return parsed;
    }
    _pos = p;
    final val = fracDigits == 0
        ? mantissa.toDouble()
        : mantissa / _pow10[fracDigits];
    return neg ? -val : val;
  }

  @pragma('vm:prefer-inline')
  double _readFloat32() {
    final v = _readDouble();
    if (v.abs() > _maxFloat32) throw _streamBail;
    return v;
  }

  @pragma('vm:prefer-inline')
  int _readInt() {
    final d = _readDouble(integerToken: true);
    final i = d.toInt();
    if (i.toDouble() != d) throw _streamBail;
    return i;
  }

  void _skipNumber() {
    final b = _b;
    final len = _len;
    var p = _pos;
    if (p < len && b[p] == 0x2D) p++;
    if (p >= len || b[p] < 0x30 || b[p] > 0x39) throw _streamBail;
    while (p < len && b[p] >= 0x30 && b[p] <= 0x39) {
      p++;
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

  void _skipValue() {
    if (_pos >= _len) throw _streamBail;
    final c = _b[_pos];
    if (c == 0x22) {
      _skipString();
      return;
    }
    if ((c >= 0x30 && c <= 0x39) || c == 0x2D) {
      _skipNumber();
      return;
    }
    if (c == 0x74) {
      _readBool();
      return;
    }
    if (c == 0x66) {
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
      while (true) {
        _skipValue();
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
        _skipValue();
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
          _skipValue();
        } else if (_keyEqStr(ks, ke, 'assets')) {
          assetsPos = _pos;
          _skipValue();
        } else if (_keyEqStr(ks, ke, 'comps')) {
          compsPos = _pos;
          _skipValue();
        } else if (_keyEqStr(ks, ke, 'fonts') ||
            _keyEqStr(ks, ke, 'chars') ||
            _keyEqStr(ks, ke, 'slots') ||
            _keyEqStr(ks, ke, 'props')) {
          _expectEmpty();
        } else if (_keyEq1(ks, ke, 0x76) || // v
            _keyEq2(ks, ke, 0x6E, 0x6D) || // nm
            _keyEq3(ks, ke, 0x74, 0x67, 0x73) || // tgs
            _keyEqStr(ks, ke, 'markers') ||
            _keyEqStr(ks, ke, 'meta') ||
            _keyEqStr(ks, ke, 'metadata') ||
            _keyEqStr(ks, ke, 'fitz')) {
          _skipValue();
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
    return root;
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
      final childCounts = Map<_Layer, int>.identity();
      for (final entry in parents.entries) {
        final parent = byId[entry.value];
        if (parent == null) throw _streamBail;
        entry.key.parent = parent;
        parent.hasChildren = true;
        final cnt = (childCounts[parent] ?? 0) + 1;
        childCounts[parent] = cnt;
        if (cnt > 1) comp.hasSharedParents = true;
      }
      for (var i = 0; i < layers.length; i++) {
        final layer = layers[i];
        var slow = layer.parent;
        var fast = slow?.parent;
        while (fast != null) {
          if (identical(slow, fast) || identical(fast, layer)) {
            throw _streamBail;
          }
          slow = slow?.parent;
          fast = fast.parent?.parent;
        }
      }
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
            _keyEq2(ks, ke, 0x63, 0x74) || // ct
            _keyEq3(ks, ke, 0x68, 0x69, 0x78)) {
          // hix (optional metadata)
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
    final afterLayerPos = _pos;

    if (sr <= 0) throw _streamBail;
    if (ty != 0 && ty != 3 && ty != 4) throw _streamBail;

    final transform = ksPos >= 0
        ? _compileTransformAt(ksPos)
        : _Transform.identity();

    _Group? group;
    _Compiler? child;
    if (ty == 4) {
      if (shapesPos < 0) throw _streamBail;
      group = _compileGroupAt(shapesPos, 0);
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
    return res.isDrawIdentity ? _Transform.identity() : res;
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

  _Group _compileGroupAt(int arrPos, int depth) {
    if (depth > _Compiler._maxGroupDepth) throw _streamBail;
    _pos = arrPos;
    _expectByte(0x5B);
    _skipWs();

    final sources = <_PathSource>[];
    final draws = <_Draw>[];
    _Transform? transform;

    if (_pos < _len && _b[_pos] != 0x5D) {
      while (true) {
        _charge(1);
        final itemPos = _pos;
        final itemEnd = _compileShapeItem(
          itemPos,
          depth,
          sources,
          draws,
          () => transform != null,
          (t) => transform = t,
        );
        _pos = itemEnd;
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
    if (depth == 0) _Compiler._unwrapGroupShapes(group);
    return group;
  }

  /// Scans a shape item `{ ... }`, dispatches on `ty`, and returns the byte
  /// position immediately after the closing `}`.
  int _compileShapeItem(
    int objPos,
    int depth,
    List<_PathSource> sources,
    List<_Draw> draws,
    bool Function() hasTransform,
    void Function(_Transform) setTransform,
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
      if (hasTransform()) throw _streamBail;
      // Ensure 'tr' is the last item in the group array.
      _skipWs();
      if (_pos >= _len || _b[_pos] != 0x5D) throw _streamBail;
      setTransform(_compileTransformAt(objPos));
      return afterItemPos;
    }
    // 'gr'
    if (b0 == 0x67 && b1 == 0x72) {
      if (itPos < 0) throw _streamBail;
      final sub = _compileGroupAt(itPos, depth + 1);
      if (!hd) {
        sources.add(sub);
        draws.add(sub);
      }
      return afterItemPos;
    }
    // 'sh'
    if (b0 == 0x73 && b1 == 0x68) {
      if (ksPos < 0) throw _streamBail;
      final reverse = dVal == 3;
      final geom = _compileBezierTrackAt(ksPos, reverse: reverse);
      if (!hd) sources.add(_Shape(geom));
      return afterItemPos;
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
      final width = (!stroke && wPos < 0) || wPos < 0
          ? Track.one
          : _compileTrackAt(wPos, 1);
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
      return afterItemPos;
    }
    // 'gf' or 'gs'
    if (b0 == 0x67 && (b1 == 0x66 || b1 == 0x73)) {
      final stroke = b1 == 0x73;
      if (stroke) _comp.hasStroke = true;
      if (lc < 1 || lc > 3 || lj < 1 || lj > 3) throw _streamBail;
      if (gPos < 0) throw _streamBail;
      final grad = _compileGradient(tVal, gPos, sPos, ePos, hPos, aPos);
      final opacity = oPos < 0 ? Track.hundred : _compileTrackAt(oPos, 1);
      final width = (!stroke && wPos < 0) || wPos < 0
          ? Track.one
          : _compileTrackAt(wPos, 1);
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
      return afterItemPos;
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
        sources.add(_Shape(_Primitive(ellipse, pos, size, radius, dVal == 3)));
      }
      return afterItemPos;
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
          _Shape(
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
      return afterItemPos;
    }
    // 'tm' (trim path)
    if (b0 == 0x74 && b1 == 0x6D) {
      if (mVal != 1 && mVal != 2) throw _streamBail;
      final startT = sPos < 0 ? Track.zero : _compileTrackAt(sPos, 1);
      final endT = ePos < 0 ? Track.hundred : _compileTrackAt(ePos, 1);
      final offsetT = oPos < 0 ? Track.zero : _compileTrackAt(oPos, 1);
      if (!hd && sources.isNotEmpty) {
        final targets = <_Shape>[];
        void collect(List<_PathSource> list) {
          for (var i = 0; i < list.length; i++) {
            final src = list[i];
            if (src is _Shape) {
              targets.add(src);
              _charge(1);
            } else if (src is _Group) {
              collect(src.sources);
            }
          }
        }

        collect(sources);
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
      return afterItemPos;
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
          sources.add(_Shape(_MergePathSource(operands, mmVal)));
        }
      } else {
        _charge(1);
      }
      return afterItemPos;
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

  _BezierGeometry _compileBezierTrackAt(int propPos, {bool reverse = false}) {
    var closed = true;
    var hasClosed = false;
    var varies = false;
    Uint8List? closures;

    final track = _compileTrackAt(
      propPos,
      0,
      isBezier: true,
      onBezierClosed: (keyIdx, isEnd, kfCount, c) {
        if (!hasClosed) {
          closed = c;
          hasClosed = true;
        } else if (c != closed) {
          varies = true;
        }
        if (keyIdx >= 0 && (varies || closures != null)) {
          var flags = closures;
          if (flags == null) {
            flags = closures = Uint8List(kfCount * 2);
            final initCode = closed ? 1 : 2;
            for (var k = 0; k < keyIdx; k++) {
              flags[k * 2] = initCode;
            }
            if (isEnd) flags[keyIdx * 2] = initCode;
          }
          flags[keyIdx * 2 + (isEnd ? 1 : 0)] = c ? 1 : 2;
        }
      },
      canFoldEqual: () => !varies,
    );

    final closureKeys = <(bool, bool)>[];
    final keyframes = track.keyframes;
    if (varies && keyframes != null) {
      final flags = closures!;
      final starts = List<bool>.filled(keyframes.count, false);
      var previous = closed;
      for (var n = 0; n < starts.length; n++) {
        final start = n * 2 < flags.length ? flags[n * 2] : 0;
        final end = n * 2 < flags.length ? flags[n * 2 + 1] : 0;
        starts[n] = start == 0 ? previous : start == 1;
        previous = end == 0 ? starts[n] : end == 1;
      }
      final metaPool = _comp._keyframeSlabPool!;
      for (var n = 0; n < starts.length; n++) {
        final end = n * 2 < flags.length ? flags[n * 2 + 1] : 0;
        final isHold =
            (metaPool.metaAt(keyframes.metaOffset + n) & Keyframes.holdFlag) !=
            0;
        closureKeys.add((
          starts[n],
          isHold
              ? starts[n]
              : end != 0
              ? end == 1
              : starts[math.min(n + 1, starts.length - 1)],
        ));
      }
    }
    _charge(track.valueCount ~/ 6);
    return _BezierGeometry(
      track,
      hasClosed ? closed : true,
      closureKeys.isEmpty ? const [] : closureKeys,
      reverse,
    );
  }

  Track _compileTrackAt(
    int propPos,
    int dimensions, {
    double z = 0,
    bool separateEasing = false,
    bool gamma = false,
    bool isBezier = false,
    int gradientStopCount = 0,
    void Function(int keyIdx, bool isEnd, int kfCount, bool closed)?
    onBezierClosed,
    bool Function()? canFoldEqual,
  }) {
    _pos = propPos;
    _expectByte(0x7B);
    _skipWs();

    int? aVal;
    var kPos = -1;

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
          kPos = _pos;
          _skipValue();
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

    // Detect animated keyframe array: k is `[ { ...` (with key `"t"`).
    _pos = kPos;
    var isAnimated = false;
    if (_b[_pos] == 0x5B) {
      _pos++;
      _skipWs();
      if (_pos < _len && _b[_pos] == 0x7B) {
        isAnimated = aVal == 1 || _objectHasKeyT(_pos);
      } else if (aVal == 1) {
        throw _streamBail;
      }
    } else if (aVal == 1) {
      throw _streamBail;
    }

    if (!isAnimated) {
      return _compileStaticTrack(
        kPos,
        dimensions,
        z: z,
        gamma: gamma,
        isBezier: isBezier,
        gradientStopCount: gradientStopCount,
        onBezierClosed: onBezierClosed,
      );
    }

    return _compileAnimatedTrack(
      kPos,
      dimensions,
      z: z,
      separateEasing: separateEasing,
      gamma: gamma,
      isBezier: isBezier,
      gradientStopCount: gradientStopCount,
      onBezierClosed: onBezierClosed,
      canFoldEqual: canFoldEqual,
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
    void Function(int keyIdx, bool isEnd, int kfCount, bool closed)?
    onBezierClosed,
  }) {
    _pos = kPos;
    if (isBezier) {
      final width = _decodeBezierInto(
        kPos,
        null,
        0,
        -1,
        -1,
        false,
        0,
        onBezierClosed,
      );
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
        if (count > 2 && _f64Scratch[2] != z) throw _streamBail;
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

  /// Reads `[n0, n1, ...]` into `_f32Scratch` (and exact doubles into `_f64Scratch`).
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
      if (count >= _f64Scratch.length) {
        final next64 = Float64List(_f64Scratch.length * 2);
        next64.setRange(0, count, _f64Scratch);
        _f64Scratch = next64;
      }
      _f32Scratch[count] = d;
      _f64Scratch[count] = d;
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
    void Function(int keyIdx, bool isEnd, int kfCount, bool closed)?
    onBezierClosed,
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
    var vPos = -1, iPos = -1, oPos = -1;
    if (_pos < _len && _b[_pos] != 0x7D) {
      while (true) {
        final ks = _readKeyStart();
        final ke = _readKeyEnd(ks);
        _skipWs();
        _expectByte(0x3A);
        _skipWs();
        if (_keyEq1(ks, ke, 0x63)) {
          cVal = _readBool();
        } else if (_keyEq1(ks, ke, 0x76)) {
          vPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x69)) {
          iPos = _pos;
          _skipValue();
        } else if (_keyEq1(ks, ke, 0x6F)) {
          oPos = _pos;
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
    if (wrapped) {
      _skipWs();
      _expectByte(0x5D);
    }
    if (cVal == null || vPos < 0 || iPos < 0 || oPos < 0) throw _streamBail;
    onBezierClosed?.call(keyIdx, isEnd, kfCount, cVal);

    // Parse v, i, o directly into interleaved [vx, vy, ix, iy, ox, oy].
    final vCount = _readPointListStrided(vPos, dst, offset, 0, expectedWidth);
    final width = vCount * 6;
    if (expectedWidth >= 0 && width != expectedWidth) throw _streamBail;
    final target = dst ?? _f32Scratch;
    final iCount = _readPointListStrided(iPos, target, offset, 2, width);
    final oCount = _readPointListStrided(oPos, target, offset, 4, width);
    if (iCount != vCount || oCount != vCount) throw _streamBail;
    return width;
  }

  /// Parses `[[x, y], ...]` straight into `dst[baseOffset + n*6 + fieldOff]`.
  /// When `dst == null`, writes into `_f32Scratch` (growing as needed).
  int _readPointListStrided(
    int arrPos,
    Float32List? dst,
    int baseOffset,
    int fieldOff,
    int expectedWidth,
  ) {
    _pos = arrPos;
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
      final idx = baseOffset + count * 6 + fieldOff;
      if (dst == null && idx + 6 > out.length) {
        var nextCap = out.length * 2;
        while (nextCap < idx + 6) {
          nextCap *= 2;
        }
        final next = Float32List(nextCap);
        next.setRange(0, out.length, out);
        out = _f32Scratch = next;
      }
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
    dst?.setRange(offset, offset + count, _f32Scratch);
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
      if (dimensions == 2 && count > 2 && _f64Scratch[2] != z) {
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

  Track _compileAnimatedTrack(
    int arrPos,
    int dimensions, {
    required double z,
    required bool separateEasing,
    required bool gamma,
    required bool isBezier,
    required int gradientStopCount,
    void Function(int keyIdx, bool isEnd, int kfCount, bool closed)?
    onBezierClosed,
    bool Function()? canFoldEqual,
  }) {
    // Pass 1: record byte offset of each keyframe object & count explicit ends.
    _pos = arrPos;
    _expectByte(0x5B);
    _skipWs();
    if (_pos < _len && _b[_pos] == 0x5D) throw _streamBail;

    var count = 0;
    while (true) {
      if (count >= _kfPosScratch.length) {
        final next = Int32List(_kfPosScratch.length * 2);
        next.setRange(0, count, _kfPosScratch);
        _kfPosScratch = next;
      }
      _kfPosScratch[count++] = _pos;
      _skipValue();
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

    // Count explicit ends quickly (rare in modern Lottie, required for sizing).
    var explicitEnds = 0;
    for (var i = 0; i < count; i++) {
      _pos = _kfPosScratch[i];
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
      }
      if (hasE) {
        if (i == count - 1 && !isHold) throw _streamBail;
        explicitEnds++;
      }
    }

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

    Float32List ensureTangents() {
      var t = _comp._tangentsScratch;
      final needed = count * 4;
      if (t == null || t.length < needed) {
        t = _comp._tangentsScratch = Float32List(math.max(64, needed));
      } else {
        t.fillRange(0, needed, 0.0);
      }
      return tangents = t;
    }

    for (var i = 0; i < count; i++) {
      _pos = _kfPosScratch[i];
      _expectByte(0x7B);
      _skipWs();

      double? tVal;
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

      if (tVal == null) throw _streamBail;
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
          final dst = tangents ?? ensureTangents();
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
          final dst = tangents ?? ensureTangents();
          dst[i * 4 + 2] = tx;
          dst[i * 4 + 3] = ty;
          hasNonZeroTangent = true;
        }
      }

      if (i == 0) {
        if (sPos < 0) throw _streamBail;
        if (isBezier) {
          width = _decodeBezierInto(
            sPos,
            null,
            0,
            -1,
            0,
            false,
            count,
            onBezierClosed,
          );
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
        var vBuf = _comp._valuesScratch;
        if (vBuf == null || vBuf.length < valLen) {
          vBuf = _comp._valuesScratch = Float32List(math.max(256, valLen));
        }
        values = vBuf;
        values.setRange(0, width, _f32Scratch);
        if (stride > width) values.fillRange(width, stride, 0.0);
      } else {
        final offset = i * stride;
        if (sPos < 0) {
          values.setRange(offset, offset + width, values, previousValue);
        } else if (isBezier) {
          _decodeBezierInto(
            sPos,
            values,
            offset,
            width,
            i,
            false,
            count,
            onBezierClosed,
          );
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
          _decodeBezierInto(
            ePos,
            values,
            offset,
            width,
            i,
            true,
            count,
            onBezierClosed,
          );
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
      final allowFold = canFoldEqual?.call() ?? true;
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
    final valuesOff = slabPool.appendValues(
      values,
      valLen,
      align4: options.useSimd && width >= 32,
    );
    final metaOff = slabPool.appendMetadata(metadata, metaLen);
    final tangentsOff = tangents != null
        ? slabPool.appendTangents(tangents!, count * 4)
        : -1;
    final valuesSafe = Keyframes.valuesRangeSimdSafe(values, 0, valLen);
    return Track.animated(
      Keyframes.slab(
        slabPool.slab,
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
