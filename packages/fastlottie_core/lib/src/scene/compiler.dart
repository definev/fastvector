part of '../renderer/raster_core.dart';

// A diagnostic path only becomes a string when reported.
final class _JsonPath {
  const _JsonPath(this.parent, this.segment);

  static const root = _JsonPath(null, null);
  static const layers = _JsonPath(root, 'layers');

  final _JsonPath? parent;
  final Object? segment;

  _JsonPath field(String name) => _JsonPath(this, name);
  _JsonPath index(int index) => _JsonPath(this, index);

  void _write(StringBuffer out) {
    final prefix = parent;
    if (prefix == null) {
      out.write(r'$');
      return;
    }
    prefix._write(out);
    final part = segment;
    if (part is int) {
      out.write('[$part]');
    } else {
      out.write('.$part');
    }
  }

  @override
  String toString() {
    final out = StringBuffer();
    _write(out);
    return out.toString();
  }
}

// The first sample determines the width; subsequent samples write in place.
typedef _TrackDecoder =
    Float32List Function(
      dynamic raw,
      _JsonPath path,
      Float32List? output,
      int offset,
      int width,
    );

enum _LayerEffect { fill, setMatte, control, passiveControl, blur, dropShadow }

bool _isPassiveEffectControl(Object? mn) {
  if (mn is! String) return false;
  return mn.startsWith('Pseudo/') ||
      mn == 'ADBE Slider Control' ||
      mn == 'ADBE Checkbox Control' ||
      mn == 'ADBE Angle Control' ||
      mn == 'ADBE Point Control' ||
      mn == 'ADBE Point3D Control' ||
      mn == 'ADBE Color Control' ||
      mn == 'ADBE Dropdown Control';
}

_LayerEffect? _layerEffect(Map<String, dynamic> effect) => switch ((
  effect['ty'],
  effect['mn'],
)) {
  (21, 'ADBE Fill') => _LayerEffect.fill,
  (28, 'ADBE Set Matte3') => _LayerEffect.setMatte,
  (5, 'ADBE Layer Control') => _LayerEffect.control,
  (5, final mn) when _isPassiveEffectControl(mn) => _LayerEffect.passiveControl,
  (29, 'ADBE Gaussian Blur 2') || (29, null) => _LayerEffect.blur,
  (25, 'ADBE Drop Shadow') || (25, null) => _LayerEffect.dropShadow,
  _ => null,
};

final class _EasingPool {
  final EasingTable table = EasingTable(Float64List(64));
  final Map<int, Object> _intern = <int, Object>{};
  final ByteData _bits = ByteData(8);
  int _length = 0;

  int _hashDouble(double v) {
    _bits.setFloat64(0, v == 0.0 ? 0.0 : v, Endian.little);
    return (_bits.getUint32(0, Endian.little) * 0x9e3779b1) ^
        _bits.getUint32(4, Endian.little);
  }

  void _ensureCapacity(int needed) {
    var data = table.data;
    if (needed <= data.length) return;
    var nextCap = data.length < 64 ? 64 : data.length * 2;
    while (nextCap < needed) {
      nextCap *= 2;
    }
    final next = Float64List(nextCap);
    next.setRange(0, _length, data);
    table.data = next;
  }

  int internQuad(double x1, double y1, double x2, double y2) {
    var h = _hashDouble(x1);
    h = (h * 0x01000193) ^ _hashDouble(y1);
    h = (h * 0x01000193) ^ _hashDouble(x2);
    h = ((h * 0x01000193) ^ _hashDouble(y2)) & 0x3fffffff;
    final data = table.data;
    final existing = _intern[h];
    if (existing is int) {
      if (data[existing] == x1 &&
          data[existing + 1] == y1 &&
          data[existing + 2] == x2 &&
          data[existing + 3] == y2) {
        return existing;
      }
    } else if (existing is List<int>) {
      for (var i = 0; i < existing.length; i++) {
        final off = existing[i];
        if (data[off] == x1 &&
            data[off + 1] == y1 &&
            data[off + 2] == x2 &&
            data[off + 3] == y2) {
          return off;
        }
      }
    }
    final off = _length;
    _ensureCapacity(off + 4);
    final dst = table.data;
    dst[off] = x1;
    dst[off + 1] = y1;
    dst[off + 2] = x2;
    dst[off + 3] = y2;
    _length = off + 4;
    if (existing == null) {
      _intern[h] = off;
    } else if (existing is int) {
      _intern[h] = <int>[existing, off];
    } else {
      (existing as List<int>).add(off);
    }
    return off;
  }

  int appendRange(Float64List src, int count) {
    final off = _length;
    _ensureCapacity(off + count);
    table.data.setRange(off, off + count, src);
    _length = off + count;
    return off;
  }

  void finalize() {
    if (_length == 0) {
      table.data = Keyframes.emptyEasing;
    } else if (_length < table.data.length) {
      final exact = Float64List(_length);
      exact.setRange(0, _length, table.data);
      table.data = exact;
    }
    _intern.clear();
  }
}

final class _KeyframeSlabPool {
  _KeyframeSlabPool(EasingTable easingTable)
    : slab = KeyframeSlab(
        times: KeyframeSlab.emptyF64,
        values: KeyframeSlab.emptyF32,
        metadata: KeyframeSlab.emptyI32,
        tangents: KeyframeSlab.emptyF32,
        easingTable: easingTable,
      );

  static const int _f64Chunk = 256; // 2 KB
  static const int _f32Chunk = 1024; // 4 KB
  static const int _i32Chunk = 512; // 2 KB

  final KeyframeSlab slab;
  // Large sample arrays can be filled in their final location. All other
  // columns remain shared, as do small tracks whose headers would dominate.
  static const directValues = 512; // 2 KiB of samples
  List<KeyframeSlab>? _wide;

  KeyframeSlab ownValues(Float32List samples) {
    final track = KeyframeSlab(
      times: KeyframeSlab.emptyF64,
      values: samples,
      metadata: KeyframeSlab.emptyI32,
      tangents: KeyframeSlab.emptyF32,
      easingTable: slab.easingTable,
    );
    (_wide ??= []).add(track);
    return track;
  }

  final List<Float64List> _timesChunks = <Float64List>[];
  final List<Float32List> _valuesChunks = <Float32List>[];
  final List<Int32List> _metaChunks = <Int32List>[];
  final List<Float32List> _tangentsChunks = <Float32List>[];
  int _timesLen = 0;
  int _valuesLen = 0;
  int _metaLen = 0;
  int _tangentsLen = 0;

  int appendTimes(Float64List src, int count) {
    final off = _timesLen;
    var rem = count;
    var srcOff = 0;
    while (rem > 0) {
      final chunkIdx = _timesLen ~/ _f64Chunk;
      final inChunk = _timesLen - chunkIdx * _f64Chunk;
      if (chunkIdx == _timesChunks.length) {
        _timesChunks.add(Float64List(_f64Chunk));
      }
      final take = math.min(rem, _f64Chunk - inChunk);
      _timesChunks[chunkIdx].setRange(inChunk, inChunk + take, src, srcOff);
      _timesLen += take;
      srcOff += take;
      rem -= take;
    }
    return off;
  }

  int appendValues(Float32List src, int count, {bool align4 = false}) {
    if (align4) {
      final pad = ((_valuesLen + 3) & ~3) - _valuesLen;
      if (pad > 0) {
        _valuesLen += pad;
        while ((_valuesLen + _f32Chunk - 1) ~/ _f32Chunk >
            _valuesChunks.length) {
          _valuesChunks.add(Float32List(_f32Chunk));
        }
      }
    }
    final off = _valuesLen;
    var rem = count;
    var srcOff = 0;
    while (rem > 0) {
      final chunkIdx = _valuesLen ~/ _f32Chunk;
      final inChunk = _valuesLen - chunkIdx * _f32Chunk;
      if (chunkIdx == _valuesChunks.length) {
        _valuesChunks.add(Float32List(_f32Chunk));
      }
      final take = math.min(rem, _f32Chunk - inChunk);
      _valuesChunks[chunkIdx].setRange(inChunk, inChunk + take, src, srcOff);
      _valuesLen += take;
      srcOff += take;
      rem -= take;
    }
    return off;
  }

  int appendMetadata(Int32List src, int count) {
    final off = _metaLen;
    var rem = count;
    var srcOff = 0;
    while (rem > 0) {
      final chunkIdx = _metaLen ~/ _i32Chunk;
      final inChunk = _metaLen - chunkIdx * _i32Chunk;
      if (chunkIdx == _metaChunks.length) {
        _metaChunks.add(Int32List(_i32Chunk));
      }
      final take = math.min(rem, _i32Chunk - inChunk);
      _metaChunks[chunkIdx].setRange(inChunk, inChunk + take, src, srcOff);
      _metaLen += take;
      srcOff += take;
      rem -= take;
    }
    return off;
  }

  int appendTangents(Float32List src, int count) {
    final off = _tangentsLen;
    var rem = count;
    var srcOff = 0;
    while (rem > 0) {
      final chunkIdx = _tangentsLen ~/ _f32Chunk;
      final inChunk = _tangentsLen - chunkIdx * _f32Chunk;
      if (chunkIdx == _tangentsChunks.length) {
        _tangentsChunks.add(Float32List(_f32Chunk));
      }
      final take = math.min(rem, _f32Chunk - inChunk);
      _tangentsChunks[chunkIdx].setRange(inChunk, inChunk + take, src, srcOff);
      _tangentsLen += take;
      srcOff += take;
      rem -= take;
    }
    return off;
  }

  double valueAt(int index) {
    final chunkIdx = index ~/ _f32Chunk;
    return _valuesChunks[chunkIdx][index - chunkIdx * _f32Chunk];
  }

  int metaAt(int index) {
    final chunkIdx = index ~/ _i32Chunk;
    return _metaChunks[chunkIdx][index - chunkIdx * _i32Chunk];
  }

  void finalize(EasingTable easingTable) {
    slab.easingTable = easingTable;
    if (_timesLen > 0) {
      final out = Float64List(_timesLen);
      var dst = 0;
      for (var i = 0; i < _timesChunks.length && dst < _timesLen; i++) {
        final take = math.min(_f64Chunk, _timesLen - dst);
        out.setRange(dst, dst + take, _timesChunks[i]);
        dst += take;
      }
      slab.times = out;
    }
    _timesChunks.clear();

    if (_valuesLen > 0) {
      final out = Float32List(_valuesLen);
      var dst = 0;
      for (var i = 0; i < _valuesChunks.length && dst < _valuesLen; i++) {
        final take = math.min(_f32Chunk, _valuesLen - dst);
        out.setRange(dst, dst + take, _valuesChunks[i]);
        dst += take;
      }
      slab.values = out;
    }
    _valuesChunks.clear();
    slab.invalidateSimdView();

    if (_metaLen > 0) {
      final out = Int32List(_metaLen);
      var dst = 0;
      for (var i = 0; i < _metaChunks.length && dst < _metaLen; i++) {
        final take = math.min(_i32Chunk, _metaLen - dst);
        out.setRange(dst, dst + take, _metaChunks[i]);
        dst += take;
      }
      slab.metadata = out;
    }
    _metaChunks.clear();

    if (_tangentsLen > 0) {
      final out = Float32List(_tangentsLen);
      var dst = 0;
      for (var i = 0; i < _tangentsChunks.length && dst < _tangentsLen; i++) {
        final take = math.min(_f32Chunk, _tangentsLen - dst);
        out.setRange(dst, dst + take, _tangentsChunks[i]);
        dst += take;
      }
      slab.tangents = out;
    }
    _tangentsChunks.clear();
    final wide = _wide;
    if (wide != null) {
      for (final track in wide) {
        track.times = slab.times;
        track.metadata = slab.metadata;
        track.tangents = slab.tangents;
        track.easingTable = easingTable;
      }
    }
  }
}

final class _StaticTrackPool {
  final Map<int, Object> _map = <int, Object>{};
  final Float32List _f32 = Float32List(1);
  late final Uint32List _u32 = _f32.buffer.asUint32List();

  int _f32Bits(double v) {
    _f32[0] = v;
    return _u32[0];
  }

  Track intern1(double v0, {bool gamma = false}) {
    if (!gamma) {
      if (v0 == 0.0) return Track.zero;
      if (v0 == 1.0) return Track.one;
      if (v0 == 100.0) return Track.hundred;
    }
    final b0 = _f32Bits(v0);
    final h = (((gamma ? 0x10 : 0x01) * 0x01000193) ^ b0) & 0x3fffffff;
    final existing = _map[h];
    if (existing is Track) {
      final c = existing.constant!;
      if (existing.gamma == gamma && c.length == 1 && _f32Bits(c[0]) == b0) {
        return existing;
      }
    } else if (existing is List<Track>) {
      for (var i = 0; i < existing.length; i++) {
        final t = existing[i];
        final c = t.constant!;
        if (t.gamma == gamma && c.length == 1 && _f32Bits(c[0]) == b0) {
          return t;
        }
      }
    }
    final created = Track.constantValues(
      Float32List(1)..[0] = v0,
      gamma: gamma,
    );
    _put(h, existing, created);
    return created;
  }

  Track intern2(double v0, double v1, {bool gamma = false}) {
    if (!gamma) {
      if (v0 == 0.0 && v1 == 0.0) return Track.zero2;
      if (v0 == 100.0 && v1 == 100.0) return Track.hundred2;
    }
    final b0 = _f32Bits(v0);
    final b1 = _f32Bits(v1);
    var h = ((gamma ? 0x20 : 0x02) * 0x01000193) ^ b0;
    h = ((h * 0x01000193) ^ b1) & 0x3fffffff;
    final existing = _map[h];
    if (existing is Track) {
      final c = existing.constant!;
      if (existing.gamma == gamma &&
          c.length == 2 &&
          _f32Bits(c[0]) == b0 &&
          _f32Bits(c[1]) == b1) {
        return existing;
      }
    } else if (existing is List<Track>) {
      for (var i = 0; i < existing.length; i++) {
        final t = existing[i];
        final c = t.constant!;
        if (t.gamma == gamma &&
            c.length == 2 &&
            _f32Bits(c[0]) == b0 &&
            _f32Bits(c[1]) == b1) {
          return t;
        }
      }
    }
    final buf = Float32List(2)
      ..[0] = v0
      ..[1] = v1;
    final created = Track.constantValues(buf, gamma: gamma);
    _put(h, existing, created);
    return created;
  }

