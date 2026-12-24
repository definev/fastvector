part of 'raster_core.dart';

void _appendSourceLocal(
  _PathSource src,
  double frame,
  double ma,
  double mb,
  double mc,
  double md,
  double mtx,
  double mty,
  double flatnessSq,
  PolyPath out,
  RasterWorkspace ws, [
  int trimDepth = 0,
  int groupDepth = 0,
]) {
  while (src is _Shape) {
    src = src.content;
  }
  if (src is _Group) {
    var ga = ma, gb = mb, gc = mc, gd = md, gtx = mtx, gty = mty;
    if (!src.transform.isSpatialIdentity) {
      final m = ws._groupMatrix(groupDepth);
      _composeAffine(src.transform, frame, ma, mb, mc, md, mtx, mty, m);
      ga = m[0];
      gb = m[1];
      gc = m[2];
      gd = m[3];
      gtx = m[4];
      gty = m[5];
    }
    for (var i = src.sourceCount - 1; i >= 0; i--) {
      _appendSourceLocal(
        src.sourceAt(i),
        frame,
        ga,
        gb,
        gc,
        gd,
        gtx,
        gty,
        flatnessSq,
        out,
        ws,
        trimDepth,
        groupDepth + 1,
      );
    }
    return;
  }
  if (src is _TrimPart) {
    final trimmed = _evalTrimPart(
      src.trim,
      src.index,
      frame,
      _localFlatnessSq(ma, mb, mc, md, flatnessSq),
      ws,
      trimDepth,
      groupDepth,
    );
    if (trimmed != null && trimmed.contourCount > 0) {
      out.appendTransformed(trimmed, ma, mb, mc, md, mtx, mty);
    }
    return;
  }

  if (src is _MergePathSource) {
    if (src.sources.isEmpty) return;
    if (src.mode == 1) {
      for (var i = 0; i < src.sources.length; i++) {
        _appendSourceLocal(
          src.sources[i],
          frame,
          ma,
          mb,
          mc,
          md,
          mtx,
          mty,
          flatnessSq,
          out,
          ws,
          trimDepth,
          groupDepth,
        );
      }
      return;
    }
    if (src.sources.length == 1) {
      if (src.mode == 3 || src.mode == 4) return;
      _appendSourceLocal(
        src.sources[0],
        frame,
        ma,
        mb,
        mc,
        md,
        mtx,
        mty,
        flatnessSq,
        out,
        ws,
        trimDepth,
        groupDepth,
      );
      return;
    }
    final PolyPath merged;
    if (src.isPathStatic) {
      merged = ws._staticMergePolyline(src, frame, trimDepth, groupDepth);
    } else {
      merged = ws._acquireMergeAccPoly(groupDepth);
      _appendMergeBoolean(
        src,
        frame,
        _localFlatnessSq(ma, mb, mc, md, flatnessSq),
        merged,
        ws,
        trimDepth,
        groupDepth,
      );
    }
    if (merged.contourCount > 0) {
      out.appendTransformed(merged, ma, mb, mc, md, mtx, mty);
    }
    return;
  }

  if (src.isPathStatic) {
    out.appendTransformed(
      ws._staticPolyline(src, frame),
      ma,
      mb,
      mc,
      md,
      mtx,
      mty,
    );
    return;
  }

  final isIdentity =
      ma == 1.0 &&
      mb == 0.0 &&
      mc == 0.0 &&
      md == 1.0 &&
      mtx == 0.0 &&
      mty == 0.0;
  if (isIdentity) {
    _flattenLeaf(src, frame, flatnessSq, out);
  } else {
    final local = ws._flattenLeafPoly..clear();
    _flattenLeaf(
      src,
      frame,
      _localFlatnessSq(ma, mb, mc, md, flatnessSq),
      local,
    );
    out.appendTransformed(local, ma, mb, mc, md, mtx, mty);
  }
}

double _localFlatnessSq(
  double a,
  double b,
  double c,
  double d,
  double flatnessSq,
) {
  final scaleSq = math.max(a * a + b * b, c * c + d * d);
  return scaleSq <= 1e-12 ? flatnessSq : flatnessSq / scaleSq;
}

