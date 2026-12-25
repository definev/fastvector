part of '../renderer/raster_core.dart';

/// Local-space Offset Path modifier (`ty: 'op'`).
///
/// Positive [amount] expands closed contours outward (regardless of contour
/// winding direction or `d: 3`); negative [amount] shrinks inward. Open
/// contours are offset to the left of travel direction.
final class _OffsetPathGeometry extends _Geometry {
  _OffsetPathGeometry(this.input, this.amount, this.lineJoin, this.miterLimit);

  final _Geometry input;
  final Track amount;

  /// 1 = Miter, 2 = Round, 3 = Bevel.
  final int lineJoin;
  final Track miterLimit;

  @override
  bool get isStatic => input.isStatic && amount.isStatic && miterLimit.isStatic;

  double _pad(double frame) {
    final a = amount.scalar(frame).abs();
    if (a == 0.0) return 0.0;
    final ml = lineJoin == 1
        ? math.max(1.42, miterLimit.scalar(frame).clamp(1.0, 100.0))
        : 1.42;
    return a * ml + 1.0;
  }

  @override
  Rect2D computeBounds(double frame) {
    final b = input.computeBounds(frame);
    final p = _pad(frame);
    return p == 0.0 ? b : b.inflate(p);
  }

  @override
  bool computeBoundsInto(double frame, Float64List out4) {
    if (!input.computeBoundsInto(frame, out4)) return false;
    final p = _pad(frame);
    if (p != 0.0) {
      out4[0] -= p;
      out4[1] -= p;
      out4[2] += p;
      out4[3] += p;
    }
    return true;
  }

  final PolyPath _srcPoly = PolyPath();
  final PolyPath _outPoly = PolyPath();
  VectorPath? _ownPath;
  double _polyFrame = double.nan;