  Track intern3(double v0, double v1, double v2, {bool gamma = false}) {
    final b0 = _f32Bits(v0);
    final b1 = _f32Bits(v1);
    final b2 = _f32Bits(v2);
    var h = ((gamma ? 0x30 : 0x03) * 0x01000193) ^ b0;
    h = (h * 0x01000193) ^ b1;
    h = ((h * 0x01000193) ^ b2) & 0x3fffffff;
    final existing = _map[h];
    if (existing is Track) {
      final c = existing.constant!;
      if (existing.gamma == gamma &&
          c.length == 3 &&
          _f32Bits(c[0]) == b0 &&
          _f32Bits(c[1]) == b1 &&
          _f32Bits(c[2]) == b2) {
        return existing;
      }
    } else if (existing is List<Track>) {
      for (var i = 0; i < existing.length; i++) {
        final t = existing[i];
        final c = t.constant!;
        if (t.gamma == gamma &&
            c.length == 3 &&
            _f32Bits(c[0]) == b0 &&
            _f32Bits(c[1]) == b1 &&
            _f32Bits(c[2]) == b2) {
          return t;
        }
      }
    }
    final buf = Float32List(3)
      ..[0] = v0
      ..[1] = v1
      ..[2] = v2;
    final created = Track.constantValues(buf, gamma: gamma);
    _put(h, existing, created);
    return created;
  }

  void _put(int h, Object? existing, Track created) {
    if (existing == null) {
      _map[h] = created;
    } else if (existing is Track) {
      _map[h] = <Track>[existing, created];
    } else {
      (existing as List<Track>).add(created);
    }
  }
}

class _Compiler {
  _Compiler(this.options, [this._overrides = const {}]);
  Map<String, Track> _overrides;
  static const _optionalLayerMetadata = {'hix'};
  static const _layerFields = {
    'ddd',
    'ind',
    'ty',
    'nm',
    'sr',
    'st',
    'ip',
    'op',
    'ks',
    'shapes',
    'parent',
    'ao',
    'bm',
    'tt',
    'td',
    'tp',
    'masksProperties',
    'hasMask',
    'ef',
    'hd',
    'cl',
    'ln',
    'refId',
    'w',
    'h',
    'ct',
    'sw',
    'sh',
    'sc',
    'tm',
    'sy',
  };
  static const _layerFieldsWithHix = {..._layerFields, 'hix'};
  static const double _maxFrameSpan = 36000;
  static const double _minFrameRate = 1e-3;
  static const double _maxFrameRate = 10000;
  static const int _maxCompiledCommands = 200000;
  static const int _maxGroupDepth = 64;
  static final VectorPaint _matteIsolationPaint = VectorPaint();

  final FastLottieOptions options;
  late double width, height, start, end, fps;
  late final Rect2D boundsRect = Rect2D.fromLTWH(0, 0, width, height);
  final layers = <_Layer>[];
  var commands = 1;
  bool hasStroke = false;
  bool needsVectorWorker = false;
  late List<_Style> slotPaints = _slotPaints(this);
  Map<String, Track>? _slotTracks;
  bool hasSharedParents = false;
  List<LottieImageAsset> imageAssets = const <LottieImageAsset>[];
  List<LottieMarker> markers = const <LottieMarker>[];
  late final bool isStatic = isStaticInRange(start, end);
  late final bool hasNonNormalBlend = layers.any((l) => l.usesNonNormalBlend);
  List<int>? _commandBudget;
  Map<String, String>? _warnings;
  _EasingPool? _easingPool;
  _KeyframeSlabPool? _keyframeSlabPool;
  _StaticTrackPool? _staticTrackPool;
  Float64List? _easeScratch;
  Float64List? _timesScratch;
  Int32List? _metaScratch;
  Float32List? _valuesScratch;
  Float32List? _tangentsScratch;
  List<(List<_PathSource>, List<_Draw>)>? _groupBuilders;
  Map<int, Object>? _staticTransforms;

  // Ordinary static transforms with interned constant tracks have no
  // instance-specific timing or edits. Keep their cached matrix shared too.
  _Transform _internTransform(_Transform value) {
    if (value.isDrawIdentity) return _Transform.identity();
    if (!value.isStatic ||
        options.needsIndex ||
        value.x != null ||
        value.y != null ||
        value.skew != null ||
        value.skewAxis != null) {
      return value;
    }
    final a = value.anchor,
        p = value.position,
        s = value.scale,
        r = value.rotation,
        o = value.opacity;
    var h = identityHashCode(a);
    h = (h * 0x01000193) ^ identityHashCode(p);
    h = (h * 0x01000193) ^ identityHashCode(s);
    h = (h * 0x01000193) ^ identityHashCode(r);
    h = ((h * 0x01000193) ^ identityHashCode(o)) & 0x3fffffff;
    final table = _staticTransforms ??= <int, Object>{};
    final existing = table[h];
    if (existing is _Transform) {
      if (identical(existing.anchor, a) &&
          identical(existing.position, p) &&
          identical(existing.scale, s) &&
          identical(existing.rotation, r) &&
          identical(existing.opacity, o)) {
        return existing;
      }
      table[h] = <_Transform>[existing, value];
      return value;
    }
    if (existing is List<_Transform>) {
      for (var i = 0; i < existing.length; i++) {
        final t = existing[i];
        if (identical(t.anchor, a) &&
            identical(t.position, p) &&
            identical(t.scale, s) &&
            identical(t.rotation, r) &&
            identical(t.opacity, o)) {
          return t;
        }
      }
      existing.add(value);
      return value;
    }
    table[h] = value;
    return value;
  }

  Float32List _sampleStorage(int length) {
    if (length >= _KeyframeSlabPool.directValues) return Float32List(length);
    final scratch = _valuesScratch;
    if (scratch != null && scratch.length >= length) return scratch;
    return _valuesScratch = Float32List(math.max(256, length));
  }

  void _finalizeCompilePools({bool tightenOpacity = true}) {
    _easingPool?.finalize();
    final easingTable = _easingPool?.table ?? EasingTable.empty;
    _keyframeSlabPool?.finalize(easingTable);
    if (tightenOpacity) {
      _tightenLayerLifetimes();
    }
    _easingPool = null;
    _keyframeSlabPool = null;
    _staticTrackPool = null;
    _slotTracks = null;
    _overrides = const {};
    _easeScratch = null;
    _timesScratch = null;
    _metaScratch = null;
    _valuesScratch = null;
    _tangentsScratch = null;
    _commandBudget = null;
    _groupBuilders = null;
    _staticTransforms = null;
  }