void _flattenBezier(
  _BezierGeometry src,
  double frame,
  double flatnessSq,
  PolyPath out, {
  bool hasTransform = false,
  double ma = 1.0,
  double mb = 0.0,
  double mc = 0.0,
  double md = 1.0,
  double mtx = 0.0,
  double mty = 0.0,
}) {
  final pts = src.track.at(frame);
  final count = pts.length ~/ 6;
  if (count == 0) return;
  var closed = src.closed;
  var closingCurve = src.closed;
  if (src.closures.isNotEmpty) {
    if (frame <= src.track.keyframes!.firstTime) {
      closed = closingCurve = src.closures.first.$1;
    } else if (frame >= src.track.keyframes!.lastTime) {
      closed = closingCurve = src.closures.last.$1;
    } else {
      final (startClosed, endClosed) = src.closures[src.track.segmentIndex];
      closed = startClosed;
      closingCurve = startClosed && endClosed;
    }
  }
  flattenBezierContourScalar(
    pts,
    count,
    closed,
    closingCurve,
    src.reverse,
    flatnessSq,
    out,
    useNativeBezier: _useNativeBezier,
    hasTransform: hasTransform,
    ma: ma,
    mb: mb,
    mc: mc,
    md: md,
    mtx: mtx,
    mty: mty,
  );
}

void _appendMergeBoolean(
  _MergePathSource src,
  double frame,
  double flatnessSq,
  PolyPath out,
  RasterWorkspace ws,
  int trimDepth,
  int groupDepth,
) {
  out.clear();
  if (src.sources.isEmpty) return;
  _appendSourceLocal(
    src.sources[0],
    frame,
    1,
    0,
    0,
    1,
    0,
    0,
    flatnessSq,
    out,
    ws,
    trimDepth,
    groupDepth + 1,
  );
  if (src.sources.length == 1) {
    if (src.mode == 3 || src.mode == 4) out.clear();
    return;
  }

  final rhs = ws._acquireMergeCutPoly(groupDepth);
  final tmpOut = ws._acquireMergeOutPoly(groupDepth);
  final scratch = ws._polygonBooleanScratch;
  for (var i = 1; i < src.sources.length; i++) {
    if (out.contourCount == 0 && (src.mode == 3 || src.mode == 4)) {
      break;
    }
    rhs.clear();
    _appendSourceLocal(
      src.sources[i],
      frame,
      1,
      0,
      0,
      1,
      0,
      0,
      flatnessSq,
      rhs,
      ws,
      trimDepth,
      groupDepth + 1,
    );
    tmpOut.clear();
    final ok = booleanPolyPaths(out, rhs, src.mode, tmpOut, scratch);
    if (!ok) {
      if (src.mode == 2 || src.mode == 5) {
        out.appendTransformed(rhs, 1, 0, 0, 1, 0, 0);
      }
      continue;
    }
    out.clear();
    out.appendTransformed(tmpOut, 1, 0, 0, 1, 0, 0);
  }
}

// Keep the callbacks local to stars. Taking a tear-off of addVertex
// forces the Dart AOT compiler to box both coordinates at other call sites.
void _flattenStar(
  _PolyStarGeometry src,
  double frame,
  double flatnessSq,
  PolyPath out,
) {
  out.beginContour(true);
  void vertex(double x, double y) => out.addVertex(x, y);
  src._generatePolyStar(frame, vertex, vertex, (
    x1,
    y1,
    x2,
    y2,
    x3,
    y3,
    prevX,
    prevY,
  ) {
    out.addCubic(prevX, prevY, x1, y1, x2, y2, x3, y3, flatnessSq);
  }, out.endContour);
}

