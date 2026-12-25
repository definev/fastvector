part of '../renderer/raster_core.dart';

/// Deterministic content key for a compiled composition across isolates/sessions/web.
String _computeCompositionContentKey(_Compiler c) {
  final seen = Map<_Compiler, (int, int, int, int)>.identity();
  final (h1, h2, h3, h4) = _ContentKeyHasher.hash(c, seen);
  String hex32(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
  return '${hex32(h1)}${hex32(h2)}${hex32(h3)}${hex32(h4)}';
}

final class _ContentKeyHasher {
  _ContentKeyHasher(this._seen, [Map<_Trim, (int, int, int, int)>? trimDigests])
    : _trimDigests = trimDigests ?? Map<_Trim, (int, int, int, int)>.identity();

  final Map<_Compiler, (int, int, int, int)> _seen;
  final Map<_Trim, (int, int, int, int)> _trimDigests;
  final ByteData _floatBuf = ByteData(8);
  int _h1 = 0x811C9DC5;
  int _h2 = 0x9E3779B9;
  int _h3 = 0x85EBCA6B;
  int _h4 = 0xC2B2AE35;

  static (int, int, int, int) hash(
    _Compiler c,
    Map<_Compiler, (int, int, int, int)> seen,
  ) {
    final cached = seen[c];
    if (cached != null) return cached;
    final hasher = _ContentKeyHasher(seen);
    hasher._mixCompiler(c);
    final digest = (hasher._h1, hasher._h2, hasher._h3, hasher._h4);
    seen[c] = digest;
    return digest;
  }

  static int _mul32(int a, int b) {
    // Native Dart and dart2wasm multiply integers modulo 2^64. The low 32 bits
    // are identical, including when the product overflows the signed range.
    // dart2js numbers cannot represent those products exactly.
    if (!_isJs &&
        !const bool.fromEnvironment('FASTLOTTIE_SPLIT_HASH_MULTIPLY')) {
      return (a * b) & 0xFFFFFFFF;
    }
    final lo = (a & 0xFFFF) * b;
    final hi = ((a >>> 16) * b) & 0xFFFF;
    return (lo + (hi << 16)) & 0xFFFFFFFF;
  }

  void _mixInt(int v) {
    final x = v & 0xFFFFFFFF;
    _h1 = _mul32(_h1 ^ x, 0x01000193);
    _h2 = _mul32((_h2 + x) & 0xFFFFFFFF, 0x85EBCA6B);
    _h2 ^= _h2 >>> 16;
    _h3 = _mul32(_h3 ^ x, 0xC2B2AE35);
    _h3 ^= _h3 >>> 13;
    _h4 = _mul32((_h4 + _h1 + x) & 0xFFFFFFFF, 0x27D4EB2F);
  }

  void _mixDouble(double d) {
    _floatBuf.setFloat64(0, d == 0.0 ? 0.0 : d, Endian.little);
    _mixInt(_floatBuf.getUint32(0, Endian.little));
    _mixInt(_floatBuf.getUint32(4, Endian.little));
  }

  void _mixTrack(Track t) {
    _mixInt(t.gamma ? 1 : 0);
    final cnst = t.constant;
    if (cnst != null) {
      _mixInt(0);
      _mixInt(cnst.length);
      _mixFloatRange(cnst, 0, cnst.length);
      return;
    }
    _mixInt(1);
    final data = t.keyframes!;
    _mixInt(data.count);
    final values = data.values;
    final vOff = data.valuesOffset;
    final controls = data.easing;
    final w = data.width;
    _mixInt(w);
    for (var key = 0; key < data.count; key++) {
      _mixDouble(data.timeAt(key));
      _mixInt(
        (data.isHold(key) ? 1 : 0) |
            (data.hasEnd(key) ? 2 : 0) |
            (data.hasTangents(key) ? 4 : 0) |
            ((data.flagsAt(key) & Keyframes.linearFlag) != 0 ? 8 : 0),
      );
      _mixFloatRange(values, vOff + key * data.stride, w);
      if (data.hasEnd(key)) {
        _mixFloatRange(values, vOff + data.endOffset(key), w);
      }
      final easeCount = data.easeCount(key);
      _mixInt(easeCount);
      final easeStart = data.easeOffset(key);
      for (var i = easeStart; i < easeStart + 4 * easeCount; i++) {
        _mixDouble(controls[i]);
      }
      if (data.hasTangents(key)) {
        _mixFloatRange(data.tangents!, data.tangentsOffset + key * 4, 4);
      }
    }
  }

  void _mixFloatRange(Float32List values, int start, int length) {
    final end = start + length;
    if (_isJs || const bool.fromEnvironment('FASTLOTTIE_SPLIT_HASH_MULTIPLY')) {
      final buf = _floatBuf;
      for (var i = start; i < end; i++) {
        final v = values[i];
        buf.setFloat32(0, v == 0.0 ? 0.0 : v, Endian.little);
        _mixInt(buf.getUint32(0, Endian.little));
      }
      return;
    }
    var h1 = _h1, h2 = _h2, h3 = _h3, h4 = _h4;
    if (Endian.host == Endian.little) {
      final words = Uint32List.sublistView(values, start, end);
      for (var i = 0; i < length; i++) {
        final bits = words[i];
        final x = bits == 0x80000000 ? 0 : bits;
        h1 = ((h1 ^ x) * 0x01000193) & 0xFFFFFFFF;
        h2 = (((h2 + x) & 0xFFFFFFFF) * 0x85EBCA6B) & 0xFFFFFFFF;
        h2 ^= h2 >>> 16;
        h3 = ((h3 ^ x) * 0xC2B2AE35) & 0xFFFFFFFF;
        h3 ^= h3 >>> 13;
        h4 = (((h4 + h1 + x) & 0xFFFFFFFF) * 0x27D4EB2F) & 0xFFFFFFFF;
      }
    } else {
      final buf = _floatBuf;
      for (var i = start; i < end; i++) {
        final v = values[i];
        buf.setFloat32(0, v == 0.0 ? 0.0 : v, Endian.little);
        final x = buf.getUint32(0, Endian.little);
        h1 = ((h1 ^ x) * 0x01000193) & 0xFFFFFFFF;
        h2 = (((h2 + x) & 0xFFFFFFFF) * 0x85EBCA6B) & 0xFFFFFFFF;
        h2 ^= h2 >>> 16;
        h3 = ((h3 ^ x) * 0xC2B2AE35) & 0xFFFFFFFF;
        h3 ^= h3 >>> 13;
        h4 = (((h4 + h1 + x) & 0xFFFFFFFF) * 0x27D4EB2F) & 0xFFFFFFFF;
      }
    }
    _h1 = h1;
    _h2 = h2;
    _h3 = h3;
    _h4 = h4;
  }

  void _mixTransform(_Transform t) {
    _mixTrack(t.anchor);
    _mixTrack(t.position);
    _mixTrack(t.scale);
    _mixTrack(t.rotation);
    _mixTrack(t.opacity);
    _mixInt(
      (t.x != null ? 1 : 0) |
          (t.y != null ? 2 : 0) |
          (t.skew != null ? 4 : 0) |
          (t.skewAxis != null ? 8 : 0) |
          (t.autoOrient ? 16 : 0),
    );
    if (t.x != null) _mixTrack(t.x!);
    if (t.y != null) _mixTrack(t.y!);
    if (t.skew != null) _mixTrack(t.skew!);
    if (t.skewAxis != null) _mixTrack(t.skewAxis!);
  }

  void _mixSource(_PathSource s) {
    if (s is _Shape) {
      _mixSource(s.content);
    } else if (s is _OffsetPathGeometry) {
      _mixInt(12);
      _mixInt(s.lineJoin);
      _mixTrack(s.amount);
      _mixTrack(s.miterLimit);
      _mixSource(s.input);
    } else if (s is _RoundedGeometry) {
      _mixInt(10);
      _mixTrack(s.radius);
      _mixSource(s.input);
    } else if (s is _BezierGeometry) {
      _mixInt(s.closed ? 1 : 2);
      _mixInt(s.reverse ? 1 : 0);
      _mixInt(s.closures.length);
      for (final cl in s.closures) {
        _mixInt((cl.$1 ? 1 : 0) | (cl.$2 ? 2 : 0));
      }
      _mixTrack(s.track);
    } else if (s is _Primitive) {
      _mixInt(s.ellipse ? 3 : 4);
      _mixInt(s.reverse ? 1 : 0);
      _mixTrack(s.position);
      _mixTrack(s.size);
      _mixTrack(s.radius);
    } else if (s is _PolyStarGeometry) {
      _mixInt(s.isStar ? 7 : 8);
      _mixInt(s.reverse ? 1 : 0);
      _mixTrack(s.points);
      _mixTrack(s.position);
      _mixTrack(s.rotation);
      _mixTrack(s.outerRadius);
      _mixTrack(s.outerRoundness);
      _mixInt(
        (s.innerRadius != null ? 1 : 0) | (s.innerRoundness != null ? 2 : 0),
      );
      if (s.innerRadius != null) _mixTrack(s.innerRadius!);
      if (s.innerRoundness != null) _mixTrack(s.innerRoundness!);
    } else if (s is _TrimPart) {
      _mixInt(5);
      _mixInt(s.index);
      _mixInt(s.trim.inputs.length);
      _mixInt(s.trim.individual ? 1 : 0);
      if (s.trim.individual) {
        // Mode 2 (sequential/individual) computes cut positions from the
        // cumulative length of all input paths in order.
        final (t1, t2, t3, t4) = _hashTrimInputs(s.trim);
        _mixInt(t1);
        _mixInt(t2);
        _mixInt(t3);
        _mixInt(t4);
      } else {
        final hasInput = s.index >= 0 && s.index < s.trim.inputs.length;
        _mixInt(hasInput ? 1 : 0);
        if (hasInput) {
          _mixSource(s.trim.inputs[s.index]);
        }
      }
      _mixTrack(s.trim.start);
      _mixTrack(s.trim.end);
      _mixTrack(s.trim.offset);
    } else if (s is _Group) {
      _mixInt(6);
      _mixTransform(s.transform);
      _mixInt(s.sources.length);
      for (final sub in s.sources) {
        _mixSource(sub);
      }
    } else if (s is _MergePathSource) {
      _mixInt(9);
      _mixInt(s.mode);
      if (s.mode != 1) {
        _mixInt(0x424f4f4d); // Polygon + coverage boolean revision.
      }
      _mixInt(s.sources.length);
      for (final sub in s.sources) {
        _mixSource(sub);
      }
    }
  }

  (int, int, int, int) _hashTrimInputs(_Trim trim) {
    final cached = _trimDigests[trim];
    if (cached != null) return cached;
    final sub = _ContentKeyHasher(_seen, _trimDigests);
    sub._mixInt(0x5452494d); // 'TRIM'
    sub._mixInt(trim.inputs.length);
    for (final input in trim.inputs) {
      sub._mixSource(input);
    }
    final digest = (sub._h1, sub._h2, sub._h3, sub._h4);
    _trimDigests[trim] = digest;
    return digest;
  }

  void _mixDraw(_Draw d) {
    if (d is _Group) {
      _mixInt(7);
      _mixTransform(d.transform);
      _mixInt(d.draws.length);
      for (final sub in d.draws) {
        _mixDraw(sub);
      }
    } else if (d is _RepeaterDraw) {
      _mixInt(11);
      _mixInt(d.mode);
      _mixTrack(d.copies);
      _mixTrack(d.offset);
      _mixTrack(d.startOpacity);
      _mixTrack(d.endOpacity);
      _mixTransform(d.step);
      _mixDraw(d.content);
    } else if (d is _Style) {
      _mixInt(8);
      _mixInt(
        (d.stroke ? 1 : 0) | (d.evenOdd ? 2 : 0) | (d.cap << 4) | (d.join << 8),
      );
      _mixDouble(d.miter);
      _mixTrack(d.color);
      _mixTrack(d.opacity);
      _mixTrack(d.width);
      _mixInt(d.sources.length);
      for (final s in d.sources) {
        _mixSource(s);
      }
      final g = d.gradient;
      final dash = d.dash;
      _mixInt((g != null ? 1 : 0) | (dash != null ? 2 : 0));
      if (g != null) {
        _mixInt(g.count);
        _mixInt(g.radial ? 1 : 0);
        _mixTrack(g.stops);
        _mixTrack(g.start);
        _mixTrack(g.end);
        _mixInt(g.hasFocalPoint ? 1 : 0);
        if (g.hasFocalPoint) {
          _mixInt(0x666f6361); // Radial focal point.
          _mixTrack(g.highlightLength!);
          _mixInt(g.highlightAngle == null ? 0 : 1);
          if (g.highlightAngle != null) _mixTrack(g.highlightAngle!);
        }
      }
      if (dash != null) {
        _mixTrack(dash.offset);
        _mixInt(dash.intervals.length);
        for (final iv in dash.intervals) {
          _mixTrack(iv);
        }
      }
    }
  }

  void _mixCompiler(_Compiler comp) {
    // Prefix-free AST digest + Float32 track digest revision (FLK4).
    _mixInt(0x464C4B34);
    _mixDouble(comp.width);
    _mixDouble(comp.height);
    _mixDouble(comp.start);
    _mixDouble(comp.end);
    _mixDouble(comp.fps);
    _mixInt(comp.layers.length);
    for (final l in comp.layers) {
      _mixDouble(l.ip);
      _mixDouble(l.op);
      _mixDouble(l.offset);
      _mixDouble(l.stretch);
      final masks = l.masks;
      final hasMasks = masks != null && masks.isNotEmpty;
      final g = l.group;
      final ch = l.child;
      final img = l.image;
      final fill = l.fillEffect;
      final shadow = l.innerShadow;
      final blur = l.blurEffect;
      final ds = l.dropShadow;
      _mixInt(
        (l.hidden ? 1 : 0) |
            (l.matteType << 1) |
            (l.blendMode << 4) |
            (l.usesSetMatte ? 1 << 9 : 0) |
            (l.timeRemap != null ? 1 << 10 : 0) |
            (l.parent != null ? 1 << 11 : 0) |
            (fill != null ? 1 << 12 : 0) |
            (shadow != null ? 1 << 13 : 0) |
            (hasMasks ? 1 << 14 : 0) |
            (g != null ? 1 << 15 : 0) |
            (ch != null ? 1 << 16 : 0) |
            (img != null ? 1 << 17 : 0) |
            (blur != null ? 1 << 18 : 0) |
            (ds != null ? 1 << 19 : 0),
      );
      if (l.blendMode != 0) _mixInt(0x424c454e); // Blend raster revision.
      if (l.timeRemap != null) {
        _mixInt(0x54524d50);
        _mixTrack(l.timeRemap!);
      }
      if (l.parent != null) {
        _mixInt(0x50524e54);
        _mixInt(l.parent!.index);
      }
      if (l.usesSetMatte) {
        _mixInt(0x534d4154);
        _mixInt(l.matte!.index);
      } else if (l.matte != null && l.matte!.index != l.index - 1) {
        _mixInt(0x4d415450);
        _mixInt(l.matte!.index);
      }
      if (fill != null) {
        _mixInt(0x46494c4c);
        _mixTrack(fill.color);
        _mixTrack(fill.opacity);
      }
      if (shadow != null) {
        _mixInt(0x53484457); // Inner Shadow.
        _mixDouble(shadow.dx);
        _mixDouble(shadow.dy);
        _mixInt(shadow.argb);
      }
      if (blur != null) {
        _mixInt(0x424c5552); // Gaussian Blur.
        _mixInt(blur.dimensions);
        _mixTrack(blur.blurriness);
      }
      if (ds != null) {
        _mixInt(0x44534844); // Drop Shadow.
        _mixInt((ds.isLayerStyle ? 1 : 0) | (ds.shadowOnly ? 2 : 0));
        _mixDouble(ds.opacityScale);
        _mixTrack(ds.color);
        _mixTrack(ds.opacity);
        _mixTrack(ds.angle);
        _mixTrack(ds.distance);
        _mixTrack(ds.softness);
      }
      _mixTransform(l.transform);
      if (hasMasks) {
        _mixInt(0x4d41534b);
        _mixInt(masks.length);
        for (final mask in masks) {
          _mixInt(mask.mode.codeUnitAt(0));
          final expand = mask.expand;
          _mixInt((mask.inverted ? 1 : 0) | (expand != null ? 2 : 0));
          _mixSource(mask.geometry);
          _mixTrack(mask.opacity);
          if (expand != null) _mixTrack(expand);
        }
      }
      if (g != null) _mixDraw(g);
      if (img != null) {
        _mixInt(0x494d4732); // Image layer (ty: 2).
        _mixDouble(img.width);
        _mixDouble(img.height);
        _mixInt(img.contentHash1);
        _mixInt(img.contentHash2);
      }
      if (ch != null) {
        final (c1, c2, c3, c4) = _ContentKeyHasher.hash(ch, _seen);
        _mixInt(c1);
        _mixInt(c2);
        _mixInt(c3);
        _mixInt(c4);
      }
    }
  }
}