  void _tightenLayerLifetimes() {
    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      if (layer.hidden || !layer.hasContent) continue;
      final (tightIp, tightOp) = _tightenOpacityLifetime(
        layer.ip,
        layer.op,
        layer.transform.opacity,
      );
      layer.ip = tightIp;
      layer.op = tightOp;
    }
  }

  bool get _lenient => options.compliance == FastLottieCompliance.lenient;
  Uint16List? _canonicalSourceFrames;
  _FlatScene? _flatScene;
  _FlatScene get flatScene => _flatScene ??= _FlatScene.compile(this);
  bool get hasCanonicalSourceFrames =>
      isStatic || _canonicalSourceFrames != null;

  // Build lazily on the second resident draw. Posters, subframes and
  // shared worker targets do not need a source frame table here.
  bool sameSourceSample(double previous, double frame) {
    if (!(previous >= start &&
        previous < end &&
        frame >= start &&
        frame < end)) {
      return false;
    }
    if (frame == previous) return true;
    final a = (previous - start).round();
    final b = (frame - start).round();
    if (start + a != previous || start + b != frame) return false;
    final count = (end - start).ceil();
    return canonicalSourceFrame(a, count) == canonicalSourceFrame(b, count);
  }

  /// Returns the earliest source frame index in `0..totalFrames-1` whose
  /// rendered pixels are guaranteed to match source frame [index], or [index]
  /// itself when temporal folding does not apply.
  int canonicalSourceFrame(int index, int sourceTotalFrames) {
    if (index <= 0 || index >= sourceTotalFrames || start + index >= end) {
      return index;
    }
    if (isStatic) return 0;
    if (sourceTotalFrames > 8192) return index;
    var table = _canonicalSourceFrames;
    if (table == null || table.length != sourceTotalFrames) {
      table = _canonicalSourceFrames = _buildCanonicalSourceFrames(
        sourceTotalFrames,
      );
    }
    return table[index];
  }

  Uint16List _buildCanonicalSourceFrames(int totalFrames) {
    final changes = _FrameChanges(start, totalFrames);
    changes.collect(this, 0, 1, 0, totalFrames);
    return changes.finish();
  }

  bool isStaticInRange(
    double rangeStart,
    double rangeEnd, {
    bool startClosed = true,
    bool endClosed = false,
  }) => layers.every(
    (l) => l.isStaticInRange(
      rangeStart,
      rangeEnd,
      startClosed: startClosed,
      endClosed: endClosed,
    ),
  );

  void _chargeCommands(int count, _JsonPath path) {
    commands += count;
    final budget = _commandBudget;
    if (budget != null) {
      budget[0] += count;
      if (budget[0] > _maxCompiledCommands) {
        fail(
          path,
          'Composition exceeds command budget ($_maxCompiledCommands)',
        );
      }
    } else if (commands > _maxCompiledCommands) {
      fail(path, 'Composition exceeds command budget ($_maxCompiledCommands)');
    }
  }

  void dispose() {}

  Never fail(_JsonPath path, String feature) =>
      throw UnsupportedLottieException(path.toString(), feature);
  Map<String, dynamic> map(dynamic value, _JsonPath path) {
    if (value is! Map<String, dynamic>) fail(path, 'Expected object');
    return value;
  }

  @pragma('vm:prefer-inline')
  double number(dynamic value, _JsonPath path, [Object? segment]) {
    if (value is! num || !value.isFinite) {
      fail(switch (segment) {
        int i => path.index(i),
        String field => path.field(field),
        _ => path,
      }, 'Expected finite number');
    }
    return value.toDouble();
  }

  @pragma('vm:prefer-inline')
  double float32Number(dynamic value, _JsonPath path, [Object? segment]) {
    final v = number(value, path, segment);
    if (v.abs() > Track.maxFiniteFloat32) {
      fail(switch (segment) {
        int i => path.index(i),
        String field => path.field(field),
        _ => path,
      }, 'Number exceeds float32 range');
    }
    return v;
  }

  @pragma('vm:prefer-inline')
  int? _asInt(dynamic value) => value is int ? value : null;

  @pragma('vm:prefer-inline')
  int? _asIntOrDefault(dynamic value, int defaultValue) =>
      value == null ? defaultValue : (value is int ? value : null);

  void _warn(_JsonPath path, String message) {
    _warnings?[path.toString()] = message;
  }

  void check(
    Map<String, dynamic> m,
    _JsonPath path,
    Set<String> allowed, {
    Set<String> optionalMetadata = const {},
  }) {
    for (final k in m.keys) {
      if (allowed.contains(k)) continue;
      if (_lenient &&
          (identical(path, _JsonPath.root) || optionalMetadata.contains(k))) {
        _warn(path.field(k), 'Ignored extra metadata');
      } else {
        fail(path.field(k), 'Unsupported field');
      }
    }
  }

  void zero(Map<String, dynamic> m, String key, _JsonPath path) {
    if (m[key] != null && m[key] != 0 && m[key] != false) {
      fail(path.field(key), 'Unsupported nonzero $key');
    }
  }

  void empty(Map<String, dynamic> m, String key, _JsonPath path) {
    final value = m[key];
    if (value != null &&
        !(value is List && value.isEmpty) &&
        !(value is Map && value.isEmpty)) {
      fail(path.field(key), 'Unsupported $key');
    }
  }

  void compile(
    Map<String, dynamic> json, {
    _JsonPath documentPath = _JsonPath.root,
    Map<String, (Map<String, dynamic>, _JsonPath)>? assetModels,
    Map<String, Uint8List> bundleImages = const <String, Uint8List>{},
    Map<String, LottieImageAsset>? compiledImages,
    Map<String, dynamic>? slots,
    _PropertyIndex? index,
    Set<String> precompStack = const {},
    Map<(String, double, double, double, double), _Compiler>? precompTemplates,
    List<int>? commandBudget,
    bool? mayHaveExpressions,
    Map<String, String>? warnings,
  }) {
    _warnings = warnings;
    final layersPath = identical(documentPath, _JsonPath.root)
        ? _JsonPath.layers
        : documentPath.field('layers');
    final checkExpressions =
        mayHaveExpressions ?? lottieJsonMayHaveExpressions(json) ?? true;
    _commandBudget = commandBudget ?? <int>[1];
    check(json, _JsonPath.root, const {
      'v',
      'fr',
      'ip',
      'op',
      'w',
      'h',
      'nm',
      'ddd',
      'assets',
      'layers',
      'markers',
      'meta',
      'fonts',
      'chars',
      'slots',
      'tgs',
      'comps',
      'fitz',
      'props',
    });
    zero(json, 'ddd', _JsonPath.root);
    final rawSlots = json['slots'];
    if (rawSlots != null && !(rawSlots is List && rawSlots.isEmpty)) {
      slots = map(rawSlots, _JsonPath.root.field('slots'));
      if (slots.isNotEmpty) needsVectorWorker = true;
    }
    for (final key in const ['fonts', 'chars', 'props']) {
      if (_lenient && key == 'fonts') {
        final fonts = json[key];
        if (fonts is Map &&
            fonts.length == 1 &&
            fonts['list'] is List &&
            (fonts['list'] as List).isEmpty) {
          _warn(_JsonPath.root.field(key), 'Ignored empty font list');
          continue;
        }
      }
      empty(json, key, _JsonPath.root);
    }
    width = number(json['w'], _JsonPath.root.field('w'));
    height = number(json['h'], _JsonPath.root.field('h'));
    if (identical(documentPath, _JsonPath.root)) {
      markers = _parseMarkers(json['markers'], _JsonPath.root.field('markers'));
    }
    start = number(json['ip'], _JsonPath.root.field('ip'));
    end = number(json['op'], _JsonPath.root.field('op'));
    fps = number(json['fr'], _JsonPath.root.field('fr'));
    final frameSpan = end - start;
    if (width <= 0 ||
        height <= 0 ||
        fps < _minFrameRate ||
        fps > _maxFrameRate ||
        frameSpan <= 0 ||
        frameSpan > _maxFrameSpan) {
      fail(_JsonPath.root, 'Invalid bounds/timing');
    }
    final assets = assetModels ?? <String, (Map<String, dynamic>, _JsonPath)>{};
    if (assetModels == null) {
      for (final field in const ['assets', 'comps']) {
        final definitions = json[field] ?? const [];
        if (definitions is! List) {
          fail(_JsonPath.root.field(field), 'Expected asset definitions');
        }
        for (var i = 0; i < definitions.length; i++) {
          final at = _JsonPath.root.field(field).index(i);
          final definition = map(definitions[i], at);
          final id = definition['id'];
          if (id is! String) {
            fail(_JsonPath.root.field(field), 'Expected asset id');
          }
          assets[id] = (definition, at);
        }
      }
    }
    final list = json['layers'];
    if (list is! List) fail(layersPath, 'Expected layers');
    final precomps =
        precompTemplates ??
        <(String, double, double, double, double), _Compiler>{};
    final imagesById = compiledImages ?? <String, LottieImageAsset>{};
    final isRootCompile = compiledImages == null;
    final paths = _ShapePathCompiler(this, list, layersPath);
    final byId = <int, _Layer>{};
    final parents = <_Layer, int>{};
    final expressions = _ExpressionResolver(this);
    final setMattes = <_Layer, (int, _JsonPath)>{};
    for (var i = 0; i < list.length; i++) {
      final path = layersPath.index(i);
      _chargeCommands(1, path);
      final m = map(list[i], path);
      check(
        m,
        path,
        m['hix'] is int ? _layerFieldsWithHix : _layerFields,
        optionalMetadata: _optionalLayerMetadata,
      );
      final bm = _asIntOrDefault(m['bm'], 0);
      if (bm == null || bm < 0 || bm > 16) {
        fail(path.field('bm'), 'Blend mode ${m['bm']}');
      }
      zero(m, 'ddd', path);
      final aoRaw = m['ao'];
      if (aoRaw != null &&
          aoRaw != 0 &&
          aoRaw != 1 &&
          aoRaw != false &&
          aoRaw != true) {
        fail(path.field('ao'), 'Invalid auto-orient flag');
      }
      final autoOrient = aoRaw == 1 || aoRaw == true;
      if (m['hasMask'] != null &&
          m['hasMask'] is! bool &&
          m['hasMask'] != 0 &&
          m['hasMask'] != 1) {
        fail(path.field('hasMask'), 'Expected boolean hasMask');
      }
      final matteType = _asIntOrDefault(m['tt'], 0);
      if (matteType == null || matteType < 0 || matteType > 4) {
        fail(path.field('tt'), 'Matte type');
      }
      if (m['tp'] != null) {
        final tp = _asInt(m['tp']);
        if (tp == null) fail(path.field('tp'), 'Invalid matte parent id');
        if (matteType == 0 && tp != 0) {
          fail(path.field('tp'), 'Unsupported nonzero tp without matte type');
        }
      }
      if (m['td'] != null && m['td'] != 0 && m['td'] != 1) {
        fail(path.field('td'), 'Matte source flag');
      }
      final masks = _compileMasks(
        m['masksProperties'],
        path.field('masksProperties'),
      );
      if (checkExpressions) expressions.resolveLayer(m, path);
      final stretch = number(m['sr'] ?? 1, path.field('sr'));
      if (stretch == 0) {
        fail(path.field('sr'), 'Invalid zero time stretch');
      }
      final type = m['ty'];
      if (type != 4 && type != 3 && type != 0 && type != 1 && type != 2) {
        fail(path.field('ty'), 'Layer type $type');
      }
      final (fillEffect, setMatte, blurEffect, efDropShadow) = _effects(
        m['ef'],
        path.field('ef'),
        list,
      );
      final (shadow, syDropShadow) = _layerStyles(m['sy'], path.field('sy'));
      final dropShadow = efDropShadow ?? syDropShadow;
      if (shadow != null && fillEffect != null) {
        fail(path.field('ef'), 'Fill with Inner Shadow');
      }
      if (setMatte != null && (type != 4 || matteType != 0 || bm != 0)) {
        fail(
          setMatte.$2,
          'Set Matte requires a normal shape layer without a track matte',
        );
      }
      index?.push(m['nm']);
      final transform = _transform(
        m['ks'],
        path.field('ks'),
        slots,
        autoOrient,
      );
      _Group? group;
      if (type == 4) {
        group = _group(m['shapes'], path.field('shapes'), paths, slots, index);
      } else if (type == 1) {
        final sw = number(m['sw'] ?? 0, path.field('sw'));
        final sh = number(m['sh'] ?? 0, path.field('sh'));
        final sc = m['sc'];
        if (sc is String && sc.isEmpty) {
          // Empty solid color string represents a transparent solid (no draw).
        } else {
          if (sc is! String || !sc.startsWith('#')) {
            fail(path.field('sc'), 'Invalid solid color');
          }
          final hex = sc.substring(1);
          final int? parsedRgb;
          if (hex.length == 6 && _isHexDigits(hex)) {
            parsedRgb = int.tryParse(hex, radix: 16);
          } else if (hex.length == 3 && _isHexDigits(hex)) {
            final v = int.tryParse(hex, radix: 16);
            if (v == null) {
              parsedRgb = null;
            } else {
              final r4 = (v >> 8) & 0xf;
              final g4 = (v >> 4) & 0xf;
              final b4 = v & 0xf;
              parsedRgb = ((r4 * 17) << 16) | ((g4 * 17) << 8) | (b4 * 17);
            }
          } else {
            parsedRgb = null;
          }
          if (parsedRgb == null) {
            fail(path.field('sc'), 'Invalid solid color');
          }
          final rgb = parsedRgb;
          final r = ((rgb >> 16) & 0xff) / 255.0;
          final g = ((rgb >> 8) & 0xff) / 255.0;
          final b = (rgb & 0xff) / 255.0;
          final pos = (_staticTrackPool ??= _StaticTrackPool()).intern2(
            sw * 0.5,
            sh * 0.5,
          );
          final size = _staticTrackPool!.intern2(sw, sh);
          final radius = Track.zero;
          final shape = _Primitive(false, pos, size, radius, false);
          final color = _staticTrackPool!.intern3(r, g, b, gamma: true);
          final opacity = Track.hundred;
          final width = Track.one;
          final style = _Style(
            [shape],
            color,
            opacity,
            width,
            false,
            false,
            1,
            1,
            4.0,
          );
          group = _Group([shape], [style], _Transform.identity());
          index?.paint(style, m);
        }
      }
      _Compiler? child;
      LottieImageAsset? imageAsset;
      if (type == 2) {
        final id = m['refId'];
        final definition = assets[id];
        if (id is! String || definition == null) {
          fail(path.field('refId'), 'Missing image asset');
        }
        imageAsset = imagesById[id];
        if (imageAsset == null) {
          final (asset, assetPath) = definition;
          final rawPath = asset['p'];
          if (rawPath is! String || rawPath.isEmpty) {
            fail(assetPath.field('p'), 'Missing image asset path');
          }
          final rawDir = asset['u'];
          final dir = rawDir is String ? rawDir : '';
          final authoredW = asset['w'] != null
              ? number(asset['w'], assetPath.field('w'))
              : 0.0;
          final authoredH = asset['h'] != null
              ? number(asset['h'], assetPath.field('h'))
              : 0.0;
          final encoded =
              LottieImageAsset.decodeDataUri(rawPath) ??
              LottieImageAsset.lookupBundleImage(bundleImages, dir, rawPath);
          if (encoded == null) {
            if (_lenient) {
              _warn(
                assetPath.field('p'),
                'Ignored unavailable image asset "$id"',
              );
            } else {
              fail(assetPath.field('p'), 'Missing embedded image data');
            }
          } else {
            final decoded = LottieImageAsset.decodeFromBytes(
              id: id,
              bytes: encoded,
              authoredWidth: authoredW,
              authoredHeight: authoredH,
            );
            if (decoded == null) {
              if (_lenient) {
                _warn(
                  assetPath.field('p'),
                  'Ignored unsupported or invalid image asset "$id"',
                );
              } else {
                fail(assetPath.field('p'), 'Invalid or unsupported image data');
              }
            } else {
              imageAsset = imagesById[id] = decoded;
            }
          }
        }
      } else if (type == 0) {
        final id = m['refId'];
        final definition = assets[id];
        if (id is! String ||
            definition == null ||
            definition.$1['layers'] is! List) {
          fail(path.field('refId'), 'Missing precomposition');
        }
        final (asset, assetPath) = definition;
        if (precompStack.contains(id)) {
          fail(path.field('refId'), 'Cyclic precomposition');
        }
        final cw = number(m['w'] ?? width, path.field('w'));
        final ch = number(m['h'] ?? height, path.field('h'));
        final assetIp = asset['ip'] != null
            ? number(asset['ip'], path.field('refId'))
            : 0.0;
        final rawAssetOp = asset['op'] != null
            ? number(asset['op'], path.field('refId'))
            : assetIp + (end - start);
        final assetOp = rawAssetOp > assetIp
            ? rawAssetOp
            : assetIp + (end - start);
        // Validate asset['fr'] against composition bounds, while evaluating
        // nested layers on the root fps timeline (Option B, matching
        // package:lottie and dual-FPS stickers like emoji_u1f460.tgs).
        final assetFr = asset['fr'] != null
            ? number(asset['fr'], path.field('refId'))
            : fps;
        if (assetFr < _minFrameRate || assetFr > _maxFrameRate) {
          fail(path.field('refId'), 'Invalid precomp frame rate');
        }
        final precompKey = (id, cw, ch, assetIp, assetOp);
        var template = precomps[precompKey];
        if (template == null) {
          final first = index?._entries.length;
          template = _Compiler(options, _overrides)
            ..compile(
              {
                'w': cw,
                'h': ch,
                'ip': assetIp,
                'op': assetOp,
                'fr': fps,
                'layers': asset['layers'],
              },
              documentPath: assetPath,
              assetModels: assets,
              bundleImages: bundleImages,
              compiledImages: imagesById,
              slots: slots,
              index: index,
              precompStack: {...precompStack, id},
              precompTemplates: precomps,
              commandBudget: _commandBudget,
              mayHaveExpressions: checkExpressions,
              warnings: warnings,
            );
          precomps[precompKey] = template;
          if (index != null) index.remember(template, first!);
          child = template;
          commands += child.commands;
        } else {
          // Charge budget BEFORE cloning so diamond precomp DAGs fail fast
          // without exponential allocation.
          _chargeCommands(template.commands, path.field('refId'));
          final fork = _Fork();
          child = fork.scene(template);
          index?.copyInstance(template, fork);
        }
        hasStroke |= child.hasStroke;
        needsVectorWorker |= child.needsVectorWorker;
      }
      final timeRemap = m['tm'] != null
          ? _track(m['tm'], path.field('tm'), 1, const [0.0])
          : null;
      final layer = _Layer(
        transform,
        group,
        number(m['ip'] ?? start, path.field('ip')),
        number(m['op'] ?? end, path.field('op')),
        m['hd'] == true,
        child: child,
        image: imageAsset,
        offset: number(m['st'] ?? 0, path.field('st')),
        stretch: stretch,
        timeRemap: timeRemap,
        matteType: setMatte == null ? matteType : 1,
        masks: masks,
        blendMode: bm,
        innerShadow: shadow,
        fillEffect: fillEffect,
        blurEffect: blurEffect,
        dropShadow: dropShadow,
        usesSetMatte: setMatte != null,
      );
      index?.transform(layer, m['ks']);
      index?.pop();
      if (setMatte != null) setMattes[layer] = setMatte;
      layers.add(layer);
      final id = _asIntOrDefault(m['ind'], i);
      if (id == null || byId.containsKey(id)) {
        fail(path.field('ind'), 'Invalid/duplicate layer id');
      }
      byId[id] = layer;
      final rawParent = m['parent'];
      if (rawParent != null) {
        final parent = _asInt(rawParent);
        if (parent == null) {
          fail(path.field('parent'), 'Invalid parent id');
        }
        parents[layer] = parent;
      }
    }
    // Link only after all layers exist, so forward references are valid.
    _linkMattes(list, byId, setMattes, layersPath);
    _linkParents(byId, parents, layersPath);
    _pruneHiddenLayers();
    if (isRootCompile && imagesById.isNotEmpty) {
      imageAssets = List<LottieImageAsset>.unmodifiable(imagesById.values);
    }
    _finalizeCompilePools(tightenOpacity: index == null);
    _warnings = null;
  }

  List<LottieMarker> _parseMarkers(dynamic raw, _JsonPath path) {
    if (raw is! List || raw.isEmpty) return const <LottieMarker>[];
    final out = <LottieMarker>[];
    for (var i = 0; i < raw.length; i++) {
      final entry = raw[i];
      if (entry is! Map<String, dynamic>) continue;
      final cm = entry['cm'];
      final tm = entry['tm'];
      if (cm is! String || tm is! num || !tm.isFinite) continue;
      final drRaw = entry['dr'];
      final dr = drRaw is num && drRaw.isFinite && drRaw >= 0
          ? drRaw.toDouble()
          : 0.0;
      out.add(
        LottieMarker(name: cm, startFrame: tm.toDouble(), durationFrames: dr),
      );
    }
    return out.isEmpty
        ? const <LottieMarker>[]
        : List<LottieMarker>.unmodifiable(out);
  }

  List<_Mask>? _compileMasks(dynamic raw, _JsonPath path) {
    if (raw == null) return null;
    if (raw is! List) fail(path, 'Expected list');
    if (raw.isEmpty) return null;

    final masks = <_Mask>[];
    for (var i = 0; i < raw.length; i++) {
      final maskPath = path.index(i);
      final mask = map(raw[i], maskPath);
      check(mask, maskPath, const {'inv', 'mode', 'pt', 'o', 'x', 'nm'});
      final inverted = mask['inv'] == true;
      final mode = (mask['mode'] as String?) ?? 'a';
      if (!const {'a', 's', 'i', 'f', 'n'}.contains(mode)) {
        fail(maskPath.field('mode'), 'Unsupported mask mode $mode');
      }
      if (mask['pt'] == null) {
        fail(maskPath.field('pt'), 'Missing mask path');
      }
      final geometry = _parseBezierTrack(mask['pt'], maskPath.field('pt'));
      final opacity = mask['o'] != null
          ? _track(mask['o'], maskPath.field('o'), 1, const [100.0])
          : Track.hundred;
      final expand = mask['x'] != null
          ? _track(mask['x'], maskPath.field('x'), 1, const [0.0])
          : null;
      masks.add(_Mask(geometry, mode, opacity, inverted, expand: expand));
    }
    return masks;
  }

  void _linkMattes(
    List rawLayers,
    Map<int, _Layer> byId,
    Map<_Layer, (int, _JsonPath)> setMattes,
    _JsonPath layersPath,
  ) {
    final rawByLayer = Map<_Layer, Map<String, dynamic>>.identity();
    for (var i = 0; i < layers.length; i++) {
      rawByLayer[layers[i]] = rawLayers[i] as Map<String, dynamic>;
    }
    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      if (layer.matteType != 0 && !layer.usesSetMatte) {
        final rawTp = (rawLayers[i] as Map<String, dynamic>)['tp'];
        final tp = rawTp == null ? null : _asInt(rawTp);
        final _Layer source;
        final bool explicitTarget;
        if (tp != null && tp != 0) {
          final target = byId[tp];
          if (target == null) {
            fail(layersPath.index(i).field('tp'), 'Missing matte source $tp');
          }
          if (identical(target, layer)) {
            fail(layersPath.index(i).field('tp'), 'Self-referencing matte');
          }
          source = target;
          explicitTarget = true;
        } else {
          if (i == 0) {
            fail(
              layersPath.index(i).field('tt'),
              'Missing preceding matte source',
            );
          }
          source = layers[i - 1];
          explicitTarget = false;
        }
        if (source.matteType != 0) {
          fail(
            layersPath.index(i).field(explicitTarget ? 'tp' : 'tt'),
            'Chained matte',
          );
        }
        layer.matte = source;
        if (!explicitTarget) {
          source.isMatteSource = true;
        } else {
          final rawSrc = rawByLayer[source];
          if (rawSrc?['td'] == 1 || source.hidden) {
            // AE CC 2023+ hides tp matte sources via hd:true or td:1; preserve
            // their content for matte sampling while skipping their normal draw.
            source.hidden = false;
            source.isMatteSource = true;
          }
        }
        _chargeCommands(
          4,
          layersPath.index(i).field(explicitTarget ? 'tp' : 'tt'),
        );
      }
    }
    for (final entry in setMattes.entries) {
      final target = entry.key;
      final (id, at) = entry.value;
      final source = byId[id];
      if (source == null ||
          source.group == null ||
          source.hidden ||
          source != target && source.matteType != 0) {
        fail(
          at,
          'Set Matte requires a visible shape source without its own matte',
        );
      }
      // Set Matte samples a source without consuming its ordinary draw.
      // A self reference samples the layer before its own matte.
      target.matte = source;
      _chargeCommands(4, at);
    }
    for (var i = 0; i < layers.length; i++) {
      if (rawLayers[i]['td'] == 1 && !layers[i].isMatteSource) {
        fail(layersPath.index(i).field('td'), 'Unpaired matte source');
      }
    }
  }

  void _linkParents(
    Map<int, _Layer> byId,
    Map<_Layer, int> parents,
    _JsonPath layersPath,
  ) {
    if (parents.isEmpty) return;
    for (final e in parents.entries) {
      final parent = byId[e.value];
      if (parent == null) {
        fail(layersPath, 'Missing parent ${e.value}');
      }
      _attachParent(e.key, parent);
    }
    if (_hasParentCycle()) fail(layersPath, 'Cyclic parenting');
  }

  void _attachParent(_Layer layer, _Layer parent) {
    layer.parent = parent;
    if (++parent.childCount == 2) hasSharedParents = true;
  }

  // Before pruning assigns indices, use index as a visit marker. Each
  // parent chain stops at the first node checked by an earlier walk.
  bool _hasParentCycle() {
    for (var i = 0; i < layers.length; i++) {
      final mark = i + 1;
      for (_Layer? p = layers[i]; p != null; p = p.parent) {
        if (p.index == mark) return true;
        if (p.index != 0) break;
        p.index = mark;
      }
    }
    return false;
  }

  void _pruneHiddenLayers() {
    var kept = 0;
    for (var i = 0; i < layers.length; i++) {
      final layer = layers[i];
      if (layer.hidden) {
        layer.stripHiddenContent();
        if (!layer.hasChildren && !layer.isMatteSource) continue;
      }
      if (kept != i) layers[kept] = layer;
      layer.index = kept++;
    }
    if (kept != layers.length) layers.length = kept;
  }

  bool writeWorldBounds(
    double frame,
    Float64List out4,
    Float64List tmp4, {
    bool clipToBounds = true,
  }) {
    var has = false;
    double l = 0, t = 0, r = 0, b = 0;
    for (var i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      if (layer.isMatteSource || !layer.visible(frame)) continue;
      if (layer.effectiveAlpha(frame, 255) == 0) continue;
      if (!layer.writeWorldBounds(frame, out4, tmp4)) continue;
      var ll = out4[0], lt = out4[1], lr = out4[2], lb = out4[3];
      final matte = layer.matte;
      if (matte != null) {
        final isDstOut = layer.matteType == 2 || layer.matteType == 4;
        final matteActive =
            matte.visible(frame) && matte.effectiveAlpha(frame, 255) > 0;
        if (!matteActive) {
          if (!isDstOut) continue;
        } else if (!isDstOut) {
          if (!matte.writeWorldBounds(frame, out4, tmp4)) continue;
          if (out4[0] > ll) ll = out4[0];
          if (out4[1] > lt) lt = out4[1];
          if (out4[2] < lr) lr = out4[2];
          if (out4[3] < lb) lb = out4[3];
          if (ll >= lr || lt >= lb) continue;
        }
      }
      if (!has) {
        has = true;
        l = ll;
        t = lt;
        r = lr;
        b = lb;
      } else {
        if (ll < l) l = ll;
        if (lt < t) t = lt;
        if (lr > r) r = lr;
        if (lb > b) b = lb;
      }
    }
    if (!has) return false;
    if (clipToBounds) {
      if (l < 0.0) l = 0.0;
      if (t < 0.0) t = 0.0;
      if (r > width) r = width;
      if (b > height) b = height;
      if (l >= r || t >= b) return false;
    }
    out4[0] = l;
    out4[1] = t;
    out4[2] = r;
    out4[3] = b;
    return true;
  }

  Rect2D? worldBounds(double frame) {
    Rect2D? acc;
    for (var i = layers.length - 1; i >= 0; i--) {
      final layer = layers[i];
      if (layer.isMatteSource || !layer.visible(frame)) continue;
      if (layer.effectiveAlpha(frame, 255) == 0) continue;
      final matte = layer.matte;
      var lb = layer.worldBounds(frame);
      if (lb == null) continue;
      if (matte != null) {
        final isDstOut = layer.matteType == 2 || layer.matteType == 4;
        final matteActive =
            matte.visible(frame) && matte.effectiveAlpha(frame, 255) > 0;
        if (!matteActive) {
          if (!isDstOut) continue;
        } else if (!isDstOut) {
          final mb = matte.worldBounds(frame);
          if (mb == null) continue;
          lb = lb.intersect(mb);
          if (lb.isEmpty) continue;
        }
      }
      acc = _unionRect(acc, lb);
    }
    if (acc == null) return null;
    final clipped = acc.intersect(boundsRect);
    return clipped.isEmpty ? null : clipped;
  }

  Float64List? _drawBounds4;
  Float64List? _drawTmp4;

  void draw(VectorCanvas canvas, double frame, [int alpha = 255]) {
    if (hasNonNormalBlend) {
      // Blend modes must composite against a clean transparent composition
      // backdrop rather than whatever widget background lies behind the canvas.
      canvas.saveLayer(
        boundsRect,
        alpha == 255
            ? _matteIsolationPaint
            : (VectorPaint()..color = Color32.fromARGB(alpha, 0, 0, 0)),
      );
      canvas.clipRect(boundsRect);
      alpha = 255;
      flatScene.drawCanvas(this, canvas, frame, alpha);
      canvas.restore();
      return;
    }
    // Skip redundant clipRect (especially expensive rotated stencil clip passes
    // on Impeller/Vulkan for oversized precomps) whenever all visible content
    // fits strictly inside [0, 0, width, height].
    final b4 = _drawBounds4 ??= Float64List(4);
    final t4 = _drawTmp4 ??= Float64List(4);
    if (!writeWorldBounds(frame, b4, t4, clipToBounds: false)) return;
    final needsClip =
        b4[0] < 0.0 || b4[1] < 0.0 || b4[2] > width || b4[3] > height;
    if (!needsClip) {
      flatScene.drawCanvas(this, canvas, frame, alpha);
      return;
    }
    canvas.save();
    canvas.clipRect(boundsRect);
    flatScene.drawCanvas(this, canvas, frame, alpha);
    canvas.restore();
  }

  void _drawComplexLayerCanvas(
    _Layer layer,
    VectorCanvas canvas,
    double frame,
    int alpha,
  ) {
    if (!layer.visible(frame)) return;
    final layerAlpha = layer.effectiveAlpha(frame, alpha);
    if (layerAlpha == 0) return;
    final matte = layer.matte;
    if (matte == null) {
      layer.draw(canvas, frame, alpha);
      return;
    }
    final bounds = boundsRect;
    final isDstOut = layer.matteType == 2 || layer.matteType == 4;
    final matteParentAlpha = layer.usesSetMatte ? 255 : alpha;
    final matteAlpha = matte.visible(frame)
        ? matte.effectiveAlpha(frame, matteParentAlpha)
        : 0;
    if (matteAlpha == 0) {
      // Invisible or transparent matte: dstIn erases target, dstOut leaves target intact.
      if (isDstOut) layer.draw(canvas, frame, alpha);
      return;
    }
    final targetRaw = layer.worldBounds(frame);
    if (targetRaw == null) return;
    final targetRect = targetRaw.inflate(1.0).intersect(bounds);
    if (targetRect.isEmpty) return;
    final matteRaw = matte.worldBounds(frame);
    final matteRect = matteRaw != null
        ? matteRaw.inflate(1.0).intersect(bounds)
        : Rect2D.zero;
    if (!isDstOut) {
      if (matteRect.isEmpty || !targetRect.overlaps(matteRect)) return;
    } else if (matteRect.isEmpty || !targetRect.overlaps(matteRect)) {
      layer.draw(canvas, frame, alpha);
      return;
    }
    // Isolate the destination before masking; the source never appears as
    // ordinary artwork. Include both target and matte bounds so Skia/Impeller
    // never clips a curved mask/target contour at an arbitrary boundary.
    final layerBounds = _unionRect(
      targetRect,
      matteRect,
    )!.inflate(1.0).intersect(bounds);
    final mode = switch (layer.matteType) {
      2 => MatteMode2D.invertedAlpha,
      3 => MatteMode2D.luma,
      4 => MatteMode2D.invertedLuma,
      _ => MatteMode2D.alpha,
    };
    canvas.compositeMatte(
      layerBounds,
      mode: mode,
      paint: layer.blendPaint ?? layer.contentPaint,
      isolateMatte: matte.usesNonNormalBlend,
      content: (target) =>
          layer.draw(target, frame, alpha, applyBlendMode: false),
      matte: (target) => matte.draw(
        target,
        frame,
        matteParentAlpha,
        alphaOnly: layer.matteType < 3,
        applyBlendMode: layer.matteType >= 3,
      ),
    );
  }

  // Non-color slots use the same document fallback rules as colors.
  dynamic _property(dynamic raw, Map<String, dynamic>? slots, _JsonPath path) {
    if (raw is! Map<String, dynamic> || !raw.containsKey('sid')) return raw;
    final id = raw['sid'];
    if (id is! String || id.isEmpty) {
      fail(path.field('sid'), 'Invalid property slot ID');
    }
    needsVectorWorker = true;
    final prop = Map<String, dynamic>.of(raw)..remove('sid');
    if (slots == null || !slots.containsKey(id)) return prop;
    final at = _JsonPath.root.field('slots').field(id);
    final fallback = map(slots[id], at)['p'];
    if (fallback is PackedProp) {
      prop['k'] = fallback.k;
      if (fallback.a != null) prop['a'] = fallback.a;
      if (fallback.x != null) prop['x'] = fallback.x;
    } else {
      prop.addAll(map(fallback, at.field('p')));
    }
    return prop;
  }

  _Transform _transform(
    dynamic value,
    _JsonPath path, [
    Map<String, dynamic>? slots,
    bool autoOrient = false,
  ]) {
    if (value == null) return _Transform.identity();
    final m = map(value, path);
    check(m, path, const {
      'ty',
      'nm',
      'mn',
      'ix',
      'hd',
      'a',
      'p',
      's',
      'r',
      'o',
      'sk',
      'sa',
      'rx',
      'ry',
      'rz',
      'or',
    });
    void requireZero3dComponent(
      dynamic raw,
      String field,
      int dimensions,
      List<double> zeros,
    ) {
      if (raw == null) return;
      final fieldPath = path.field(field);
      final track = _track(raw, fieldPath, dimensions, zeros);
      final constant = track.constant;
      if (constant == null) {
        fail(fieldPath, '3D transform');
      }
      for (var i = 0; i < constant.length; i++) {
        if (constant[i] != 0.0) {
          fail(fieldPath, '3D transform');
        }
      }
    }

    requireZero3dComponent(m['rx'], 'rx', 1, const [0.0]);
    requireZero3dComponent(m['ry'], 'ry', 1, const [0.0]);
    requireZero3dComponent(m['or'], 'or', 3, const [0.0, 0.0, 0.0]);
    if (m['r'] != null && m['rz'] != null) {
      fail(path.field('rz'), '3D transform');
    }
    final rawSk = m['sk'];
    final sk = rawSk == null
        ? Track.zero
        : _track(rawSk, path.field('sk'), 1, const [0.0]);
    final rawSa = m['sa'];
    final sa = rawSa == null
        ? Track.zero
        : _track(rawSa, path.field('sa'), 1, const [0.0]);
    Track? x, y;
    dynamic position = _property(m['p'], slots, path);
    if (position is Map && position['s'] == true) {
      final pPath = path.field('p');
      final p = map(position, pPath);
      check(p, pPath, const {'s', 'x', 'y', 'ix'});
      x = p['x'] == null
          ? Track.zero
          : _track(p['x'], pPath.field('x'), 1, const [0.0]);
      y = p['y'] == null
          ? Track.zero
          : _track(p['y'], pPath.field('y'), 1, const [0.0]);
      position = null;
    }
    final rawA = m['a'];
    final anchor = rawA == null
        ? Track.zero2
        : _track(rawA, path.field('a'), 2, const [
            0.0,
            0.0,
          ], separateEasing: true);
    final pos = position == null
        ? Track.zero2
        : _track(position, path.field('p'), 2, const [
            0.0,
            0.0,
          ], separateEasing: true);
    final rawS = _property(m['s'], slots, path);
    // Keep scale easing unified (separateEasing: false): matches
    // package:lottie 3.8.2 AnimatableValueParser.parseScale
    // (multiDimensional: false), avoiding divergences on TGS scale arrays
    // and halving per-frame scale Bezier evaluations/easing storage.
    final scale = rawS == null
        ? Track.hundred2
        : _track(rawS, path.field('s'), 2, const [100.0, 100.0], z: 100);
    final rawR = _property(m['r'] ?? m['rz'], slots, path);
    final rotField = m['r'] != null ? 'r' : 'rz';
    final rot = rawR == null
        ? Track.zero
        : _track(rawR, path.field(rotField), 1, const [0.0]);
    final rawO = _property(m['o'], slots, path);
    final opacity = rawO == null
        ? Track.hundred
        : _track(rawO, path.field('o'), 1, const [100.0]);
    final skTrack = identical(sk, Track.zero) ? null : sk;
    final saTrack = identical(sa, Track.zero) ? null : sa;
    if (identical(anchor, Track.zero2) &&
        identical(pos, Track.zero2) &&
        identical(scale, Track.hundred2) &&
        identical(rot, Track.zero) &&
        identical(opacity, Track.hundred) &&
        x == null &&
        y == null &&
        skTrack == null &&
        saTrack == null) {
      return _Transform.identity();
    }
    final result = _Transform(
      anchor,
      pos,
      scale,
      rot,
      opacity,
      x,
      y,
      skTrack,
      saTrack,
      autoOrient,
    );
    return _internTransform(result);
  }

  (_FillEffect?, (int, _JsonPath)?, _BlurEffect?, _DropShadow?) _effects(
    dynamic raw,
    _JsonPath path,
    List layers,
  ) {
    if (raw == null) return (null, null, null, null);
    if (raw is! List) fail(path, 'Expected effects array');
    _FillEffect? fill;
    (int, _JsonPath)? matte;
    _BlurEffect? blur;
    _DropShadow? dropShadow;
    for (var i = 0; i < raw.length; i++) {
      final at = path.index(i), effect = map(raw[i], path.index(i));
      final en = effect['en'];
      if (en != null && en != 0 && en != 1 && en != false && en != true) {
        fail(at.field('en'), 'Invalid effect enabled flag');
      }
      if (en == 0 || en == false) continue;
      final kind = _layerEffect(effect);
      if (kind == null && _lenient && effect['ty'] is int) {
        _warn(at, 'Ignored unsupported visual effect');
        continue;
      }
      check(effect, at, const {'ty', 'nm', 'np', 'mn', 'ix', 'en', 'ef'});
      if (kind == null) {
        fail(at, 'Unsupported visual effect');
      }
      if (kind == _LayerEffect.passiveControl) {
        final parameters = effect['ef'];
        if (parameters != null && parameters is! List) {
          fail(at.field('ef'), 'Invalid effect parameters');
        }
        continue;
      }
      if (kind == _LayerEffect.blur) {
        final parameters = effect['ef'];
        if (parameters is! List || parameters.isEmpty) {
          fail(at.field('ef'), 'Invalid Gaussian Blur parameters');
        }
        Track? blurriness;
        var dimensions = 1;
        for (var j = 0; j < parameters.length; j++) {
          final p = at.field('ef').index(j);
          final param = map(parameters[j], p);
          check(param, p, const {'ty', 'nm', 'mn', 'ix', 'v'});
          final pTy = param['ty'];
          if (pTy == 0 && blurriness == null && param['v'] != null) {
            blurriness = _track(param['v'], p.field('v'), 1, const [0.0]);
          } else if (pTy == 7 && j == 1 && param['v'] != null) {
            final dimTrack = _track(param['v'], p.field('v'), 1, const [1.0]);
            if (dimTrack.isStatic) {
              final d = dimTrack.scalar(0).round();
              if (d >= 1 && d <= 3) dimensions = d;
            }
          }
        }
        if (blurriness != null &&
            !(blurriness.isStatic && blurriness.scalar(0) <= 0.0)) {
          blur = _BlurEffect(blurriness, dimensions);
          _chargeCommands(8, at);
        }
        continue;
      }
      if (kind == _LayerEffect.dropShadow) {
        final parameters = effect['ef'];
        if (parameters is! List || parameters.isEmpty) {
          fail(at.field('ef'), 'Invalid Drop Shadow parameters');
        }
        Track? color;
        Track? opacity;
        Track? direction;
        Track? distance;
        Track? softness;
        var shadowOnly = false;
        for (var j = 0; j < parameters.length; j++) {
          final p = at.field('ef').index(j);
          final param = map(parameters[j], p);
          check(param, p, const {'ty', 'nm', 'mn', 'ix', 'v'});
          final v = param['v'];
          if (v == null) continue;
          final nm = param['nm'] as String?;
          final mn = param['mn'] as String?;
          if (nm == 'Shadow Color' ||
              mn == 'ADBE Drop Shadow-0001' ||
              (nm == null && j == 0)) {
            color = _track(v, p.field('v'), 3, const [0.0, 0.0, 0.0]);
          } else if (nm == 'Opacity' ||
              mn == 'ADBE Drop Shadow-0002' ||
              (nm == null && j == 1)) {
            opacity = _track(v, p.field('v'), 1, const [127.5]);
          } else if (nm == 'Direction' ||
              mn == 'ADBE Drop Shadow-0003' ||
              (nm == null && j == 2)) {
            direction = _track(v, p.field('v'), 1, const [135.0]);
          } else if (nm == 'Distance' ||
              mn == 'ADBE Drop Shadow-0004' ||
              (nm == null && j == 3)) {
            distance = _track(v, p.field('v'), 1, const [5.0]);
          } else if (nm == 'Softness' ||
              mn == 'ADBE Drop Shadow-0005' ||
              (nm == null && j == 4)) {
            softness = _track(v, p.field('v'), 1, const [0.0]);
          } else if (nm == 'Shadow Only' ||
              mn == 'ADBE Drop Shadow-0006' ||
              (nm == null && j == 5)) {
            final so = _track(v, p.field('v'), 1, const [0.0]);
            if (so.isStatic && so.scalar(0) != 0.0) shadowOnly = true;
          }
        }
        if (color != null ||
            opacity != null ||
            distance != null ||
            softness != null) {
          dropShadow = _DropShadow(
            color:
                color ??
                Track.constantValues(Float32List.fromList(const [0, 0, 0])),
            opacity:
                opacity ??
                Track.constantValues(Float32List.fromList(const [127.5])),
            angle:
                direction ??
                Track.constantValues(Float32List.fromList(const [135.0])),
            distance: distance ?? Track.zero,
            softness: softness ?? Track.zero,
            opacityScale: 1.0,
            isLayerStyle: false,
            shadowOnly: shadowOnly,
          );
          _chargeCommands(10, at);
        }
        continue;
      }
      if (kind != _LayerEffect.control) {
        final isFill = kind == _LayerEffect.fill;
        if (fill != null || matte != null) fail(at, 'Multiple visual effects');
        final types = isFill
            ? const [10, 7, 2, 7, 0, 0, 0]
            : const [10, 7, 7, 7, 7, 7];
        final parameters = effect['ef'];
        if (parameters is! List || parameters.length != types.length) {
          fail(at.field('ef'), 'Invalid effect parameters');
        }
        Track parameter(int index, {int dimensions = 1}) {
          final p = at.field('ef').index(index);
          final value = map(parameters[index], p);
          check(value, p, const {'ty', 'nm', 'mn', 'ix', 'v'});
          final actualType = value['ty'];
          final validType =
              actualType == types[index] ||
              (isFill && index == 0 && actualType == 3);
          if (!validType || value['v'] == null) {
            fail(p, 'Invalid effect parameter');
          }
          return _track(value['v'], p.field('v'), dimensions, []);
        }

        void require(int index, int expected) {
          final track = parameter(index);
          if (!track.isStatic || track.scalar(0) != expected) {
            fail(
              at.field('ef').index(index).field('v'),
              'Unsupported effect parameter value',
            );
          }
        }

        if (isFill) {
          for (final index in [0, 1, 3, 4, 5]) {
            require(index, 0);
          }
          fill = _FillEffect(parameter(2, dimensions: 3), parameter(6));
        } else {
          for (final (index, value) in [
            (1, 4),
            (2, 0),
            (3, 1),
            (4, 1),
            (5, 1),
          ]) {
            require(index, value);
          }
          final track = parameter(0);
          final id = track.scalar(0);
          final ref = at.field('ef').index(0).field('v');
          if (!track.isStatic || id <= 0 || id != id.roundToDouble()) {
            fail(ref, 'Expected a static layer index');
          }
          matte = (id.toInt(), ref);
        }
        continue;
      }
      final children = effect['ef'];
      if (children is! List || children.length != 1) {
        fail(at, 'Invalid layer control');
      }
      final control = map(children.single, at.field('ef').index(0));
      check(control, at.field('ef').index(0), const {
        'ty',
        'nm',
        'mn',
        'ix',
        'v',
      });
      if (control['ty'] != 10 || control['mn'] != 'ADBE Layer Control-0001') {
        fail(at, 'Unsupported effect control');
      }
      final track = _track(
        control['v'],
        at.field('ef').index(0).field('v'),
        1,
        [0],
      );
      final c = track.constant;
      if (c != null) {
        for (final id in c) {
          if (id != id.roundToDouble() ||
              (id != 0 && !layers.any((l) => l['ind'] == id))) {
            fail(at, 'Missing layer control target');
          }
        }
      } else {
        final kf = track.keyframes!;
        final pool = _keyframeSlabPool!;
        final start = kf.valuesOffset;
        final end = start + kf.valuesLength;
        for (var idx = start; idx < end; idx++) {
          final id = identical(kf.slab, pool.slab)
              ? pool.valueAt(idx)
              : kf.values[idx];
          if (id != id.roundToDouble() ||
              (id != 0 && !layers.any((l) => l['ind'] == id))) {
            fail(at, 'Missing layer control target');
          }
        }
      }
    }
    return (fill, matte, blur, dropShadow);
  }

  (_InnerShadow?, _DropShadow?) _layerStyles(dynamic raw, _JsonPath path) {
    if (raw == null || raw is List && raw.isEmpty) return (null, null);
    if (raw is! List) {
      fail(path, 'Expected layer style list');
    }
    _InnerShadow? inner;
    _DropShadow? drop;
    for (var i = 0; i < raw.length; i++) {
      final at = path.index(i);
      final style = map(raw[i], at);
      final ty = style['ty'];
      if (ty == 1) {
        // Drop Shadow layer style (ty: 1)
        check(style, at, const {
          'ty',
          'nm',
          'mn',
          'c',
          'o',
          'a',
          's',
          'd',
          'ch',
          'bm',
          'no',
          'ls',
        });
        final color = _track(style['c'], at.field('c'), 3, const [0, 0, 0]);
        final opacity = _track(style['o'], at.field('o'), 1, const [75]);
        final angle = _track(style['a'], at.field('a'), 1, const [120]);
        final distance = _track(style['d'], at.field('d'), 1, const [5]);
        final size = _track(style['s'], at.field('s'), 1, const [5]);
        drop = _DropShadow(
          color: color,
          opacity: opacity,
          angle: angle,
          distance: distance,
          softness: size,
          opacityScale: 2.55,
          isLayerStyle: true,
        );
        _chargeCommands(10, at);
        continue;
      }
      if (ty != 2) {
        if (_lenient) {
          _warn(at.field('ty'), 'Ignored unsupported layer style $ty');
          continue;
        }
        fail(at.field('ty'), 'Unsupported layer style');
      }
      if (inner != null) fail(at, 'Multiple Inner Shadow styles');
      check(style, at, const {
        'ty',
        'nm',
        'mn',
        'c',
        'o',
        'a',
        's',
        'd',
        'ch',
        'bm',
        'no',
      });
      double scalar(String key, double fallback) {
        final track = _track(style[key], at.field(key), 1, [fallback]);
        if (!track.isStatic) fail(at.field(key), 'Animated Inner Shadow');
        return track.scalar(0);
      }

      for (final key in ['s', 'ch', 'no']) {
        if (scalar(key, 0) != 0) {
          fail(at.field(key), 'Unsupported Inner Shadow parameter');
        }
      }
      if (scalar('bm', 1) != 1) {
        fail(at.field('bm'), 'Inner Shadow requires Multiply');
      }
      final color = _track(style['c'], at.field('c'), 3, const [0, 0, 0]);
      if (!color.isStatic) fail(at.field('c'), 'Animated Inner Shadow');
      final rgb = color.at(0);
      final opacity = (scalar('o', 100) * 255 / 100).round().clamp(0, 255);
      final angle = (scalar('a', 0) % 360) * math.pi / 180;
      final distance = scalar('d', 0);
      if (distance < 0) fail(at.field('d'), 'Negative Inner Shadow distance');
      if (distance == 0 || opacity == 0) continue;
      inner = _InnerShadow(
        // The local light angle points toward the light (Y up).
        -math.cos(angle) * distance,
        math.sin(angle) * distance,
        (opacity << 24) |
            ((rgb[0] * 255).round().clamp(0, 255) << 16) |
            ((rgb[1] * 255).round().clamp(0, 255) << 8) |
            (rgb[2] * 255).round().clamp(0, 255),
      );
    }
    return (inner, drop);
  }

  _BezierGeometry _parseBezierTrack(dynamic rawKs, _JsonPath p) {
    bool? closed;
    Uint8List? closures;
    var varies = false;
    Float32List decode(
      dynamic raw,
      _JsonPath at,
      Float32List? output,
      int offset,
      int width,
    ) {
      if (raw is List &&
          raw.length == 1 &&
          (raw.first is PackedBezier || raw.first is Map)) {
        raw = raw.first;
      }
      final Object? c, v, incoming, outgoing;
      if (raw is PackedBezier) {
        c = raw.c;
        v = raw.v;
        incoming = raw.i;
        outgoing = raw.o;
      } else {
        final shape = map(raw, at);
        check(shape, at, const {'v', 'i', 'o', 'c'});
        c = shape['c'];
        v = shape['v'];
        incoming = shape['i'];
        outgoing = shape['o'];
      }
      if (c is! bool) fail(at.field('c'), 'Expected closed flag');
      closed ??= c;
      if (c != closed) varies = true;
      final key = at.parent?.segment;
      if (key is int && (varies || closures != null)) {
        final ksList = rawKs is PackedProp
            ? rawKs.k as List
            : rawKs['k'] as List;
        var flags = closures;
        if (flags == null) {
          flags = closures = Uint8List(ksList.length * 2);
          final initCode = closed! ? 1 : 2;
          for (var k = 0; k < key; k++) {
            flags[k * 2] = initCode;
          }
          if (at.segment == 'e') {
            flags[key * 2] = initCode;
          }
        }
        flags[key * 2 + (at.segment == 'e' ? 1 : 0)] = c ? 1 : 2;
      }
      if (raw is PackedBezier && raw.pointCount >= 0) {
        final count = raw.pointCount;
        final data = _trackValues(at, output, count * 6, width);
        final vxy = raw.vxy!, ixy = raw.ixy!, oxy = raw.oxy!;
        final vOff = raw.vOff, iOff = raw.iOff, oOff = raw.oOff;
        for (var n = 0; n < count; n++) {
          final p = n * 2;
          final index = offset + n * 6;
          final vx = vxy[vOff + p], vy = vxy[vOff + p + 1];
          final ix = ixy[iOff + p], iy = ixy[iOff + p + 1];
          final ox = oxy[oOff + p], oy = oxy[oOff + p + 1];
          if (!vx.isFinite ||
              !vy.isFinite ||
              !ix.isFinite ||
              !iy.isFinite ||
              !ox.isFinite ||
              !oy.isFinite) {
            fail(at, 'Number exceeds float32 range');
          }
          data[index] = vx;
          data[index + 1] = vy;
          data[index + 2] = ix;
          data[index + 3] = iy;
          data[index + 4] = ox;
          data[index + 5] = oy;
        }
        return data;
      }
      if (v is PackedPointList &&
          incoming is PackedPointList &&
          outgoing is PackedPointList) {
        final count = v.length;
        if (count != incoming.length || count != outgoing.length) {
          fail(at, 'Invalid path topology');
        }
        final data = _trackValues(at, output, count * 6, width);
        final vxy = v.xy, ixy = incoming.xy, oxy = outgoing.xy;
        final vOff = v.offset, iOff = incoming.offset, oOff = outgoing.offset;
        for (var n = 0; n < count; n++) {
          final p = n * 2;
          final index = offset + n * 6;
          final vx = vxy[vOff + p], vy = vxy[vOff + p + 1];
          final ix = ixy[iOff + p], iy = ixy[iOff + p + 1];
          final ox = oxy[oOff + p], oy = oxy[oOff + p + 1];
          if (!vx.isFinite ||
              !vy.isFinite ||
              !ix.isFinite ||
              !iy.isFinite ||
              !ox.isFinite ||
              !oy.isFinite) {
            fail(at, 'Number exceeds float32 range');
          }
          data[index] = vx;
          data[index + 1] = vy;
          data[index + 2] = ix;
          data[index + 3] = iy;
          data[index + 4] = ox;
          data[index + 5] = oy;
        }
        return data;
      }
      if (v is! List ||
          incoming is! List ||
          outgoing is! List ||
          v.length != incoming.length ||
          v.length != outgoing.length) {
        fail(at, 'Invalid path topology');
      }
      final length = v.length * 6;
      final data = _trackValues(at, output, length, width);
      for (var n = 0; n < v.length; n++) {
        final index = offset + n * 6;
        _writeBezierPoint(v[n], at, data, index);
        _writeBezierPoint(incoming[n], at, data, index + 2);
        _writeBezierPoint(outgoing[n], at, data, index + 4);
      }
      return data;
    }

    final track = _track(
      rawKs,
      p,
      -1,
      [],
      decode: decode,
      canFoldEqual: () => !varies,
    );
    _chargeCommands(track.valueCount ~/ 6, p);
    final first = closed ?? true;
    return _BezierGeometry(track, first, _closureKeys(track, first, closures));
  }

  @pragma('vm:prefer-inline')
  void _writeBezierPoint(
    dynamic item,
    _JsonPath at,
    Float32List data,
    int index,
  ) {
    if (item is! List || item.length != 2) {
      fail(at, 'Expected 2D path point');
    }
    data[index] = float32Number(item[0], at);
    data[index + 1] = float32Number(item[1], at);
  }

  List<(bool, bool)> _closureKeys(Track track, bool first, Uint8List? flags) {
    final keys = track.keyframes;
    if (flags == null || keys == null) return const [];
    final count = keys.count;
    // Resolve implicit starts in place before reading the next start.
    var previous = first ? 1 : 2;
    for (var n = 0; n < count; n++) {
      final i = n * 2;
      if (flags[i] == 0) flags[i] = previous;
      previous = flags[i + 1] == 0 ? flags[i] : flags[i + 1];
    }
    final pool = _keyframeSlabPool!;
    final result = List<(bool, bool)>.filled(count, (false, false));
    for (var n = 0; n < count; n++) {
      final start = flags[n * 2] == 1;
      final end = flags[n * 2 + 1];
      final hold = (pool.metaAt(keys.metaOffset + n) & Keyframes.holdFlag) != 0;
      final next = end != 0 ? end : flags[math.min(n + 1, count - 1) * 2];
      result[n] = (start, hold ? start : next == 1);
    }
    return result;
  }

  // Lower static repeaters into ordinary transform groups. All copies
  // evaluate the same artwork at the same time, including animated paths.
  void _repeat(
    Map<String, dynamic> m,
    _JsonPath p,
    List<_PathSource> sources,
    List<_Draw> draws,
    int cost,
  ) {
    final trPath = p.field('tr');
    final tr = map(m['tr'], trPath);
    check(tr, trPath, const {
      'ty',
      'nm',
      'mn',
      'ix',
      'a',
      'p',
      's',
      'r',
      'so',
      'eo',
    });
    final mode = _asIntOrDefault(m['m'], 1);
    if (mode != 1 && mode != 2) fail(p.field('m'), 'Repeater order');
    if (m['c'] == null) fail(p.field('c'), 'Missing repeater count');
    final copies = _track(m['c'], p.field('c'), 1, const [0]);
    final offset = _track(m['o'], p.field('o'), 1, const [0]);
    final start = _track(tr['so'], trPath.field('so'), 1, const [100]);
    final end = _track(tr['eo'], trPath.field('eo'), 1, const [100]);
    final step = _transform(
      Map<String, dynamic>.of(tr)
        ..remove('so')
        ..remove('eo'),
      trPath,
    );
    final shift = offset.isStatic ? offset.scalar(0) : 0.0;
    final isFullyStatic =
        copies.isStatic &&
        offset.isStatic &&
        step.isStatic &&
        start.isStatic &&
        end.isStatic &&
        shift == shift.truncateToDouble();
    if (!isFullyStatic) {
      // Dynamic/animated repeater or fractional offset: evaluate copies at
      // runtime via _RepeaterDraw (capped at 256 copies per frame).
      final estCopies = copies.isStatic
          ? copies.scalar(0).clamp(0.0, 256.0).ceil()
          : 8;
      _chargeCommands(math.max(1, estCopies) * (cost + 2), p);
      final original = _Group(sources, draws, _Transform.identity());
      sources.clear();
      draws.clear();
      draws.add(
        _RepeaterDraw(original, copies, offset, start, end, step, mode!),
      );
      return;
    }
    final count = copies.scalar(0);
    if (count < 0 || count > 256) {
      fail(p.field('c'), 'Repeater count outside 0..256');
    }
    final n = count.ceil();
    // Charge the full expanded work before building the graph, including
    // nested repeaters. Independent of how many copies share storage.
    _chargeCommands(n * (cost + 2), p);
    final original = _Group(sources, draws, _Transform.identity());
    sources.clear();
    draws.clear();
    final anchor = step.anchor.constant!;
    final scale = step.scale.constant!;
    final pos = step.position.constant!;
    final dx = step.x?.scalar(0) ?? pos[0], dy = step.y?.scalar(0) ?? pos[1];
    final pool = _staticTrackPool ??= _StaticTrackPool();
    double finite(double x) => float32Number(x, trPath);
    for (var i = 0; i < n; i++) {
      final t = (mode == 1 ? i : n - 1 - i) + shift;
      final alpha = n == 1
          ? start.scalar(0)
          : start.scalar(0) + (end.scalar(0) - start.scalar(0)) * i / (n - 1);
      final rotation = pool.intern1(finite(step.rotation.scalar(0) * t));
      final scaling = pool.intern2(
        finite(100.0 * math.pow(scale[0] / 100, t)),
        finite(100.0 * math.pow(scale[1] / 100, t)),
      );
      // A repeater rotates before scaling about the same anchor. Ordinary
      // groups do the reverse. Split only when the operations don't commute.
      final split =
          rotation.scalar(0) != 0 &&
          scaling.constant![0] != scaling.constant![1];
      final artwork = split
          ? _Group(
              [original],
              [original],
              _Transform(
                step.anchor,
                step.anchor,
                Track.hundred2,
                rotation,
                Track.hundred,
                null,
                null,
              ),
            )
          : original;
      final transform = _Transform(
        step.anchor,
        pool.intern2(finite(anchor[0] + dx * t), finite(anchor[1] + dy * t)),
        scaling,
        split ? Track.zero : rotation,
        pool.intern1(finite(alpha)),
        null,
        null,
      );
      final copy = _Group([artwork], [artwork], transform);
      sources.add(copy);
      draws.add(copy);
    }
  }

  List<_Shape> _modifierTargets(List<_PathSource> sources, _JsonPath path) {
    final shapes = <_Shape>[];
    final visited = Set<_PathSource>.identity();
    void collect(List<_PathSource> items) {
      for (final source in items) {
        if (!visited.add(source)) continue;
        _chargeCommands(1, path);
        if (source is _Shape) shapes.add(source);
        if (source is _Group) collect(source.sources);
      }
    }

    collect(sources);
    return shapes;
  }

  (Track, _ColorSlot?) _paintColor(
    dynamic value,
    _JsonPath path,
    Map<String, dynamic>? slots,
  ) {
    if (value == null) return (Track.zero3Gamma, null);
    if (value is! Map<String, dynamic> || !value.containsKey('sid')) {
      return (_track(value, path, 3, const [0, 0, 0], gamma: true), null);
    }
    needsVectorWorker = true;
    final id = value['sid'];
    if (id is! String || id.isEmpty) {
      fail(path.field('sid'), 'Invalid color slot ID');
    }
    check(value, path, const {'sid', 'a', 'k', 'ix', 'x', 'l'});
    final override = _overrides[id];
    try {
      final fallback = _slotDefault(id, value, path, slots);
      return (override ?? fallback, _ColorSlot(id, fallback));
    } on UnsupportedLottieException catch (error) {
      // A theme may supply the only valid value for a bare sid. Report
      // the original path if a later style exposes an invalid fallback.
      if (override == null) rethrow;
      return (override, _ColorSlot(id, null, error));
    }
  }

  Track _slotDefault(
    String id,
    Map<String, dynamic> value,
    _JsonPath path,
    Map<String, dynamic>? slots,
  ) {
    const black = [0.0, 0.0, 0.0];
    if (slots == null || !slots.containsKey(id)) {
      return _track(
        Map<String, dynamic>.of(value)..remove('sid'),
        path,
        3,
        black,
        gamma: true,
      );
    }
    final at = _JsonPath.root.field('slots').field(id);
    final slot = map(slots[id], at);
    final prop = slot['p'];
    final propPath = at.field('p');
    if (prop is! PackedProp && prop is! Map<String, dynamic>) {
      fail(propPath, 'Expected a color property');
    }
    // A complete property can be shared by many fills/strokes, even when
    // animated. Partial overrides inherit missing fields from each use.
    if (prop is PackedProp && prop.a != null ||
        prop is Map && prop.containsKey('k') && prop.containsKey('a')) {
      return (_slotTracks ??= {}).putIfAbsent(
        id,
        () => _track(prop, propPath, 3, black, gamma: true),
      );
    }
    final merged = Map<String, dynamic>.of(value)..remove('sid');
    if (prop is PackedProp) {
      merged['k'] = prop.k;
      if (prop.x != null) merged['x'] = prop.x;
    } else {
      merged.addAll(prop as Map<String, dynamic>);
    }
    return _track(merged, propPath, 3, black, gamma: true);
  }

  _Group _group(
    dynamic value,
    _JsonPath path,
    _ShapePathCompiler paths,
    Map<String, dynamic>? slots,
    _PropertyIndex? index, [
    int depth = 0,
  ]) {
    if (depth > _maxGroupDepth) {
      fail(path, 'Shape group nesting exceeds $_maxGroupDepth');
    }
    if (value is! List) fail(path, 'Expected shape list');
    final groupStart = commands;
    final builders = _groupBuilders ??= [];
    if (depth == builders.length) {
      builders.add((<_PathSource>[], <_Draw>[]));
    }
    final (sources, draws) = builders[depth];
    _Transform? transform;
    for (var i = 0; i < value.length; i++) {
      final p = path.index(i);
      _chargeCommands(1, p);
      final m = map(value[i], p);
      final type = m['ty'];
      final bm = _asIntOrDefault(m['bm'], 0);
      if (bm == null || bm < 0 || bm > 16) {
        fail(p.field('bm'), 'Blend mode ${m['bm']}');
      }
      final hidden = m['hd'] == true;
      switch (type) {
        case 'tr':
          if (transform != null || i != value.length - 1) {
            fail(p, 'Transform must be last and unique');
          }
          transform = _transform(m, p, slots);
        case 'gr':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'it',
            'np',
            'cix',
            'bm',
            'cl',
          });
          index?.push(m['nm']);
          final group = _group(
            m['it'],
            p.field('it'),
            paths,
            slots,
            hidden ? null : index,
            depth + 1,
          );
          index?.pop();
          if (!hidden) {
            sources.add(group);
            draws.add(group);
          }
        case 'sh':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'ks',
            'ind',
            'd',
            'bm',
          });
          if (m['d'] != null && m['d'] != 1 && m['d'] != 2 && m['d'] != 3) {
            fail(p.field('d'), 'Path direction');
          }
          if (m['ks'] == null) fail(p.field('ks'), 'Missing path data');
          var geom = paths.geometry(m['ks'], p.field('ks'));
          if (m['d'] == 3 && !geom.reverse) {
            geom = _BezierGeometry(
              geom.track,
              geom.closed,
              geom.closures,
              true,
            );
          }
          if (!hidden) {
            sources.add(_Shape(geom));
          }
        case 'rc':
        case 'el':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'p',
            's',
            'r',
            'd',
            'bm',
          });
          if (m['d'] != null && m['d'] != 1 && m['d'] != 2 && m['d'] != 3) {
            fail(p.field('d'), 'Path direction');
          }
          final pos = _track(m['p'], p.field('p'), 2, const [
            0,
            0,
          ], separateEasing: true);
          final size = _track(m['s'], p.field('s'), 2, const [
            0,
            0,
          ], separateEasing: true);
          final radius = _track(m['r'], p.field('r'), 1, const [0]);
          _chargeCommands(8, p);
          if (!hidden) {
            sources.add(
              _Shape(_Primitive(type == 'el', pos, size, radius, m['d'] == 3)),
            );
          }
        case 'sr':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'sy',
            'pt',
            'p',
            'r',
            'ir',
            'is',
            'or',
            'os',
            'd',
            'bm',
          });
          final starType = m['sy'] ?? 1;
          if (starType != 1 && starType != 2) {
            fail(p.field('sy'), 'PolyStar type $starType');
          }
          if (m['d'] != null && m['d'] != 1 && m['d'] != 2 && m['d'] != 3) {
            fail(p.field('d'), 'Path direction');
          }
          final points = _track(m['pt'], p.field('pt'), 1, const [5]);
          final pos = _track(m['p'], p.field('p'), 2, const [
            0,
            0,
          ], separateEasing: true);
          final rot = _track(m['r'], p.field('r'), 1, const [0]);
          final outerRadius = _track(m['or'], p.field('or'), 1, const [0]);
          final outerRoundness = _track(m['os'], p.field('os'), 1, const [0]);
          final innerRadius = starType == 1
              ? (m['ir'] != null
                    ? _track(m['ir'], p.field('ir'), 1, const [0])
                    : Track.zero)
              : null;
          final innerRoundness = starType == 1
              ? (m['is'] != null
                    ? _track(m['is'], p.field('is'), 1, const [0])
                    : Track.zero)
              : null;
          _chargeCommands(12, p);
          if (!hidden) {
            sources.add(
              _Shape(
                _PolyStarGeometry(
                  starType == 1,
                  points,
                  pos,
                  rot,
                  outerRadius,
                  outerRoundness,
                  innerRadius,
                  innerRoundness,
                  m['d'] == 3,
                ),
              ),
            );
          }
        case 'rp':
          needsVectorWorker = true;
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'bm',
            'c',
            'o',
            'm',
            'tr',
          });
          if (!hidden) {
            if (i + 1 < value.length &&
                (i + 2 != value.length ||
                    value.last is! Map ||
                    value.last['ty'] != 'tr')) {
              fail(
                p,
                'Repeater must follow its paints and precede the group transform',
              );
            }
            _repeat(m, p, sources, draws, commands - groupStart);
          }
        case 'op':
          needsVectorWorker = true;
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'bm',
            'a',
            'lj',
            'ml',
          });
          final amount = m['a'] == null
              ? Track.zero
              : _track(m['a'], p.field('a'), 1, const [0.0]);
          final lj = _asIntOrDefault(m['lj'], 1);
          if (lj == null || lj < 1 || lj > 3) {
            fail(p.field('lj'), 'Offset path line join');
          }
          final ml = m['ml'] == null
              ? Track.constantValues(Float32List.fromList(const [4.0]))
              : _track(m['ml'], p.field('ml'), 1, const [4.0]);
          if (!hidden && !(amount.isStatic && amount.constant![0] == 0.0)) {
            for (final shape in _modifierTargets(sources, p)) {
              final input = shape.content;
              if (input is! _Geometry) {
                fail(p, 'Offset path after a non-geometry modifier');
              }
              shape.content = _OffsetPathGeometry(input, amount, lj, ml);
            }
          }
        case 'rd':
          needsVectorWorker = true;
          check(m, p, const {'ty', 'nm', 'mn', 'ix', 'hd', 'bm', 'r'});
          if (m['r'] == null) fail(p.field('r'), 'Missing corner radius');
          final radius = _track(m['r'], p.field('r'), 1, const [0]);
          if (!hidden && !(radius.isStatic && radius.constant![0] == 0)) {
            for (final shape in _modifierTargets(sources, p)) {
              final input = shape.content;
              if (input is _Primitive && input.ellipse) continue;
              if (input is! _Geometry ||
                  input is _RoundedGeometry ||
                  input is _BezierGeometry && input.closures.isNotEmpty) {
                fail(
                  p,
                  'Round corners after a modifier or on a changing closure',
                );
              }
              shape.content = _RoundedGeometry(input, radius);
            }
          }
        case 'tm':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            's',
            'e',
            'o',
            'm',
            'bm',
          });
          final mode = m['m'] ?? 1;
          if (mode != 1 && mode != 2) fail(p.field('m'), 'Trim mode');
          final trim = _Trim(
            [],
            _track(m['s'], p.field('s'), 1, const [0]),
            _track(m['e'], p.field('e'), 1, const [100]),
            _track(m['o'], p.field('o'), 1, const [0]),
            mode == 2,
          );
          if (!hidden) {
            final shapes = _modifierTargets(sources, p);
            trim.inputs.addAll(shapes.map((s) => s.content));
            for (var n = 0; n < shapes.length; n++) {
              shapes[n].content = _TrimPart(trim, n);
            }
          }
          _chargeCommands(1, p);
        case 'fl':
        case 'st':
        case 'gf':
        case 'gs':
          check(m, p, const {
            'ty',
            'nm',
            'mn',
            'ix',
            'hd',
            'c',
            'o',
            'r',
            'w',
            'lc',
            'lj',
            'ml',
            'ml2',
            'd',
            'bm',
            'g',
            's',
            'e',
            't',
            'h',
            'a',
            'fillEnabled',
          });
          final stroke = type == 'st' || type == 'gs';
          final fillEnabled = m['fillEnabled'];
          if (fillEnabled != null) {
            if (stroke) {
              fail(p.field('fillEnabled'), 'Unsupported field');
            }
            if (fillEnabled is! bool) {
              fail(p.field('fillEnabled'), 'Expected boolean fillEnabled');
            }
          }
          if (stroke) {
            hasStroke = true;
          }
          final dash = stroke ? _dash(m['d'], p.field('d')) : null;
          final rule = m['r'] ?? 1;
          if (rule != 1 && rule != 2) fail(p.field('r'), 'Fill rule');
          final cap = _asIntOrDefault(m['lc'], 1);
          final join = _asIntOrDefault(m['lj'], 1);
          if (cap == null ||
              cap < 1 ||
              cap > 3 ||
              join == null ||
              join < 1 ||
              join > 3) {
            fail(p, 'Stroke cap/join');
          }
          final (color, binding) = _paintColor(m['c'], p.field('c'), slots);
          final opacity = m['o'] == null
              ? Track.hundred
              : _track(_property(m['o'], slots, p), p.field('o'), 1, const [
                  100.0,
                ]);
          final width = !stroke && m['w'] == null
              ? Track.one
              : (m['w'] == null
                    ? Track.one
                    : _track(
                        _property(m['w'], slots, p),
                        p.field('w'),
                        1,
                        const [1.0],
                      ));
          if (!hidden && fillEnabled != false) {
            // Account for the copied source-reference list before allocating it.
            _chargeCommands(sources.length + 2, p);
            draws.add(
              _Style(
                sources,
                color,
                opacity,
                width,
                stroke,
                rule == 2,
                cap,
                join,
                number(m['ml'] ?? 4, p.field('ml')),
                colorSlot: binding,
                gradient: (type == 'gf' || type == 'gs')
                    ? _gradient(m, p, slots)
                    : null,
                dash: dash,
              ),
            );
            index?.paint(draws.last as _Style, m);
          } else {
            _chargeCommands(2, p);
          }
        case 'mm':
          check(m, p, const {'ty', 'nm', 'mn', 'ix', 'hd', 'mm', 'bm', 'cix'});
          final mode = _asIntOrDefault(m['mm'], 1);
          if (mode == null || mode < 1 || mode > 5) {
            fail(p.field('mm'), 'Shape op mm mode ${m['mm']}');
          }
          if (!hidden && sources.isNotEmpty) {
            _chargeCommands(sources.length + 1, p);
            final operands = sources.where((s) {
              return s is! _Group || s.hasPathContent;
            }).toList();
            sources.clear();
            if (operands.length == 1) {
              if (mode != 3) {
                sources.add(operands.single);
              }
            } else if (operands.length > 1) {
              sources.add(_Shape(_MergePathSource(operands, mode)));
            }
          } else {
            _chargeCommands(1, p);
          }
        default:
          fail(p.field('ty'), 'Shape op $type');
      }
    }
    final group = _Group(sources, draws, transform ?? _Transform.identity());
    sources.clear();
    draws.clear();
    if (depth == 0) {
      _unwrapGroupShapes(group);
    } else if (index != null) {
      index.transform(group, transform == null ? null : value.last);
    }
    return group;
  }

  static void _unwrapGroupShapes(_Group root) {
    // Groups already have flag storage. Only merges and shared trim
    // operators need a side table. Leaf geometry has no children to visit.
    Set<Object>? operators;
    late final void Function(_PathSource s) visitSource;

    void unwrapList(List<_PathSource> list) {
      for (var i = 0; i < list.length; i++) {
        var s = list[i];
        if (s is _Shape) {
          var next = s.content;
          while (next is _Shape) {
            next = next.content;
          }
          s = list[i] = next;
        }
        visitSource(s);
      }
    }

    visitSource = (_PathSource s) {
      switch (s) {
        case _Group g:
          if ((g._flags & _Group._fUnwrapped) != 0) return;
          g._flags |= _Group._fUnwrapped;
          g.unwrapSources(visitSource);
          for (var i = 0; i < g.drawCount; i++) {
            final d = g.drawAt(i);
            if (d is _Style) {
              d.unwrapSources(visitSource);
            } else if (d is _Group) {
              visitSource(d);
            } else if (d is _RepeaterDraw) {
              visitSource(d.content);
            }
          }
        case _MergePathSource m:
          if ((operators ??= Set<Object>.identity()).add(m)) {
            unwrapList(m.sources);
          }
        case _TrimPart t:
          if ((operators ??= Set<Object>.identity()).add(t.trim)) {
            unwrapList(t.trim.inputs);
          }
      }
    };

    visitSource(root);
  }

  _Dash? _dash(dynamic value, _JsonPath path) {
    if (value == null) return null;
    if (value is! List) fail(path, 'Expected dash array');
    final intervals = <Track>[];
    Track? offset;
    for (var i = 0; i < value.length; i++) {
      final at = path.index(i), m = map(value[i], path.index(i));
      check(m, at, const {'n', 'nm', 'v'});
      final track = _track(m['v'], at.field('v'), 1, const [0]);
      final name = m['n'];
      if (name == 'o') {
        if (offset != null) fail(at, 'Duplicate dash offset');
        offset = track;
      } else if (name == (intervals.length.isEven ? 'd' : 'g')) {
        intervals.add(track);
      } else {
        fail(at.field('n'), 'Expected alternating dash/gap');
      }
    }
    if (intervals.isEmpty) return null;
    // rlottie repeats the last dash when its matching gap is omitted.
    if (intervals.length.isOdd) intervals.add(intervals.last);
    return _Dash(intervals, offset ?? Track.zero);
  }

  _GradientSpec _gradient(
    Map<String, dynamic> m,
    _JsonPath path,
    Map<String, dynamic>? slots,
  ) {
    final g = map(m['g'], path.field('g'));
    check(g, path.field('g'), const {'p', 'k'});
    final count = _asInt(g['p']);
    if (count == null || count <= 0) {
      fail(path.field('g').field('p'), 'Invalid gradient stop count');
    }
    final stops = _track(
      _property(g['k'], slots, path),
      path.field('g').field('k'),
      -1,
      [],
      decode: (raw, at, output, offset, width) {
        if (raw is! List ||
            raw.length < count * 4 ||
            (raw.length - count * 4).isOdd) {
          fail(at, 'Invalid gradient stops');
        }
        final values = _trackValues(at, output, raw.length, width);
        for (var i = 0; i < raw.length; i++) {
          values[offset + i] = float32Number(raw[i], at, i);
        }
        _linearizeGradientColors(values, offset, count);
        return values;
      },
    );
    if (m['t'] != 1 && m['t'] != 2) {
      fail(path.field('t'), 'Gradient type');
    }
    return _GradientSpec(
      count,
      stops,
      _track(m['s'], path.field('s'), 2, const [0, 0], separateEasing: true),
      _track(m['e'], path.field('e'), 2, const [0, 0], separateEasing: true),
      m['t'] == 2,
      m['h'] == null ? null : _track(m['h'], path.field('h'), 1, const [0]),
      m['a'] == null ? null : _track(m['a'], path.field('a'), 1, const [0]),
    );
  }

  Track _track(
    dynamic value,
    _JsonPath path,
    int dimensions,
    List<double> fallback, {
    double z = 0,
    bool separateEasing = false,
    bool shareFallback = true,
    bool gamma = false,
    _TrackDecoder? decode,
    bool Function()? canFoldEqual,
  }) {
    if (value == null) {
      if (!shareFallback) {
        return Track.constant(fallback, gamma: gamma);
      }
      final pool = _staticTrackPool;
      if (pool != null) {
        if (fallback.length == 1) {
          return pool.intern1(fallback[0], gamma: gamma);
        }
        if (fallback.length == 2) {
          return pool.intern2(fallback[0], fallback[1], gamma: gamma);
        }
        if (fallback.length == 3) {
          return pool.intern3(
            fallback[0],
            fallback[1],
            fallback[2],
            gamma: gamma,
          );
        }
      }
      return gamma
          ? Track.constant(fallback, gamma: true)
          : Track.canonicalConstant(fallback);
    }
    final Object? aVal, xVal, raw;
    if (value is PackedProp) {
      aVal = value.a;
      xVal = value.x;
      raw = value.k;
    } else {
      final m = map(value, path);
      check(m, path, const {'a', 'k', 'ix', 'x', 'l'});
      aVal = m['a'];
      xVal = m['x'];
      raw = m['k'];
    }
    if (aVal != null && aVal != 0 && aVal != 1) {
      fail(path.field('a'), 'Invalid animated flag');
    }
    if (xVal != null && xVal != '') fail(path.field('x'), 'Expressions');
    final kPath = path.field('k');
    final firstIsKeyframe =
        raw is List &&
        raw.isNotEmpty &&
        ((raw.first is PackedKeyframe &&
                (raw.first as PackedKeyframe).t != null) ||
            (raw.first is Map && raw.first['t'] != null));
    if (aVal != 1 && !firstIsKeyframe) {
      if (decode == null && dimensions <= 3) {
        final pool = shareFallback
            ? (_staticTrackPool ??= _StaticTrackPool())
            : null;
        if (raw is List) {
          if (raw.length < dimensions) {
            fail(kPath, 'Expected $dimensions components');
          }
          if (dimensions == 1) {
            final v0 = float32Number(raw[0], kPath, 0);
            return shareFallback
                ? pool!.intern1(v0, gamma: gamma)
                : Track.constantValues(Float32List(1)..[0] = v0, gamma: gamma);
          } else if (dimensions == 2) {
            final v0 = float32Number(raw[0], kPath, 0);
            final v1 = float32Number(raw[1], kPath, 1);
            if (raw.length > 2 && number(raw[2], kPath) != z) {
              fail(kPath, 'Non-planar component');
            }
            return shareFallback
                ? pool!.intern2(v0, v1, gamma: gamma)
                : Track.constantValues(
                    Float32List(2)
                      ..[0] = v0
                      ..[1] = v1,
                    gamma: gamma,
                  );
          } else {
            final v0 = float32Number(raw[0], kPath, 0);
            final v1 = float32Number(raw[1], kPath, 1);
            final v2 = float32Number(raw[2], kPath, 2);
            return shareFallback
                ? pool!.intern3(v0, v1, v2, gamma: gamma)
                : Track.constantValues(
                    Float32List(3)
                      ..[0] = v0
                      ..[1] = v1
                      ..[2] = v2,
                    gamma: gamma,
                  );
          }
        } else {
          if (dimensions != 1) fail(kPath, 'Expected $dimensions components');
          final v0 = float32Number(raw, kPath, 0);
          return shareFallback
              ? pool!.intern1(v0, gamma: gamma)
              : Track.constantValues(Float32List(1)..[0] = v0, gamma: gamma);
        }
      }
      final decoded = _decodeSample(
        raw,
        kPath,
        dimensions,
        z,
        decode,
        null,
        0,
        0,
      );
      return Track.constantValues(decoded, gamma: gamma);
    }
    if (raw is! List || raw.isEmpty) fail(kPath, 'Expected keyframes');
    return _animatedTrack(
      raw,
      kPath,
      dimensions,
      z,
      separateEasing,
      decode,
      gamma: gamma,
      canFoldEqual: canFoldEqual,
    );
  }

  Float32List _trackValues(
    _JsonPath path,
    Float32List? output,
    int length,
    int width,
  ) {
    if (output == null) return Float32List(length);
    if (length != width) {
      fail(path.parent!, 'Morph topology/component count changes');
    }
    return output;
  }

  Float32List _decodeSample(
    dynamic raw,
    _JsonPath path,
    int dimensions,
    double z,
    _TrackDecoder? decode,
    Float32List? output,
    int offset,
    int width,
  ) {
    if (decode != null) return decode(raw, path, output, offset, width);
    final data = output ?? Float32List(dimensions);
    if (raw is List) {
      if (raw.length < dimensions) {
        fail(path, 'Expected $dimensions components');
      }
      for (var i = 0; i < dimensions; i++) {
        data[offset + i] = float32Number(raw[i], path, i);
      }
      if (dimensions == 2 && raw.length > 2 && number(raw[2], path) != z) {
        fail(path, 'Non-planar component');
      }
    } else {
      if (dimensions != 1) fail(path, 'Expected $dimensions components');
      data[offset] = float32Number(raw, path, 0);
    }
    return data;
  }

  Track _animatedTrack(
    List raw,
    _JsonPath path,
    int dimensions,
    double z,
    bool separateEasing,
    _TrackDecoder? decode, {
    bool gamma = false,
    bool Function()? canFoldEqual,
  }) {
    // Size the columns from keyframe headers only. Each sample is decoded once,
    // straight into its final slot after the first sample establishes width.
    final last = raw.last;
    if (last is PackedKeyframe) {
      if (last.e != null && last.h != 1) {
        fail(
          path.index(raw.length - 1).field('e'),
          'Missing terminal keyframe',
        );
      }
    } else if (last is Map<String, dynamic> &&
        last['e'] != null &&
        last['h'] != 1) {
      fail(path.index(raw.length - 1).field('e'), 'Missing terminal keyframe');
    }
    final count = raw.length;
    var times = _timesScratch;
    if (times == null || times.length < count) {
      times = _timesScratch = Float64List(math.max(16, count));
    }
    var metadata = _metaScratch;
    final metaCap = count * 3;
    if (metadata == null || metadata.length < metaCap) {
      metadata = _metaScratch = Int32List(math.max(48, metaCap));
    }
    var explicitEnds = 0;
    for (final key in raw) {
      if (key is PackedKeyframe) {
        if (key.e != null) explicitEnds++;
      } else if (key is Map<String, dynamic>) {
        if (key['e'] != null) explicitEnds++;
      }
    }
    Float32List? tangents;
    var hasNonZeroTangent = false;
    late final Float32List values;
    late final int valLen;
    late final Float32List firstSample;
    late final int width, stride;
    var endIndex = count;
    var previousValue = 0;
    var hasAnyEase = false;
    var easingSafe = true;
    var maxEaseCount = 0;
    var maxEaseOffset = 0;
    for (var i = 0; i < raw.length; i++) {
      final at = path.index(i);
      final rawKey = raw[i];
      final Object? to, ti, tVal, s, e, hVal, oVal, iVal;
      if (rawKey is PackedKeyframe) {
        to = rawKey.to;
        ti = rawKey.ti;
        tVal = rawKey.t;
        s = rawKey.s;
        e = rawKey.e;
        hVal = rawKey.h;
        oVal = rawKey.o;
        iVal = rawKey.i;
      } else {
        final k = map(rawKey, at);
        check(k, at, const {'t', 's', 'e', 'h', 'i', 'o', 'to', 'ti', 'n'});
        to = k['to'];
        ti = k['ti'];
        tVal = k['t'];
        s = k['s'];
        e = k['e'];
        hVal = k['h'];
        oVal = k['o'];
        iVal = k['i'];
      }
      if (to != null) {
        final updated = _writeTangent(
          to,
          'to',
          dimensions,
          at,
          tangents,
          i * 4,
          count,
        );
        if (updated != null) {
          tangents = updated;
          hasNonZeroTangent = true;
        }
      }
      if (ti != null) {
        final updated = _writeTangent(
          ti,
          'ti',
          dimensions,
          at,
          tangents,
          i * 4 + 2,
          count,
        );
        if (updated != null) {
          tangents = updated;
          hasNonZeroTangent = true;
        }
      }
      if ((to == null) != (ti == null)) fail(at, 'Incomplete spatial tangents');

      final time = number(tVal, at, 't');
      if (i != 0 && time <= times[i - 1]) {
        fail(at, 'Keyframe times must increase');
      }
      times[i] = time;
      if (i == 0) {
        if (s == null) fail(at, 'Missing initial keyframe value');
        final first = _decodeSample(
          s,
          at.field('s'),
          dimensions,
          z,
          decode,
          null,
          0,
          0,
        );
        firstSample = first;
        width = first.length;
        stride = options.useSimd && width >= 32 ? (width + 3) & ~3 : width;
        valLen = (count + explicitEnds) * stride;
        values = _sampleStorage(valLen);
        values.setRange(0, width, first);
        if (stride > width) {
          values.fillRange(width, stride, 0.0);
        }
      } else {
        final offset = i * stride;
        if (s == null) {
          values.setRange(offset, offset + width, values, previousValue);
        } else {
          _decodeSample(
            s,
            at.field('s'),
            dimensions,
            z,
            decode,
            values,
            offset,
            width,
          );
        }
        if (stride > width) {
          values.fillRange(offset + width, offset + stride, 0.0);
        }
      }
      final hold = hVal == 1;
      var flags = (hold ? Keyframes.holdFlag : 0) | Keyframes.linearFlag;
      if (to != null) flags |= Keyframes.tangentFlag;
      previousValue = i * stride;
      if (e != null) {
        final offset = endIndex++ * stride;
        _decodeSample(
          e,
          at.field('e'),
          dimensions,
          z,
          decode,
          values,
          offset,
          width,
        );
        if (stride > width) {
          values.fillRange(offset + width, offset + stride, 0.0);
        }
        metadata[count + i] = previousValue = offset;
        flags |= Keyframes.endFlag;
      } else {
        metadata[count + i] = math.min(i + 1, count - 1) * stride;
      }
      metadata[2 * count + i] = 0;
      if (!hold && oVal != null && iVal != null) {
        final Object? ox, oy, ix, iy;
        if (oVal is PackedEase) {
          ox = oVal.x;
          oy = oVal.y;
        } else {
          final out = map(oVal, at.field('o'));
          ox = out['x'];
          oy = out['y'];
        }
        if (iVal is PackedEase) {
          ix = iVal.x;
          iy = iVal.y;
        } else {
          final inc = map(iVal, at.field('i'));
          ix = inc['x'];
          iy = inc['y'];
        }
        final oxLength = _easeLength(ox, at), oyLength = _easeLength(oy, at);
        final ixLength = _easeLength(ix, at), iyLength = _easeLength(iy, at);
        final components = math.max(
          math.max(oxLength, oyLength),
          math.max(ixLength, iyLength),
        );
        if (components != 1 &&
            components != width &&
            !(dimensions == 2 && components == 3)) {
          fail(at, 'Easing component count');
        }
        if (!_easeMatches(oxLength, components) ||
            !_easeMatches(oyLength, components) ||
            !_easeMatches(ixLength, components) ||
            !_easeMatches(iyLength, components)) {
          fail(at, 'Easing component mismatch');
        }
        var n = math.min(
          separateEasing ? width : math.min(width, 1),
          components,
        );
        var buf = _easeScratch;
        if (buf == null || buf.length < n * 4) {
          buf = _easeScratch = Float64List(math.max(8, n * 4));
        }
        for (var j = 0; j < n; j++) {
          final x1 = _easeValue(ox, j).clamp(0.0, 1.0);
          final y1 = _easeValue(oy, j);
          final x2 = _easeValue(ix, j).clamp(0.0, 1.0);
          final y2 = _easeValue(iy, j);
          final base = j * 4;
          buf[base] = x1;
          buf[base + 1] = y1;
          buf[base + 2] = x2;
          buf[base + 3] = y2;
          if (x1 != y1 || x2 != y2) flags &= ~Keyframes.linearFlag;
        }
        if ((flags & Keyframes.linearFlag) == 0) {
          if (n > 1) {
            var same = true;
            for (var j = 1; j < n; j++) {
              final base = j * 4;
              if (buf[base] != buf[0] ||
                  buf[base + 1] != buf[1] ||
                  buf[base + 2] != buf[2] ||
                  buf[base + 3] != buf[3]) {
                same = false;
                break;
              }
            }
            if (same) n = 1;
          }
          for (var j = 0; j < n; j++) {
            final y1 = buf[j * 4 + 1];
            final y2 = buf[j * 4 + 3];
            if (!y1.isFinite ||
                y1.abs() > 1e15 ||
                !y2.isFinite ||
                y2.abs() > 1e15) {
              easingSafe = false;
            }
          }
          final pool = _easingPool ??= _EasingPool();
          final easeOff = n == 1
              ? pool.internQuad(buf[0], buf[1], buf[2], buf[3])
              : pool.appendRange(buf, n * 4);
          metadata[2 * count + i] = easeOff;
          flags |= n << 4;
          hasAnyEase = true;
          if (n > maxEaseCount) maxEaseCount = n;
          if (easeOff > maxEaseOffset) maxEaseOffset = easeOff;
        }
      }
      metadata[i] = flags;
    }
    if (count == 1) {
      return Track.constantValues(firstSample, gamma: gamma);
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
    final easingTable = hasAnyEase ? _easingPool!.table : EasingTable.empty;
    final slabPool = _keyframeSlabPool ??= _KeyframeSlabPool(easingTable);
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

  Float32List? _writeTangent(
    dynamic value,
    String name,
    int dimensions,
    _JsonPath at,
    Float32List? output,
    int offset,
    int count,
  ) {
    if (value is! List || value.length < 2) {
      fail(at.field(name), 'Invalid spatial tangent');
    }
    if (dimensions != 2 && value.any((n) => n != 0)) {
      fail(at.field(name), 'Spatial tangent on non-position');
    }
    final x = float32Number(value[0], at), y = float32Number(value[1], at);
    if (x == 0.0 && y == 0.0) return null;
    var dst = output;
    if (dst == null) {
      final needed = count * 4;
      dst = _tangentsScratch;
      if (dst == null || dst.length < needed) {
        dst = _tangentsScratch = Float32List(math.max(64, needed));
      } else {
        dst.fillRange(0, needed, 0.0);
      }
    }
    dst[offset] = x;
    dst[offset + 1] = y;
    return dst;
  }

  // Easing controls are either scalars or JSON lists. Validate all components,
  // even when the track only uses the first control tuple.
  int _easeLength(dynamic value, _JsonPath at) {
    if (value is! List) {
      number(value, at);
      return 1;
    }
    for (final component in value) {
      number(component, at);
    }
    return value.length;
  }

  bool _easeMatches(int length, int count) => length == 1 || length == count;

  double _easeValue(dynamic value, int index) =>
      ((value is List ? value[value.length == 1 ? 0 : index] : value) as num)
          .toDouble();

  static bool _isHexDigits(String s) {
    for (var i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      final isDigit = c >= 0x30 && c <= 0x39;
      final isUpper = c >= 0x41 && c <= 0x46;
      final isLower = c >= 0x61 && c <= 0x66;
      if (!isDigit && !isUpper && !isLower) return false;
    }
    return true;
  }
}