void _flattenLeaf(
  _PathSource src,
  double frame,
  double flatnessSq,
  PolyPath out,
) {
  if (src is _OffsetPathGeometry) {
    src.flatten(frame, flatnessSq, out);
    return;
  }
  if (src is _RoundedGeometry) {
    src.flatten(frame, flatnessSq, out);
    return;
  }
  if (src is _BezierGeometry) {
    _flattenBezier(src, frame, flatnessSq, out);
    return;
  }
  if (src is _PolyStarGeometry) {
    _flattenStar(src, frame, flatnessSq, out);
    return;
  }
  if (src is _Primitive) {
    final p = src.position.at(frame);
    final s = src.size.at(frame);
    final x = p[0], y = p[1], w = s[0] * 0.5, h = s[1] * 0.5;
    const k = .5522847498307936;
    if (src.ellipse) {
      final kw = w * k, kh = h * k;
      out.beginContour(true);
      out.addVertex(x, y - h);
      if (!src.reverse) {
        out.addCubic(
          x,
          y - h,
          x + kw,
          y - h,
          x + w,
          y - kh,
          x + w,
          y,
          flatnessSq,
        );
        out.addCubic(
          x + w,
          y,
          x + w,
          y + kh,
          x + kw,
          y + h,
          x,
          y + h,
          flatnessSq,
        );
        out.addCubic(
          x,
          y + h,
          x - kw,
          y + h,
          x - w,
          y + kh,
          x - w,
          y,
          flatnessSq,
        );
        out.addCubic(
          x - w,
          y,
          x - w,
          y - kh,
          x - kw,
          y - h,
          x,
          y - h,
          flatnessSq,
        );
      } else {
        out.addCubic(
          x,
          y - h,
          x - kw,
          y - h,
          x - w,
          y - kh,
          x - w,
          y,
          flatnessSq,
        );
        out.addCubic(
          x - w,
          y,
          x - w,
          y + kh,
          x - kw,
          y + h,
          x,
          y + h,
          flatnessSq,
        );
        out.addCubic(
          x,
          y + h,
          x + kw,
          y + h,
          x + w,
          y + kh,
          x + w,
          y,
          flatnessSq,
        );
        out.addCubic(
          x + w,
          y,
          x + w,
          y - kh,
          x + kw,
          y - h,
          x,
          y - h,
          flatnessSq,
        );
      }
      out.endContour();
      return;
    }
    final r = src.radius.scalar(frame).clamp(0.0, math.min(w.abs(), h.abs()));
    if (r <= 1e-4) {
      out.beginContour(true);
      out.addVertex(x + w, y - h);
      if (!src.reverse) {
        out.addVertex(x + w, y + h);
        out.addVertex(x - w, y + h);
        out.addVertex(x - w, y - h);
      } else {
        out.addVertex(x - w, y - h);
        out.addVertex(x - w, y + h);
        out.addVertex(x + w, y + h);
      }
      out.endContour();
      return;
    }
    final rk = r * k;
    out.beginContour(true);
    out.addVertex(x + w, y - h + r);
    if (!src.reverse) {
      out.addVertex(x + w, y + h - r);
      out.addCubic(
        x + w,
        y + h - r,
        x + w,
        y + h - r + rk,
        x + w - r + rk,
        y + h,
        x + w - r,
        y + h,
        flatnessSq,
      );
      out.addVertex(x - w + r, y + h);
      out.addCubic(
        x - w + r,
        y + h,
        x - w + r - rk,
        y + h,
        x - w,
        y + h - r + rk,
        x - w,
        y + h - r,
        flatnessSq,
      );
      out.addVertex(x - w, y - h + r);
      out.addCubic(
        x - w,
        y - h + r,
        x - w,
        y - h + r - rk,
        x - w + r - rk,
        y - h,
        x - w + r,
        y - h,
        flatnessSq,
      );
      out.addVertex(x + w - r, y - h);
      out.addCubic(
        x + w - r,
        y - h,
        x + w - r + rk,
        y - h,
        x + w,
        y - h + r - rk,
        x + w,
        y - h + r,
        flatnessSq,
      );
    } else {
      out.addCubic(
        x + w,
        y - h + r,
        x + w,
        y - h + r - rk,
        x + w - r + rk,
        y - h,
        x + w - r,
        y - h,
        flatnessSq,
      );
      out.addVertex(x - w + r, y - h);
      out.addCubic(
        x - w + r,
        y - h,
        x - w + r - rk,
        y - h,
        x - w,
        y - h + r - rk,
        x - w,
        y - h + r,
        flatnessSq,
      );
      out.addVertex(x - w, y + h - r);
      out.addCubic(
        x - w,
        y + h - r,
        x - w,
        y + h - r + rk,
        x - w + r - rk,
        y + h,
        x - w + r,
        y + h,
        flatnessSq,
      );
      out.addVertex(x + w - r, y + h);
      out.addCubic(
        x + w - r,
        y + h,
        x + w - r + rk,
        y + h,
        x + w,
        y + h - r + rk,
        x + w,
        y + h - r,
        flatnessSq,
      );
    }
    out.endContour();
  }
}

