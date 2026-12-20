import 'dart:math' as math;
import 'dart:typed_data';

const _isWeb = bool.fromEnvironment('dart.library.js_interop');

/// Shared per-scene easing control table (`[x1, y1, x2, y2, ...]`).
/// Deduplicates identical cubic-bezier easing curves across all tracks in a
/// compiled scene while preserving exact Float64 precision.
final class EasingTable {
  EasingTable(this.data);
  static final EasingTable empty = EasingTable(Float64List(0));
  Float64List data;

  // Adjacent tracks often use the same interned curve at the same progress.
  // The controls are immutable after compilation. Forks can share this one
  // exact result without sharing a cursor or a track output buffer.
  int _index = -1;
  double _x = 0;
  double _result = 0;
}

/// Shared per-scene keyframe data arena.
/// Shares times, metadata, tangents and small value arrays between tracks.
/// Large tracks store their samples directly in a dedicated values array
/// to avoid staging and copying them during compilation.
final class KeyframeSlab {
  KeyframeSlab({
    required this.times,
    required this.values,
    required this.metadata,
    required this.tangents,
    required this.easingTable,
  });

  static final Float64List emptyF64 = Float64List(0);
  static final Float32List emptyF32 = Float32List(0);
  static final Int32List emptyI32 = Int32List(0);

  Float64List times;
  Float32List values;
  Int32List metadata;
  Float32List tangents;
  EasingTable easingTable;
  Float32x4List? _simdValues;

  Float32x4List? get simdValues {
    final existing = _simdValues;
    if (existing != null) return existing;
    if (_isWeb || values.length < 4 || (values.offsetInBytes & 15) != 0) {
      return null;
    }
    return _simdValues = values.buffer.asFloat32x4List(
      values.offsetInBytes,
      values.length ~/ 4,
    );
  }

  void invalidateSimdView() {
    _simdValues = null;
  }
}

/// Shared compiled keyframes backed by a per-scene [KeyframeSlab].
/// Search touches only [times]; interpolation reads one contiguous vector pair.
/// Metadata is stored either in compact 1-Int32 format
/// (`(easeIdx << 8) | (easeCount << 4) | flags`) when there are no explicit
/// end overrides, or in 3 Int32 columns (`flags`, `endOffset`, `easeOffset`).
/// Values stay component-interleaved because consumers use the whole vector.
class Keyframes {
  factory Keyframes(
    Float64List times,
    int width,
    int stride,
    Int32List metadata,
    Float32List values,
    EasingTable easingTable,
    Float32List? tangents,
    bool simd, {
    bool compactMeta = false,
    bool? easingSafe,
  }) {
    final slab = KeyframeSlab(
      times: times,
      values: values,
      metadata: metadata,
      tangents: tangents ?? KeyframeSlab.emptyF32,
      easingTable: easingTable,
    );
    return Keyframes.slab(
      slab,
      count: times.length,
      width: width,
      stride: stride,
      timesOffset: 0,
      valuesOffset: 0,
      valuesLength: values.length,
      metaOffset: 0,
      tangentsOffset: tangents == null ? -1 : 0,
      simd: simd,
      compactMeta: compactMeta,
      easingSafe: easingSafe,
    );
  }

  factory Keyframes.slab(
    KeyframeSlab slab, {
    required int count,
    required int width,
    required int stride,
    required int timesOffset,
    required int valuesOffset,
    required int valuesLength,
    required int metaOffset,
    required int tangentsOffset,
    required bool simd,
    bool compactMeta = false,
    bool? valuesSafe,
    bool? easingSafe,
  }) {
    final finiteSafe =
        (valuesSafe ??
            valuesRangeSimdSafe(slab.values, valuesOffset, valuesLength)) &&
        (easingSafe ?? _easingSafe(slab.easingTable.data));
    final useSimd =
        simd &&
        !_isWeb &&
        width >= 32 &&
        finiteSafe &&
        (valuesOffset & 3) == 0 &&
        (stride & 3) == 0;
    final flags =
        (compactMeta ? _fCompactMeta : 0) |
        (finiteSafe ? _fFiniteSafe : 0) |
        (useSimd ? _fUseSimd : 0);
    return Keyframes._(
      slab,
      count,
      width,
      stride,
      timesOffset,
      valuesOffset,
      valuesLength,
      metaOffset,
      tangentsOffset,
      flags,
    );
  }