  bool _tryAnalyticalPrimitive(
    double frame,
    double amt,
    VectorPath? targetPath,
    PolyPath? targetPoly,
    double flatnessSq,
  ) {
    final src = input;
    if (src is! _Primitive) return false;
    final pos = src.position.at(frame);
    final size = src.size.at(frame);
    final cx = pos[0], cy = pos[1];
    final hw = size[0] * 0.5, hh = size[1] * 0.5;
    if (src.ellipse) {
      final nrx = hw + amt;
      final nry = hh + amt;
      if (nrx <= 0.0 || nry <= 0.0) return true;
      if (targetPath != null) {
        const k = 0.5522847498307936;
        final kw = nrx * k, kh = nry * k;
        targetPath
          ..moveTo(cx, cy - nry)
          ..cubicTo(cx + kw, cy - nry, cx + nrx, cy - kh, cx + nrx, cy)
          ..cubicTo(cx + nrx, cy + kh, cx + kw, cy + nry, cx, cy + nry)
          ..cubicTo(cx - kw, cy + nry, cx - nrx, cy + kh, cx - nrx, cy)
          ..cubicTo(cx - nrx, cy - kh, cx - kw, cy - nry, cx, cy - nry)
          ..close();
      } else if (targetPoly != null) {
        const k = 0.5522847498307936;
        final kw = nrx * k, kh = nry * k;
        targetPoly.beginContour(true);
        targetPoly.addVertex(cx, cy - nry);
        targetPoly.addCubic(
          cx,
          cy - nry,
          cx + kw,
          cy - nry,
          cx + nrx,
          cy - kh,
          cx + nrx,
          cy,
          flatnessSq,
        );
        targetPoly.addCubic(
          cx + nrx,
          cy,
          cx + nrx,
          cy + kh,
          cx + kw,
          cy + nry,
          cx,
          cy + nry,
          flatnessSq,
        );
        targetPoly.addCubic(
          cx,
          cy + nry,
          cx - kw,
          cy + nry,
          cx - nrx,
          cy + kh,
          cx - nrx,
          cy,
          flatnessSq,
        );
        targetPoly.addCubic(
          cx - nrx,
          cy,
          cx - nrx,
          cy - kh,
          cx - kw,
          cy - nry,
          cx,
          cy - nry,
          flatnessSq,
        );
        targetPoly.endContour();
      }
      return true;
    }
    // Rectangle fast paths: sharp miter or round expansion.
    final rawR = src.radius.scalar(frame);
    final r = rawR.clamp(0.0, math.min(hw, hh));
    if ((lineJoin == 1 && r <= 0.0) ||
        (lineJoin == 2 && amt > 0.0) ||
        (r > 0.0 && amt < 0.0 && r + amt > 0.0)) {
      final nhw = hw + amt;
      final nhh = hh + amt;
      if (nhw <= 0.0 || nhh <= 0.0) return true;
      final nr = (r > 0.0 || lineJoin == 2)
          ? (r + amt).clamp(0.0, math.min(nhw, nhh))
          : 0.0;
      if (targetPath != null) {
        final l = cx - nhw, t = cy - nhh, ri = cx + nhw, b = cy + nhh;
        if (nr <= 0.0) {
          targetPath.addRect(Rect2D.fromLTRB(l, t, ri, b));
        } else {
          const k = 0.5522847498307936;
          final kr = nr * k;
          targetPath
            ..moveTo(ri - nr, t)
            ..cubicTo(ri - nr + kr, t, ri, t + nr - kr, ri, t + nr)
            ..lineTo(ri, b - nr)
            ..cubicTo(ri, b - nr + kr, ri - nr + kr, b, ri - nr, b)
            ..lineTo(l + nr, b)
            ..cubicTo(l + nr - kr, b, l, b - nr + kr, l, b - nr)
            ..lineTo(l, t + nr)
            ..cubicTo(l, t + nr - kr, l + nr - kr, t, l + nr, t)
            ..close();
        }
      } else if (targetPoly != null) {
        final l = cx - nhw, t = cy - nhh, ri = cx + nhw, b = cy + nhh;
        targetPoly.beginContour(true);
        if (nr <= 0.0) {
          targetPoly.addVertex(ri, t);
          targetPoly.addVertex(ri, b);
          targetPoly.addVertex(l, b);
          targetPoly.addVertex(l, t);
        } else {
          const k = 0.5522847498307936;
          final kr = nr * k;
          targetPoly.addVertex(ri - nr, t);
          targetPoly.addCubic(
            ri - nr,
            t,
            ri - nr + kr,
            t,
            ri,
            t + nr - kr,
            ri,
            t + nr,
            flatnessSq,
          );
          targetPoly.addVertex(ri, b - nr);
          targetPoly.addCubic(
            ri,
            b - nr,
            ri,
            b - nr + kr,
            ri - nr + kr,
            b,
            ri - nr,
            b,
            flatnessSq,
          );
          targetPoly.addVertex(l + nr, b);
          targetPoly.addCubic(
            l + nr,
            b,
            l + nr - kr,
            b,
            l,
            b - nr + kr,
            l,
            b - nr,
            flatnessSq,
          );
          targetPoly.addVertex(l, t + nr);
          targetPoly.addCubic(
            l,
            t + nr,
            l,
            t + nr - kr,
            l + nr - kr,
            t,
            l + nr,
            t,
            flatnessSq,
          );
        }
        targetPoly.endContour();
      }
      return true;
    }
    return false;
  }

  PolyPath _ensureOffsetPoly(double frame, double flatnessSq) {
    if (_polyFrame == frame || (isStatic && !_polyFrame.isNaN)) {
      return _outPoly;
    }
    _polyFrame = frame;
    _outPoly.clear();
    final amt = amount.scalar(frame);
    if (amt == 0.0) {
      _flattenLeaf(input, frame, flatnessSq, _outPoly);
      return _outPoly;
    }
    if (_tryAnalyticalPrimitive(frame, amt, null, _outPoly, flatnessSq)) {
      return _outPoly;
    }
    _srcPoly.clear();
    _flattenLeaf(input, frame, math.min(flatnessSq, 0.08), _srcPoly);
    final ml = miterLimit.scalar(frame).clamp(1.0, 100.0);
    _offsetPolyPath(_srcPoly, amt, lineJoin, ml, _outPoly);
    return _outPoly;
  }