PolyPath? _evalTrimPart(
  _Trim trim,
  int index,
  double frame,
  double flatnessSq,
  RasterWorkspace ws,
  int trimDepth,
  int groupDepth,
) {
  final count = trim.inputs.length;
  if (index < 0 || index >= count) return null;
  final a = trim.start.scalar(frame).clamp(0.0, 100.0) / 100.0;
  final b = trim.end.scalar(frame).clamp(0.0, 100.0) / 100.0;
  final span = (b - a).abs();
  if (span < 1e-6) return null;

  final input = trim.inputs[index];
  final inputPoly = ws._acquireTrimPoly(trimDepth);
  _appendSourceLocal(
    input,
    frame,
    1,
    0,
    0,
    1,
    0,
    0,
    flatnessSq,
    inputPoly,
    ws,
    trimDepth + 1,
    groupDepth,
  );
  if (span >= 1.0 - 1e-6) return inputPoly;

  final from = (math.min(a, b) + trim.offset.scalar(frame) / 360.0) % 1.0;
  final to = from + span;

  final double length;
  final double effOrigin;
  if (!trim.individual) {
    // Simultaneous mode trims each input independently by its own length.
    length = _measureSourceLength(
      input,
      frame,
      flatnessSq,
      ws,
      inputPoly,
      trimDepth + 1,
      groupDepth,
    );
    effOrigin = 0.0;
  } else {
    // Sequential mode caches cumulative input lengths for the current trim/frame.
    var prefix = ws._getCachedTrimPrefix(trimDepth, trim, frame, flatnessSq);
    if (prefix == null) {
      prefix = ws._acquireTrimLengths(trimDepth, count + 1);
      var total = 0.0;
      prefix[0] = 0.0;
      for (var i = 0; i < count; i++) {
        total += _measureSourceLength(
          trim.inputs[i],
          frame,
          flatnessSq,
          ws,
          i == index ? inputPoly : null,
          trimDepth + 1,
          groupDepth,
        );
        prefix[i + 1] = total;
      }
      ws._putCachedTrimPrefix(trimDepth, trim, frame, flatnessSq);
    }
    length = prefix[count];
    effOrigin = prefix[index];
  }

  final out = ws._acquireTrimOut(trimDepth);
  extractTrimPoly(
    inputPoly,
    from * length - effOrigin,
    math.min(to, 1.0) * length - effOrigin,
    out,
    ws._cumLengths,
  );
  if (to > 1.0) {
    extractTrimPoly(
      inputPoly,
      -effOrigin,
      (to - 1.0) * length - effOrigin,
      out,
      ws._cumLengths,
    );
  }
  return out;
}

double _hypot(double dx, double dy) => math.sqrt(dx * dx + dy * dy);

double _measureSourceLength(
  _PathSource src,
  double frame,
  double flatnessSq,
  RasterWorkspace ws,
  PolyPath? alreadyFlattened,
  int trimDepth,
  int groupDepth,
) {
  if (src.isPathStatic) {
    final cached = ws._getStaticTrimMetric(src);
    if (cached != null) return cached;
  }
  late final PolyPath poly;
  if (alreadyFlattened != null) {
    poly = alreadyFlattened;
  } else {
    poly = ws._acquireMeasurePoly(trimDepth);
    _appendSourceLocal(
      src,
      frame,
      1,
      0,
      0,
      1,
      0,
      0,
      flatnessSq,
      poly,
      ws,
      trimDepth,
      groupDepth,
    );
  }
  var total = 0.0;
  for (var k = 0; k < poly.contourCount; k++) {
    final s = poly.contourStart[k], e = poly.contourEnd[k];
    if (e - s < 2) continue;
    for (var i = s + 1; i < e; i++) {
      total += _hypot(poly.vx[i] - poly.vx[i - 1], poly.vy[i] - poly.vy[i - 1]);
    }
    if (poly.contourClosed[k] == 1) {
      total += _hypot(poly.vx[s] - poly.vx[e - 1], poly.vy[s] - poly.vy[e - 1]);
    }
  }
  if (src.isPathStatic) {
    ws._putStaticTrimMetric(src, total);
  }
  return total;
}

void _applyDash(
  PolyPath src,
  _Dash dash,
  double frame,
  PolyPath dst,
  Float64Scratch cumScratch,
) {
  final count = dash.intervals.length;
  final values = dash._values;
  var cycle = 0.0;
  for (var i = 0; i < count; i++) {
    final value = math.max(
      i.isEven ? 0.01 : .1,
      dash.intervals[i].scalar(frame),
    );
    values[i] = value;
    cycle += value;
  }
  if (cycle <= 0) return;
  dashPolyPath(src, values, cycle, dash.offset.scalar(frame), dst, cumScratch);
}