  Keyframes._(
    this._slab,
    this.count,
    this.width,
    this.stride,
    this.timesOffset,
    this.valuesOffset,
    this.valuesLength,
    this.metaOffset,
    this.tangentsOffset,
    this._flags,
  ) : _spatial = tangentsOffset < 0 || width < 2
          ? null
          : List<_SpatialCurve?>.filled(count, null);

  static const int _fCompactMeta = 1;
  static const int _fFiniteSafe = 2;
  static const int _fUseSimd = 4;

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static bool valuesRangeSimdSafe(Float32List values, int start, int length) {
    final end = start + length;
    var i = start;
    final end4 = end - 3;
    while (i < end4) {
      final v0 = values[i];
      final v1 = values[i + 1];
      final v2 = values[i + 2];
      final v3 = values[i + 3];
      if (!v0.isFinite ||
          v0.abs() > 1e18 ||
          !v1.isFinite ||
          v1.abs() > 1e18 ||
          !v2.isFinite ||
          v2.abs() > 1e18 ||
          !v3.isFinite ||
          v3.abs() > 1e18) {
        return false;
      }
      i += 4;
    }
    while (i < end) {
      final v = values[i++];
      if (!v.isFinite || v.abs() > 1e18) return false;
    }
    return true;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static bool _easingSafe(Float64List easing) {
    final n = easing.length;
    for (var i = 1; i < n; i += 2) {
      final y = easing[i];
      if (!y.isFinite || y.abs() > 1e15) return false;
    }
    return true;
  }

  static final _SpatialCurve _noSpatial = _SpatialCurve._none();

  _SpatialCurve? _spatialAt(int key) {
    final table = _spatial;
    if (table == null) return null;
    final cached = table[key];
    // Value check (not identical(..., _noSpatial)) so Keyframes sent across
    // isolates (compile pool -> UI -> raster worker) never misread the sentinel.
    if (cached != null) return cached.lengths.isEmpty ? null : cached;
    if (tangentsOffset < 0 ||
        key >= count - 1 ||
        isHold(key) ||
        !hasTangents(key)) {
      table[key] = _noSpatial;
      return null;
    }
    final t = _slab.tangents;
    final a = valuesOffset + key * stride;
    final b = valuesOffset + endOffset(key);
    final j = tangentsOffset + key * 4;
    if (t[j] != 0 || t[j + 1] != 0 || t[j + 2] != 0 || t[j + 3] != 0) {
      return table[key] = _SpatialCurve(_slab.values, a, b, t, j);
    }
    table[key] = _noSpatial;
    return null;
  }

  /// Preserve segment metadata and tangents when applying affine value edits.
  Keyframes withValues(Float32List replacement) {
    if (replacement.length != valuesLength) {
      throw ArgumentError('Invalid sample count');
    }
    return Keyframes.slab(
      KeyframeSlab(
        times: times,
        values: replacement,
        metadata: metadata,
        tangents: _slab.tangents,
        easingTable: _slab.easingTable,
      ),
      count: count,
      width: width,
      stride: stride,
      timesOffset: timesOffset,
      valuesOffset: 0,
      valuesLength: valuesLength,
      metaOffset: metaOffset,
      tangentsOffset: tangentsOffset,
      simd: _useSimd,
      compactMeta: _compactMeta,
    );
  }

  static const holdFlag = 1, endFlag = 2, tangentFlag = 4, linearFlag = 8;
  static final Float64List emptyEasing = Float64List(0);

  final KeyframeSlab _slab;
  final int count, width, stride;
  final int timesOffset, valuesOffset, valuesLength, metaOffset, tangentsOffset;
  final int _flags;
  final List<_SpatialCurve?>? _spatial;

  KeyframeSlab get slab => _slab;
  Float64List get times => _slab.times;
  Int32List get metadata => _slab.metadata;
  Float32List get values => _slab.values;
  Float64List get easing => _slab.easingTable.data;
  Float32List? get tangents => tangentsOffset < 0 ? null : _slab.tangents;
  bool get hasAnyTangents => tangentsOffset >= 0;
  bool get isFiniteSafe => (_flags & _fFiniteSafe) != 0;
  bool get _compactMeta => (_flags & _fCompactMeta) != 0;
  bool get _useSimd => (_flags & _fUseSimd) != 0;
  Float32x4List? get simdValues => _useSimd ? _slab.simdValues : null;

  @pragma('vm:prefer-inline')
  double get firstTime => _slab.times[timesOffset];
  @pragma('vm:prefer-inline')
  double get lastTime => _slab.times[timesOffset + count - 1];
  @pragma('vm:prefer-inline')
  double timeAt(int key) => _slab.times[timesOffset + key];
  @pragma('vm:prefer-inline')
  int flagsAt(int key) => _slab.metadata[metaOffset + key];
  @pragma('vm:prefer-inline')
  bool isHold(int key) => _slab.metadata[metaOffset + key] & holdFlag != 0;
  @pragma('vm:prefer-inline')
  bool hasEnd(int key) => _slab.metadata[metaOffset + key] & endFlag != 0;
  @pragma('vm:prefer-inline')
  bool hasTangents(int key) =>
      _slab.metadata[metaOffset + key] & tangentFlag != 0;
  @pragma('vm:prefer-inline')
  int endOffset(int key) {
    if (_compactMeta) {
      final next = key + 1;
      return (next < count ? next : count - 1) * stride;
    }
    return _slab.metadata[metaOffset + count + key];
  }

  @pragma('vm:prefer-inline')
  int easeOffset(int key) => _compactMeta
      ? ((_slab.metadata[metaOffset + key] >>> 8) << 2)
      : _slab.metadata[metaOffset + 2 * count + key];
  @pragma('vm:prefer-inline')
  int easeCount(int key) => _compactMeta
      ? ((_slab.metadata[metaOffset + key] >> 4) & 0xF)
      : (_slab.metadata[metaOffset + key] >> 4);

  double ease(int index, double x) {
    if (x <= 0.0) return 0.0;
    if (x >= 1.0) return 1.0;
    final table = _slab.easingTable;
    if (table._index == index && table._x == x) return table._result;
    final result = _solve(table.data, index, x);
    table._index = index;
    table._x = x;
    table._result = result;
    return result;
  }

  static double _solve(Float64List controls, int index, double x) {
    final x1 = controls[index], y1 = controls[index + 1];
    final x2 = controls[index + 2], y2 = controls[index + 3];
    if (x1 == y1 && x2 == y2) return x;
    final c3 = 3.0 * x1;
    final c2 = 3.0 * x2 - 6.0 * x1;
    final c1 = 1.0 - 3.0 * x2 + c3;
    var lo = 0.0, hi = 1.0, t = x;
    // Bracketed Newton: converges even for flat endpoint slopes.
    for (var i = 0; i < 16; i++) {
      final error = (c1 * t + c2) * t * t + c3 * t - x;
      if (error.abs() < 1e-7) break;
      if (error > 0) {
        hi = t;
      } else {
        lo = t;
      }
      final slope = 3.0 * c1 * t * t + 2.0 * c2 * t + c3;
      final candidate = slope.abs() > 1e-7 ? t - error / slope : -1.0;
      t = candidate > lo && candidate < hi ? candidate : (lo + hi) * .5;
    }
    // Evaluate y(t) in Bernstein form rather than Horner monomials: for
    // t in [0, 1], each basis weight is non-negative and their sum is <= 1,
    // so finite Float64 control points (even 1e308) cannot overflow or cancel
    // into NaN.
    final mt = 1.0 - t;
    return 3.0 * mt * mt * t * y1 + 3.0 * mt * t * t * y2 + t * t * t;
  }
}

class Track {
  /// Largest finite IEEE 754 binary32 value. Track storage and sampling clamp
  /// extrapolated values into `[-maxFiniteFloat32, maxFiniteFloat32]` so
  /// `Float32List` outputs never overflow to `Infinity` or `NaN`.
  static const double maxFiniteFloat32 = 3.4028234663852886e+38;