  static void _offsetPolyPath(
    PolyPath src,
    double amount,
    int lineJoin,
    double miterLimit,
    PolyPath dst,
  ) {
    final cCount = src.contourCount;
    final vx = src.vx;
    final vy = src.vy;
    final cStart = src.contourStart;
    final cEnd = src.contourEnd;
    final cClosed = src.contourClosed;

    for (var ci = 0; ci < cCount; ci++) {
      final start = cStart[ci];
      final end = cEnd[ci];
      final closed = cClosed[ci] != 0;
      var count = end - start;
      if (count < 2) continue;

      // Strip redundant closing duplicate vertex.
      if (closed &&
          count > 2 &&
          (vx[start] - vx[end - 1]).abs() < 1e-6 &&
          (vy[start] - vy[end - 1]).abs() < 1e-6) {
        count--;
      }
      if (closed && count < 3) continue;

      // Compute signed area (Y-down screen coords: area2 > 0 is CW, < 0 is CCW).
      // For CW (area2 > 0), left-normal of edge (dx, dy) is (dy, -dx) which
      // points OUTWARD; for CCW (area2 < 0), (-dy, dx) points OUTWARD.
      var normalSign = 1.0;
      if (closed) {
        var area2 = 0.0;
        for (var i = 0; i < count; i++) {
          final j = (i + 1) % count;
          area2 +=
              vx[start + i] * vy[start + j] - vx[start + j] * vy[start + i];
        }
        if (area2 < 0.0) normalSign = -1.0;
      }

      // Collect non-degenerate edges as (p0x, p0y, p1x, p1y, nx, ny).
      final edgeCountMax = closed ? count : count - 1;
      final eP0x = Float64List(edgeCountMax);
      final eP0y = Float64List(edgeCountMax);
      final eP1x = Float64List(edgeCountMax);
      final eP1y = Float64List(edgeCountMax);
      final eNx = Float64List(edgeCountMax);
      final eNy = Float64List(edgeCountMax);
      var en = 0;
      for (var i = 0; i < edgeCountMax; i++) {
        final a = start + i;
        final b = start + ((i + 1) % count);
        final dx = vx[b] - vx[a];
        final dy = vy[b] - vy[a];
        final len = math.sqrt(dx * dx + dy * dy);
        if (len < 1e-6) continue;
        final inv = normalSign / len;
        // Outward unit normal for positive amount.
        final nx = dy * inv;
        final ny = -dx * inv;
        eP0x[en] = vx[a];
        eP0y[en] = vy[a];
        eP1x[en] = vx[b];
        eP1y[en] = vy[b];
        eNx[en] = nx;
        eNy[en] = ny;
        en++;
      }
      if (en == 0) continue;

      final d = amount;
      dst.beginContour(closed);
      if (!closed) {
        dst.addVertex(eP0x[0] + eNx[0] * d, eP0y[0] + eNy[0] * d);
      }
      final cornerCount = closed ? en : en - 1;
      for (var i = 0; i < cornerCount; i++) {
        final prev = closed ? (i == 0 ? en - 1 : i - 1) : i;
        final next = closed ? i : i + 1;
        final n0x = eNx[prev], n0y = eNy[prev];
        final n1x = eNx[next], n1y = eNy[next];
        final cx = eP1x[prev], cy = eP1y[prev];
        final s0x = cx + n0x * d, s0y = cy + n0y * d;
        final s1x = cx + n1x * d, s1y = cy + n1y * d;

        final cross = n0x * n1y - n0y * n1x;
        final dot = (n0x * n1x + n0y * n1y).clamp(-1.0, 1.0);
        // Almost collinear: emit midpoint.
        if (cross.abs() < 1e-5 && dot > 0.0) {
          dst.addVertex((s0x + s1x) * 0.5, (s0y + s1y) * 0.5);
          continue;
        }
        // Outward convex corner when cross * normalSign * d > 0.
        final isOuter = (cross * normalSign * d) > 0.0;
        if (isOuter) {
          if (lineJoin == 1) {
            // Miter join: distance from corner = |d| / cos(theta/2)
            // cos(theta/2) = sqrt((1 + dot) / 2)
            final cosHalf = math.sqrt(math.max(0.0, (1.0 + dot) * 0.5));
            if (cosHalf > 1e-5 && (1.0 / cosHalf) <= miterLimit) {
              final bx = n0x + n1x;
              final by = n0y + n1y;
              final blen = math.sqrt(bx * bx + by * by);
              if (blen > 1e-6) {
                final mDist = d / cosHalf;
                dst.addVertex(
                  cx + (bx / blen) * mDist,
                  cy + (by / blen) * mDist,
                );
                continue;
              }
            }
            // Exceeds miter limit -> fall back to bevel.
            dst.addVertex(s0x, s0y);
            dst.addVertex(s1x, s1y);
          } else if (lineJoin == 2) {
            // Round join: arc from n0 to n1 around (cx, cy).
            var a0 = math.atan2(n0y * (d < 0 ? -1 : 1), n0x * (d < 0 ? -1 : 1));
            var a1 = math.atan2(n1y * (d < 0 ? -1 : 1), n1x * (d < 0 ? -1 : 1));
            var sweep = a1 - a0;
            if (sweep > math.pi) sweep -= 2 * math.pi;
            if (sweep < -math.pi) sweep += 2 * math.pi;
            final steps = math.max(2, (sweep.abs() / (math.pi / 12)).ceil());
            final rAbs = d.abs();
            for (var s = 0; s <= steps; s++) {
              final ang = a0 + sweep * (s / steps);
              dst.addVertex(
                cx + math.cos(ang) * rAbs,
                cy + math.sin(ang) * rAbs,
              );
            }
          } else {
            // Bevel join.
            dst.addVertex(s0x, s0y);
            dst.addVertex(s1x, s1y);
          }
        } else {
          // Inner concave corner: intersect the two offset lines (clamped).
          final denom = 1.0 + dot;
          if (denom > 1e-4) {
            final scale = d / denom;
            final ix = cx + (n0x + n1x) * scale;
            final iy = cy + (n0y + n1y) * scale;
            final distSq = (ix - cx) * (ix - cx) + (iy - cy) * (iy - cy);
            final maxDist = d.abs() * 4.0;
            if (distSq <= maxDist * maxDist) {
              dst.addVertex(ix, iy);
            } else {
              dst.addVertex(s0x, s0y);
              dst.addVertex(s1x, s1y);
            }
          } else {
            dst.addVertex(s0x, s0y);
            dst.addVertex(s1x, s1y);
          }
        }
      }
      if (!closed) {
        dst.addVertex(
          eP1x[en - 1] + eNx[en - 1] * d,
          eP1y[en - 1] + eNy[en - 1] * d,
        );
      }
      dst.endContour();
    }
  }