  @pragma('vm:prefer-inline')
  static double _clampFloat32(double value) {
    if (value > maxFiniteFloat32) return maxFiniteFloat32;
    if (value < -maxFiniteFloat32) return -maxFiniteFloat32;
    return value.isNaN ? 0.0 : value;
  }

  @pragma('vm:prefer-inline')
  static double _lerpFloat32(double start, double end, double t) {
    if (start == end) return start;
    final value = start + (end - start) * t;
    if (value > maxFiniteFloat32) return maxFiniteFloat32;
    if (value < -maxFiniteFloat32) return -maxFiniteFloat32;
    return value.isNaN ? start : value;
  }

  static final Track zero = Track.constantValues(Float32List.fromList([0.0]));
  static final Track one = Track.constantValues(Float32List.fromList([1.0]));
  static final Track hundred = Track.constantValues(
    Float32List.fromList([100.0]),
  );
  static final Track zero2 = Track.constantValues(
    Float32List.fromList([0.0, 0.0]),
  );
  static final Track hundred2 = Track.constantValues(
    Float32List.fromList([100.0, 100.0]),
  );
  static final Track zero3Gamma = Track.constantValues(
    Float32List.fromList([0.0, 0.0, 0.0]),
    gamma: true,
  );

  /// Returns a shared immutable constant track for common Lottie defaults.
  static Track canonicalConstant(List<double> fallback) {
    final len = fallback.length;
    if (len == 1) {
      final v = fallback[0];
      if (v == 0.0) return zero;
      if (v == 100.0) return hundred;
      if (v == 1.0) return one;
    } else if (len == 2) {
      final a = fallback[0], b = fallback[1];
      if (a == 0.0 && b == 0.0) return zero2;
      if (a == 100.0 && b == 100.0) return hundred2;
    }
    return Track.constant(fallback);
  }

  Track.fork(Track source)
    : constant = source.constant,
      keyframes = source.keyframes,
      _flags = source._flags;
  Track.constant(List<double> value, {bool gamma = false})
    : this.constantValues(Float32List.fromList(value), gamma: gamma);
  Track.constantValues(this.constant, {bool gamma = false})
    : keyframes = null,
      _flags = gamma ? _fGamma : 0;
  Track.animated(Keyframes data, bool simd, {bool gamma = false})
    : constant = null,
      keyframes = data,
      _flags = (simd ? _fSimd : 0) | (gamma ? _fGamma : 0);

  static final Float32List _srgbToLinear = _buildSrgbToLinear();
  static const int _lutSize = 4096;
  static final Float32List _linearToSrgb = _buildLinearToSrgb();

  static Float32List _buildSrgbToLinear() {
    final lut = Float32List(256);
    for (var i = 0; i < 256; i++) {
      final v = i / 255.0;
      lut[i] = v <= .04045
          ? v / 12.92
          : math.pow((v + .055) / 1.055, 2.4).toDouble();
    }
    return lut;
  }

  static Float32List _buildLinearToSrgb() {
    final lut = Float32List(_lutSize + 1);
    for (var i = 0; i <= _lutSize; i++) {
      final v = i / _lutSize;
      lut[i] = v <= .0031308 ? v * 12.92 : math.pow(v, 1 / 2.4) * 1.055 - .055;
    }
    return lut;
  }

  static double srgbToLinear(double v) =>
      _srgbToLinear[(v.clamp(0.0, 1.0) * 255).round()];

  static double linearToSrgb(double v) {
    if (v <= 0) return 0;
    if (v >= 1) return 1;
    if (v <= .0031308) return v * 12.92;
    final scaled = v * _lutSize;
    final idx = scaled.floor();
    if (idx >= _lutSize) return 1;
    final frac = scaled - idx;
    final a = _linearToSrgb[idx];
    return a + (_linearToSrgb[idx + 1] - a) * frac;
  }

  final Float32List? constant;
  final Keyframes? keyframes;
  int get valueCount => constant?.length ?? keyframes!.width;
  // Keep the two sampling options in one word, including on static tracks.
  static const int _fSimd = 1;
  static const int _fGamma = 2;
  int _flags;
  bool get simd => _flags & _fSimd != 0;
  bool get gamma => _flags & _fGamma != 0;
  set gamma(bool value) =>
      _flags = value ? _flags | _fGamma : _flags & ~_fGamma;
  Float32List? _output;
  Float32x4List? _outputSimd;
  var _cursor = 0;
  double _last = double.nan;
  bool get isStatic => constant != null;

  /// Segment selected by the most recent call to [at].
  int get segmentIndex => _cursor;