  @override
  VectorPath buildVectorPath(double frame, VectorPathFactory paths) {
    final amt = amount.scalar(frame);
    if (amt == 0.0) return input.vectorPath(frame, paths);
    final path = (_ownPath ??= paths.create())..reset();
    if (_tryAnalyticalPrimitive(frame, amt, path, null, 0.05)) {
      return path;
    }
    final poly = _ensureOffsetPoly(frame, 0.05);
    final vx = poly.vx;
    final vy = poly.vy;
    final cStart = poly.contourStart;
    final cEnd = poly.contourEnd;
    final cClosed = poly.contourClosed;
    for (var ci = 0; ci < poly.contourCount; ci++) {
      final s = cStart[ci], e = cEnd[ci];
      if (e - s < 2) continue;
      path.moveTo(vx[s], vy[s]);
      for (var i = s + 1; i < e; i++) {
        path.lineTo(vx[i], vy[i]);
      }
      if (cClosed[ci] != 0) path.close();
    }
    return path;
  }

  void flatten(double frame, double flatnessSq, PolyPath out) {
    final amt = amount.scalar(frame);
    if (amt == 0.0) {
      _flattenLeaf(input, frame, flatnessSq, out);
      return;
    }
    if (_tryAnalyticalPrimitive(frame, amt, null, out, flatnessSq)) {
      return;
    }
    final poly = _ensureOffsetPoly(frame, flatnessSq);
    final vx = poly.vx;
    final vy = poly.vy;
    final cStart = poly.contourStart;
    final cEnd = poly.contourEnd;
    final cClosed = poly.contourClosed;
    for (var ci = 0; ci < poly.contourCount; ci++) {
      final s = cStart[ci], e = cEnd[ci];
      if (e - s < 2) continue;
      out.beginContour(cClosed[ci] != 0);
      for (var i = s; i < e; i++) {
        out.addVertex(vx[i], vy[i]);
      }
      out.endContour();
    }
  }
}