  /// Identifies the current sample within this track after [at]. Finite
  /// keyframe times increase strictly, so a hold can use its start time.
  /// The two tails have distinct keys even when a seek leaves a stale cursor.
  double get sampleKey {
    final data = keyframes;
    if (data == null) return 0;
    if (_last < data.firstTime) return double.negativeInfinity;
    if (_last >= data.lastTime) return double.infinity;
    return data.isHold(_cursor) ? data.timeAt(_cursor) : _last;
  }

  /// Returns a borrowed, read-only sample, valid until the next evaluation.
  @pragma('vm:prefer-inline')
  Float32List at(double frame) {
    if (constant != null) return constant!;
    if (frame == _last) return _output!;
    return _evaluate(frame);
  }

  @pragma('vm:prefer-inline')
  static double _unitProgress(double t) => !(t > 0) ? 0 : (t >= 1 ? 1 : t);

  static int _findSegment(
    Float64List times,
    int offset,
    double frame,
    int lo,
    int hi,
  ) {
    while (lo + 1 < hi) {
      final mid = (lo + hi) >> 1;
      if (times[offset + mid] <= frame) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  Float32List _evaluate(double frame) {
    final previous = _last;
    _last = frame;
    final data = keyframes!;
    final times = data.times;
    final tOff = data.timesOffset;
    final cnt = data.count;
    final values = data.values;
    final vOff = data.valuesOffset;
    final stride = data.stride;
    final len = data.width;
    final output = _output ??= Float32List(len);
    if (frame < times[tOff]) {
      if (previous < times[tOff]) return output;
      output.setRange(0, len, values, vOff);
      return output;
    }
    if (frame >= times[tOff + cnt - 1]) {
      if (previous >= times[tOff + cnt - 1]) return output;
      output.setRange(0, len, values, vOff + (cnt - 1) * stride);
      return output;
    }
    var key = _cursor;
    // Playback normally stays on this segment or advances by one.
    // A seek still has logarithmic cost, even for a very long track.
    if (frame >= times[tOff + key + 1]) {
      key++;
      if (frame >= times[tOff + key + 1]) {
        key = _findSegment(times, tOff, frame, key + 1, cnt - 1);
      }
      _cursor = key;
    } else if (frame < times[tOff + key]) {
      _cursor = key = _findSegment(times, tOff, frame, 0, key);
    }
    final a = vOff + key * stride;
    final flags = data.metadata[data.metaOffset + key];
    if (flags & Keyframes.holdFlag != 0) {
      // The cursor can survive a seek past either end of the track.
      // Check the previous time against both boundaries before reusing it.
      if (previous >= times[tOff + key] && previous < times[tOff + key + 1]) {
        return output;
      }
      output.setRange(0, len, values, a);
      return output;
    }
    final b = vOff + data.endOffset(key);
    final t0 = times[tOff + key];
    final dt = times[tOff + key + 1] - t0;
    final fraction = dt <= 0 ? 0.0 : (frame - t0) / dt;
    if (fraction <= 0.0) {
      output.setRange(0, len, values, a);
      return output;
    }
    // Match double.clamp's upper bound for NaN as well. The two
    // endpoint branches already constrain the interpolation fraction.
    if (!(fraction < 1.0)) {
      output.setRange(0, len, values, b);
      return output;
    }
    final easeOffset = data.easeOffset(key);
    final easeCount = data.easeCount(key);
    final linear = flags & Keyframes.linearFlag != 0;
    final spatial = data._spatialAt(key);
    final t = (linear || (spatial == null && easeCount > 1))
        ? fraction
        : data.ease(easeOffset, fraction);
    if (spatial != null) {
      spatial.sample(_unitProgress(t), output);
    } else if (gamma) {
      final clampedP = _unitProgress(t);
      final s2l = _srgbToLinear;
      final l2s = _linearToSrgb;
      for (var i = 0; i < len; i++) {
        final aLin = s2l[(values[a + i] * 255).round().clamp(0, 255)];
        final bLin = s2l[(values[b + i] * 255).round().clamp(0, 255)];
        final lin = aLin + (bLin - aLin) * clampedP;
        if (lin <= 0) {
          output[i] = 0.0;
        } else if (lin >= 1) {
          output[i] = 1.0;
        } else if (lin <= .0031308) {
          output[i] = lin * 12.92;
        } else {
          final scaled = lin * _lutSize;
          final idx = scaled.floor();
          if (idx >= _lutSize) {
            output[i] = 1.0;
          } else {
            final base = l2s[idx];
            output[i] = base + (l2s[idx + 1] - base) * (scaled - idx);
          }
        }
      }
    } else if (data.isFiniteSafe) {
      if (easeCount <= 1 || linear) {
        if (!linear) {
          if (t == 0.0) {
            output.setRange(0, len, values, a);
            return output;
          }
          if (t == 1.0) {
            output.setRange(0, len, values, b);
            return output;
          }
        }
        if (simd && !_isWeb && len >= 32 && data.simdValues != null) {
          final vectors = data.simdValues!;
          final av = a ~/ 4, bv = b ~/ 4;
          final ov = _outputSimd ??= output.buffer.asFloat32x4List(0, len ~/ 4);
          final ovLen = ov.length;
          if (av >= 0 &&
              bv >= 0 &&
              av + ovLen <= vectors.length &&
              bv + ovLen <= vectors.length &&
              a + len <= values.length &&
              b + len <= values.length) {
            _lerpSimdUnchecked(
              vectors,
              ov,
              av,
              bv,
              ovLen,
              t,
              values,
              output,
              a,
              b,
              len,
            );
          } else {
            final tv = Float32x4.splat(t);
            for (var i = 0; i < ovLen; i++) {
              ov[i] =
                  vectors[av + i] + (vectors[bv + i] - vectors[av + i]) * tv;
            }
            final t32 = tv.x;
            for (var i = ovLen * 4; i < len; i++) {
              final start = values[a + i];
              output[i] = start + (values[b + i] - start) * t32;
            }
          }
        } else if (a >= 0 &&
            b >= 0 &&
            a + len <= values.length &&
            b + len <= values.length) {
          _lerpScalarUnchecked(values, output, a, b, len, t);
        } else {
          for (var i = 0; i < len; i++) {
            final start = values[a + i];
            output[i] = start + (values[b + i] - start) * t;
          }
        }
      } else {
        for (var i = 0; i < len; i++) {
          final p = data.ease(easeOffset + 4 * (i % easeCount), fraction);
          final start = values[a + i];
          output[i] = start + (values[b + i] - start) * p;
        }
      }
    } else if (easeCount <= 1 || linear) {
      if (a >= 0 &&
          b >= 0 &&
          a + len <= values.length &&
          b + len <= values.length) {
        _lerpScalarClampUnchecked(values, output, a, b, len, t);
      } else {
        for (var i = 0; i < len; i++) {
          output[i] = _lerpFloat32(values[a + i], values[b + i], t);
        }
      }
    } else {
      for (var i = 0; i < len; i++) {
        final p = data.ease(easeOffset + 4 * (i % easeCount), fraction);
        output[i] = _lerpFloat32(values[a + i], values[b + i], p);
      }
    }
    return output;
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _lerpSimdUnchecked(
    Float32x4List vectors,
    Float32x4List ov,
    int av,
    int bv,
    int ovLen,
    double t,
    Float32List values,
    Float32List output,
    int a,
    int b,
    int len,
  ) {
    var i = 0;
    // Pass the scalar across the call boundary. AOT boxes Float32x4
    // arguments, but keeps the local splat in a SIMD register.
    final tv = Float32x4.splat(t);
    final ovLen4 = ovLen - 3;
    while (i < ovLen4) {
      final a0 = vectors[av + i];
      final a1 = vectors[av + i + 1];
      final a2 = vectors[av + i + 2];
      final a3 = vectors[av + i + 3];
      ov[i] = a0 + (vectors[bv + i] - a0) * tv;
      ov[i + 1] = a1 + (vectors[bv + i + 1] - a1) * tv;
      ov[i + 2] = a2 + (vectors[bv + i + 2] - a2) * tv;
      ov[i + 3] = a3 + (vectors[bv + i + 3] - a3) * tv;
      i += 4;
    }
    while (i < ovLen) {
      final a0 = vectors[av + i];
      ov[i] = a0 + (vectors[bv + i] - a0) * tv;
      i++;
    }
    final t32 = tv.x;
    for (var j = ovLen << 2; j < len; j++) {
      final start = values[a + j];
      output[j] = start + (values[b + j] - start) * t32;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _lerpScalarUnchecked(
    Float32List values,
    Float32List output,
    int a,
    int b,
    int len,
    double t,
  ) {
    var i = 0, ai = a, bi = b;
    final len4 = len - 3;
    while (i < len4) {
      final s0 = values[ai];
      final s1 = values[ai + 1];
      final s2 = values[ai + 2];
      final s3 = values[ai + 3];
      output[i] = s0 + (values[bi] - s0) * t;
      output[i + 1] = s1 + (values[bi + 1] - s1) * t;
      output[i + 2] = s2 + (values[bi + 2] - s2) * t;
      output[i + 3] = s3 + (values[bi + 3] - s3) * t;
      i += 4;
      ai += 4;
      bi += 4;
    }
    for (; i < len; i++, ai++, bi++) {
      final start = values[ai];
      output[i] = start + (values[bi] - start) * t;
    }
  }

  @pragma('vm:unsafe:no-bounds-checks')
  @pragma('vm:unsafe:no-interrupts')
  static void _lerpScalarClampUnchecked(
    Float32List values,
    Float32List output,
    int a,
    int b,
    int len,
    double t,
  ) {
    var i = 0, ai = a, bi = b;
    final len4 = len - 3;
    while (i < len4) {
      output[i] = _lerpFloat32(values[ai], values[bi], t);
      output[i + 1] = _lerpFloat32(values[ai + 1], values[bi + 1], t);
      output[i + 2] = _lerpFloat32(values[ai + 2], values[bi + 2], t);
      output[i + 3] = _lerpFloat32(values[ai + 3], values[bi + 3], t);
      i += 4;
      ai += 4;
      bi += 4;
    }
    for (; i < len; i++, ai++, bi++) {
      output[i] = _lerpFloat32(values[ai], values[bi], t);
    }
  }

  double scalar(double frame) => at(frame)[0];
}

/// Arc-length lookup for spatial position keyframes, built lazily on first use.
class _SpatialCurve {
  _SpatialCurve._none() : points = Float32List(0), lengths = Float32List(0);

  _SpatialCurve(Float32List values, int a, int b, Float32List tangents, int t)
    : points = Float32List(8),
      lengths = Float32List(129) {
    points[0] = values[a];
    points[1] = values[a + 1];
    points[2] = Track._clampFloat32(values[a] + tangents[t]);
    points[3] = Track._clampFloat32(values[a + 1] + tangents[t + 1]);
    points[4] = Track._clampFloat32(values[b] + tangents[t + 2]);
    points[5] = Track._clampFloat32(values[b + 1] + tangents[t + 3]);
    points[6] = values[b];
    points[7] = values[b + 1];
    var x = points[0], y = points[1];
    for (var i = 1; i < lengths.length; i++) {
      final t = i / (lengths.length - 1);
      final nx = _coordinate(t, 0), ny = _coordinate(t, 1);
      final dx = nx - x, dy = ny - y;
      final seg = math.sqrt(dx * dx + dy * dy);
      lengths[i] = Track._clampFloat32(
        lengths[i - 1] + (seg.isFinite ? seg : 0.0),
      );
      x = nx;
      y = ny;
    }
  }
  final Float32List points;
  final Float32List lengths;
  double _coordinate(double t, int axis) {
    final u = 1 - t;
    return Track._clampFloat32(
      u * u * u * points[axis] +
          3 * u * u * t * points[2 + axis] +
          3 * u * t * t * points[4 + axis] +
          t * t * t * points[6 + axis],
    );
  }

  void sample(double fraction, Float32List output) {
    if (fraction <= 0.0) {
      output[0] = points[0];
      output[1] = points[1];
      return;
    }
    if (fraction >= 1.0) {
      output[0] = points[6];
      output[1] = points[7];
      return;
    }
    final distance = lengths.last * fraction;
    var lo = 0, hi = lengths.length - 1;
    while (lo + 1 < hi) {
      final mid = (lo + hi) >> 1;
      if (lengths[mid] <= distance) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final span = lengths[hi] - lengths[lo];
    final t =
        (lo + (span == 0 ? 0.0 : (distance - lengths[lo]) / span)) /
        (lengths.length - 1);
    output[0] = _coordinate(t, 0);
    output[1] = _coordinate(t, 1);
  }
}
