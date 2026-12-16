import 'dart:math' as math;
import 'dart:typed_data';

import '../platform/geometry_kernel_stub.dart'
    if (dart.library.ffi) '../platform/geometry_kernel_io.dart';
import 'raster_geometry.dart';

/// Appends evaluated cubic geometry from `[x, y, inX, inY, outX, outY]` tuples.
@pragma('vm:prefer-inline')
void flattenBezierContour(
  Float32List pts,
  int count,
  bool closed,
  bool closingCurve,
  bool reverse,
  double flatnessSq,
  PolyPath out, {
  required bool useNativeBezier,
  (double, double, double, double, double, double)? transform,
}) {
  if (count == 0) return;
  out.beginContour(closed);
  if (useNativeBezier && !reverse) {
    final start = out.vertexCount;
    while (true) {
      final countAfter = flattenBezierNative(
        pts,
        count,
        closingCurve,
        out.vx,
        out.vy,
        start,
        flatnessSq,
        transform,
      );
      if (countAfter >= 0) {
        out.vertexCount = countAfter;
        out.endContour();
        return;
      }
      if (countAfter != -1 || out.vx.length - start >= 8192) break;
      out.ensureVertexCapacity(out.vx.length + 1);
    }
  }
  final limit = closingCurve ? count : count - 1;
  if (!reverse) {
    if (transform != null) {
      final (ma, mb, mc, md, mtx, mty) = transform;
      var lx = pts[0], ly = pts[1];
      out.addVertex(ma * lx + mc * ly + mtx, mb * lx + md * ly + mty);
      for (var step = 1; step <= limit; step++) {
        final p = (step - 1) * 6;
        final c = (step == count ? 0 : step) * 6;
        final ox = pts[p + 4], oy = pts[p + 5];
        final ix = pts[c + 2], iy = pts[c + 3];
        final nx = pts[c], ny = pts[c + 1];
        if (ox.abs() <= 1e-4 &&
            oy.abs() <= 1e-4 &&
            ix.abs() <= 1e-4 &&
            iy.abs() <= 1e-4) {
          out.addVertex(ma * nx + mc * ny + mtx, mb * nx + md * ny + mty);
        } else {
          final x1 = pts[p] + ox, y1 = pts[p + 1] + oy;
          final x2 = nx + ix, y2 = ny + iy;
          out.addCubic(
            ma * lx + mc * ly + mtx,
            mb * lx + md * ly + mty,
            ma * x1 + mc * y1 + mtx,
            mb * x1 + md * y1 + mty,
            ma * x2 + mc * y2 + mtx,
            mb * x2 + md * y2 + mty,
            ma * nx + mc * ny + mtx,
            mb * nx + md * ny + mty,
            flatnessSq,
          );
        }
        lx = nx;
        ly = ny;
      }
    } else {
      var lx = pts[0], ly = pts[1];
      out.addVertex(lx, ly);
      for (var step = 1; step <= limit; step++) {
        final p = (step - 1) * 6;
        final c = (step == count ? 0 : step) * 6;
        final ox = pts[p + 4], oy = pts[p + 5];
        final ix = pts[c + 2], iy = pts[c + 3];
        final nx = pts[c], ny = pts[c + 1];
        if (ox.abs() <= 1e-4 &&
            oy.abs() <= 1e-4 &&
            ix.abs() <= 1e-4 &&
            iy.abs() <= 1e-4) {
          out.addVertex(nx, ny);
        } else {
          out.addCubic(
            lx,
            ly,
            pts[p] + ox,
            pts[p + 1] + oy,
            nx + ix,
            ny + iy,
            nx,
            ny,
            flatnessSq,
          );
        }
        lx = nx;
        ly = ny;
      }
    }
  } else if (transform != null) {
    final (ma, mb, mc, md, mtx, mty) = transform;
    final startIdx = closingCurve ? 0 : count - 1;
    var lx = pts[startIdx * 6], ly = pts[startIdx * 6 + 1];
    out.addVertex(ma * lx + mc * ly + mtx, mb * lx + md * ly + mty);
    for (var step = 1; step <= limit; step++) {
      final int pIdx, cIdx;
      if (closingCurve) {
        pIdx = (count - step + 1) % count;
        cIdx = (count - step) % count;
      } else {
        pIdx = count - step;
        cIdx = count - step - 1;
      }
      final p = pIdx * 6;
      final c = cIdx * 6;
      final ox = pts[p + 2], oy = pts[p + 3];
      final ix = pts[c + 4], iy = pts[c + 5];
      final nx = pts[c], ny = pts[c + 1];
      if (ox.abs() <= 1e-4 &&
          oy.abs() <= 1e-4 &&
          ix.abs() <= 1e-4 &&
          iy.abs() <= 1e-4) {
        out.addVertex(ma * nx + mc * ny + mtx, mb * nx + md * ny + mty);
      } else {
        final x1 = pts[p] + ox, y1 = pts[p + 1] + oy;
        final x2 = nx + ix, y2 = ny + iy;
        out.addCubic(
          ma * lx + mc * ly + mtx,
          mb * lx + md * ly + mty,
          ma * x1 + mc * y1 + mtx,
          mb * x1 + md * y1 + mty,
          ma * x2 + mc * y2 + mtx,
          mb * x2 + md * y2 + mty,
          ma * nx + mc * ny + mtx,
          mb * nx + md * ny + mty,
          flatnessSq,
        );
      }
      lx = nx;
      ly = ny;
    }
  } else {
    final startIdx = closingCurve ? 0 : count - 1;
    var lx = pts[startIdx * 6], ly = pts[startIdx * 6 + 1];
    out.addVertex(lx, ly);
    for (var step = 1; step <= limit; step++) {
      final int pIdx, cIdx;
      if (closingCurve) {
        pIdx = (count - step + 1) % count;
        cIdx = (count - step) % count;
      } else {
        pIdx = count - step;
        cIdx = count - step - 1;
      }
      final p = pIdx * 6;
      final c = cIdx * 6;
      final ox = pts[p + 2], oy = pts[p + 3];
      final ix = pts[c + 4], iy = pts[c + 5];
      final nx = pts[c], ny = pts[c + 1];
      if (ox.abs() <= 1e-4 &&
          oy.abs() <= 1e-4 &&
          ix.abs() <= 1e-4 &&
          iy.abs() <= 1e-4) {
        out.addVertex(nx, ny);
      } else {
        out.addCubic(
          lx,
          ly,
          pts[p] + ox,
          pts[p + 1] + oy,
          nx + ix,
          ny + iy,
          nx,
          ny,
          flatnessSq,
        );
      }
      lx = nx;
      ly = ny;
    }
  }
  out.endContour();
}

double _hypot(double dx, double dy) => math.sqrt(dx * dx + dy * dy);

void extractTrimPoly(
  PolyPath src,
  double fromDist,
  double toDist,
  PolyPath out,
  Float64Scratch cumScratch,
) {
  var pos = 0.0;
  for (var k = 0; k < src.contourCount; k++) {
    final start = src.contourStart[k];
    final end = src.contourEnd[k];
    final count = end - start;
    if (count < 2) continue;
    final closed = src.contourClosed[k] == 1;
    final segCount = closed ? count : count - 1;
    final cum = cumScratch.ensure(segCount + 1);
    cum[0] = 0.0;
    for (var s = 0; s < segCount; s++) {
      final i0 = start + s;
      final i1 = start + ((s + 1) % count);
      cum[s + 1] =
          cum[s] + _hypot(src.vx[i1] - src.vx[i0], src.vy[i1] - src.vy[i0]);
    }
    final mLen = cum[segCount];
    final a = math.max(0.0, fromDist - pos);
    final b = math.min(mLen, toDist - pos);
    if (b > a + 1e-7) {
      if (closed && a <= 1e-7 && b >= mLen - 1e-7) {
        out.beginContour(true);
        for (var i = start; i < end; i++) {
          out.addVertex(src.vx[i], src.vy[i]);
        }
        out.endContour();
      } else {
        _extractSubsegment(src, start, count, closed, cum, segCount, a, b, out);
      }
    }
    pos += mLen;
    if (pos >= toDist) break;
  }
}

void _extractSubsegment(
  PolyPath src,
  int start,
  int count,
  bool closed,
  Float64List cum,
  int segCount,
  double d0,
  double d1,
  PolyPath out,
) {
  // Binary search start segment.
  var lo = 0, hi = segCount - 1;
  while (lo < hi) {
    final mid = (lo + hi) >> 1;
    if (cum[mid + 1] <= d0) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  out.beginContour(false);
  var s = lo;
  // Emit start point.
  final i0 = start + s;
  final i1 = start + ((s + 1) % count);
  final segLen0 = cum[s + 1] - cum[s];
  final t0 = segLen0 <= 1e-12 ? 0.0 : ((d0 - cum[s]) / segLen0).clamp(0.0, 1.0);
  out.addVertex(
    src.vx[i0] + (src.vx[i1] - src.vx[i0]) * t0,
    src.vy[i0] + (src.vy[i1] - src.vy[i0]) * t0,
  );
  // Emit interior vertices and final point.
  while (s < segCount) {
    final endD = cum[s + 1];
    final p0 = start + s;
    final p1 = start + ((s + 1) % count);
    if (d1 <= endD + 1e-9) {
      final sl = endD - cum[s];
      final t1 = sl <= 1e-12 ? 0.0 : ((d1 - cum[s]) / sl).clamp(0.0, 1.0);
      out.addVertex(
        src.vx[p0] + (src.vx[p1] - src.vx[p0]) * t1,
        src.vy[p0] + (src.vy[p1] - src.vy[p0]) * t1,
      );
      break;
    }
    out.addVertex(src.vx[p1], src.vy[p1]);
    s++;
  }
  out.endContour();
}

/// Applies evaluated positive dash and gap lengths to each contour.
void dashPolyPath(
  PolyPath src,
  Float64List values,
  double cycle,
  double offset,
  PolyPath dst,
  Float64Scratch cumScratch,
) {
  final count = values.length;
  if (count == 0 || !cycle.isFinite || cycle <= 0 || !offset.isFinite) return;
  final phase = offset % cycle;
  var first = 0;
  var consumed = phase;
  while (consumed >= values[first] && first < count - 1) {
    consumed -= values[first++];
  }

  for (var k = 0; k < src.contourCount; k++) {
    final start = src.contourStart[k];
    final end = src.contourEnd[k];
    final ptsCount = end - start;
    if (ptsCount < 2) continue;
    final closed = src.contourClosed[k] == 1;
    final segCount = closed ? ptsCount : ptsCount - 1;
    final cum = cumScratch.ensure(segCount + 1);
    cum[0] = 0.0;
    for (var s = 0; s < segCount; s++) {
      final i0 = start + s;
      final i1 = start + ((s + 1) % ptsCount);
      cum[s + 1] =
          cum[s] + _hypot(src.vx[i1] - src.vx[i0], src.vy[i1] - src.vy[i0]);
    }
    final mLen = cum[segCount];
    if (mLen <= 1e-7) continue;
    if (mLen + cycle <= mLen) continue;

    var index = first;
    var distance = 0.0;
    var remaining = values[first] - consumed;
    if (remaining < 0.0) remaining = 0.0;
    var stalled = 0;
    while (distance < mLen - 1e-7) {
      final segEnd = math.min(mLen, distance + remaining);
      if (index.isEven && segEnd > distance + 1e-7) {
        _extractSubsegment(
          src,
          start,
          ptsCount,
          closed,
          cum,
          segCount,
          distance,
          segEnd,
          dst,
        );
      }
      if (segEnd <= distance) {
        if (++stalled >= count) break;
      } else {
        stalled = 0;
        distance = segEnd;
      }
      index = (index + 1) % count;
      remaining = values[index];
      if (!remaining.isFinite || remaining < 0.0) remaining = 0.0;
    }
  }
}

/// One growable SoA scratch set per worker. Contours are expanded sequentially,
/// so neither point buffers nor tangent buffers need to survive the call.
final class StrokeScratch {
  StrokeScratch([this.nativeStroke = false]);

  final bool nativeStroke;
  final Float64Scratch x = Float64Scratch();
  final Float64Scratch y = Float64Scratch();
  final Float64Scratch tx = Float64Scratch();
  final Float64Scratch ty = Float64Scratch();
  Float64Scratch? _native;

  void trimIfOversized() {
    x.trimIfOversized();
    y.trimIfOversized();
    tx.trimIfOversized();
    ty.trimIfOversized();
    _native?.trimIfOversized();
  }

  bool expandNative(
    PolyPath src,
    double hw,
    int cap,
    int join,
    double miter,
    double flatness,
    PolyPath dst,
  ) {
    // Native builds into empty scratch; it only publishes counts on success.
    if (!dst.isEmpty ||
        src.vertexCount == 0 ||
        src.vertexCount > nativeStrokePointLimit ||
        src.contourCount == 0 ||
        src.contourCount > nativeStrokeContourLimit) {
      return false;
    }
    final scratch = (_native ??= Float64Scratch()).ensure(src.vertexCount * 4);
    dst.ensureContourCapacity(src.contourCount * 2);
    while (true) {
      final result = expandStrokeNative(
        src.vx,
        src.vy,
        src.vertexCount,
        src.contourStart,
        src.contourEnd,
        src.contourClosed,
        src.contourCount,
        hw,
        cap,
        join,
        miter,
        flatness,
        scratch,
        dst.vx,
        dst.vy,
        dst.contourStart,
        dst.contourEnd,
      );
      if (result >= 0) {
        dst.vertexCount = result & 0xffffffff;
        dst.contourCount = result >>> 32;
        dst.contourClosed.fillRange(0, dst.contourCount, 1);
        return true;
      }
      if (result != -1 || dst.vx.length >= nativeStrokeOutputLimit) {
        return false;
      }
      dst.ensureVertexCapacity(dst.vx.length + 1);
    }
  }
}

// Trigonometry-free recursive unit-normal bisection for round joins and caps.
// Bisects the arc from unit normal (nx0, ny0) to (nx1, ny1) (< 180 degrees)
// around (cx, cy) with radius hw without calling atan2, acos, cos, or sin.
void _strokeNormalArc(
  PolyPath dst,
  double hw,
  double sagittaTol,
  double cx,
  double cy,
  double nx0,
  double ny0,
  double nx1,
  double ny1,
  int depth,
) {
  var mx = nx0 + nx1;
  var my = ny0 + ny1;
  final lenSq = mx * mx + my * my;
  if (lenSq > 1e-12 && depth < 5) {
    final invLen = 1.0 / math.sqrt(lenSq);
    mx *= invLen;
    my *= invLen;
    final sagitta = hw * (1.0 - (nx0 * mx + ny0 * my));
    if (sagitta > sagittaTol) {
      _strokeNormalArc(
        dst,
        hw,
        sagittaTol,
        cx,
        cy,
        nx0,
        ny0,
        mx,
        my,
        depth + 1,
      );
      dst.addVertex(cx + hw * mx, cy + hw * my);
      _strokeNormalArc(
        dst,
        hw,
        sagittaTol,
        cx,
        cy,
        mx,
        my,
        nx1,
        ny1,
        depth + 1,
      );
      return;
    }
  }
  if (depth == 0) {
    dst.addVertex(cx + hw * nx1, cy + hw * ny1);
  }
}

void _strokeEmitNormalArc(
  PolyPath dst,
  double hw,
  double sagittaTol,
  double cx,
  double cy,
  double nx0,
  double ny0,
  double nx1,
  double ny1,
) {
  _strokeNormalArc(dst, hw, sagittaTol, cx, cy, nx0, ny0, nx1, ny1, 0);
  dst.addVertex(cx + hw * nx1, cy + hw * ny1);
}

void _strokeAddJoin(
  PolyPath dst,
  Float64List tx,
  Float64List ty,
  double hw,
  double miterSq,
  double sagittaTol,
  int join,
  int s0,
  int s1,
  double vx,
  double vy,
  bool reversed,
) {
  final sign = reversed ? -1.0 : 1.0;
  final u0x = tx[s0] * sign, u0y = ty[s0] * sign;
  final u1x = tx[s1] * sign, u1y = ty[s1] * sign;
  // Right-hand normal of (ux, uy) in Y-down coordinates: (-uy, ux) = N * sign.
  final n0x = -u0y, n0y = u0x;
  final n1x = -u1y, n1y = u1x;
  final dot = u0x * u1x + u0y * u1y;
  final cross = u0x * u1y - u0y * u1x;

  final oaX = vx + hw * n0x, oaY = vy + hw * n0y;
  final obX = vx + hw * n1x, obY = vy + hw * n1y;

  if (cross.abs() < 1e-4 && dot > 0) {
    dst.addVertex((oaX + obX) * 0.5, (oaY + obY) * 0.5);
    return;
  }

  // Outer bend on the right-hand side occurs when turning counter-clockwise
  // (cross < 0) or on a 180-degree fold-back (|cross| < 1e-4, dot < -0.999).
  if (cross >= 0 && !(cross < 1e-4 && dot < -0.999)) {
    // Inner crease: route cleanly through joint center so NonZero fill has zero notch.
    dst.addVertex(oaX, oaY);
    dst.addVertex(vx, vy);
    dst.addVertex(obX, obY);
    return;
  }

  if (join == 1 && (1.0 + dot) > 1e-6 && 2.0 <= miterSq * (1.0 + dot)) {
    final scale = hw / (1.0 + dot);
    dst.addVertex(vx + (n0x + n1x) * scale, vy + (n0y + n1y) * scale);
  } else if (join == 2) {
    dst.addVertex(oaX, oaY);
    if (dot < -0.999) {
      // Near-180 degree U-turn: split into two 90-degree normal arcs via tangent u0.
      _strokeEmitNormalArc(dst, hw, sagittaTol, vx, vy, n0x, n0y, u0x, u0y);
      _strokeEmitNormalArc(dst, hw, sagittaTol, vx, vy, u0x, u0y, n1x, n1y);
    } else {
      _strokeEmitNormalArc(dst, hw, sagittaTol, vx, vy, n0x, n0y, n1x, n1y);
    }
  } else {
    dst.addVertex(oaX, oaY);
    dst.addVertex(obX, obY);
  }
}

void expandStroke(
  PolyPath src,
  double hw,
  int cap,
  int join,
  double miterLimit,
  double flatness,
  PolyPath dst,
  StrokeScratch scratch,
) {
  if (hw <= 0) return;
  if (scratch.nativeStroke &&
      scratch.expandNative(src, hw, cap, join, miterLimit, flatness, dst)) {
    return;
  }
  final miterSq = miterLimit * miterLimit;
  final sagittaTol = math.max(0.12, flatness * 0.5);

  for (var k = 0; k < src.contourCount; k++) {
    final start = src.contourStart[k];
    final end = src.contourEnd[k];
    final nPts = end - start;
    if (nPts <= 0) continue;
    final closed = src.contourClosed[k] == 1;

    // Compact adjacent duplicate vertices into reusable typed columns.
    final ptsX = scratch.x.ensure(nPts);
    final ptsY = scratch.y.ensure(nPts);
    var n = 0;
    for (var i = start; i < end; i++) {
      final px = src.vx[i], py = src.vy[i];
      if (n == 0 ||
          (px - ptsX[n - 1]).abs() + (py - ptsY[n - 1]).abs() >= 1e-6) {
        ptsX[n] = px;
        ptsY[n++] = py;
      }
    }
    if (closed &&
        n > 1 &&
        (ptsX[0] - ptsX[n - 1]).abs() + (ptsY[0] - ptsY[n - 1]).abs() < 1e-6) {
      n--;
    }
    if (n == 0) continue;
    if (n == 1) {
      final cx = ptsX[0], cy = ptsY[0];
      if (cap == 2) {
        // Round dot via 4 quadrant normal-bisection arcs (zero trig calls).
        dst.beginContour(true);
        dst.addVertex(cx + hw, cy);
        _strokeEmitNormalArc(dst, hw, sagittaTol, cx, cy, 1.0, 0.0, 0.0, 1.0);
        _strokeEmitNormalArc(dst, hw, sagittaTol, cx, cy, 0.0, 1.0, -1.0, 0.0);
        _strokeEmitNormalArc(dst, hw, sagittaTol, cx, cy, -1.0, 0.0, 0.0, -1.0);
        _strokeEmitNormalArc(dst, hw, sagittaTol, cx, cy, 0.0, -1.0, 1.0, 0.0);
        dst.endContour();
      } else if (cap == 3) {
        dst.beginContour(true);
        dst.addVertex(cx - hw, cy - hw);
        dst.addVertex(cx + hw, cy - hw);
        dst.addVertex(cx + hw, cy + hw);
        dst.addVertex(cx - hw, cy + hw);
        dst.endContour();
      }
      continue;
    }

    final segCount = closed ? n : n - 1;
    final tx = scratch.tx.ensure(segCount);
    final ty = scratch.ty.ensure(segCount);
    for (var s = 0; s < segCount; s++) {
      final sNext = s + 1 == n ? 0 : s + 1;
      final dx = ptsX[sNext] - ptsX[s];
      final dy = ptsY[sNext] - ptsY[s];
      final len = _hypot(dx, dy);
      if (len > 1e-9) {
        final utx = dx / len, uty = dy / len;
        tx[s] = utx;
        ty[s] = uty;
      } else {
        tx[s] = 0;
        ty[s] = 0;
      }
    }

    if (closed) {
      // Closed contour: outer (+N forward) + inner (-N reversed) contours.
      dst.beginContour(true);
      for (var v = 0; v < n; v++) {
        final prevSeg = v == 0 ? segCount - 1 : v - 1;
        _strokeAddJoin(
          dst,
          tx,
          ty,
          hw,
          miterSq,
          sagittaTol,
          join,
          prevSeg,
          v,
          ptsX[v],
          ptsY[v],
          false,
        );
      }
      dst.endContour();

      dst.beginContour(true);
      for (var v = n - 1; v >= 0; v--) {
        final nextSeg = v == 0 ? segCount - 1 : v - 1;
        _strokeAddJoin(
          dst,
          tx,
          ty,
          hw,
          miterSq,
          sagittaTol,
          join,
          v,
          nextSeg,
          ptsX[v],
          ptsY[v],
          true,
        );
      }
      dst.endContour();
    } else {
      // Open contour: +N forward side -> end cap -> -N reverse side -> start cap.
      dst.beginContour(true);
      // Start point on +N side.
      final s0x = ptsX[0] + hw * (-ty[0]), s0y = ptsY[0] + hw * tx[0];
      if (cap == 3) {
        dst.addVertex(s0x - hw * tx[0], s0y - hw * ty[0]);
      } else {
        dst.addVertex(s0x, s0y);
      }
      // Interior joins forward.
      for (var v = 1; v < n - 1; v++) {
        _strokeAddJoin(
          dst,
          tx,
          ty,
          hw,
          miterSq,
          sagittaTol,
          join,
          v - 1,
          v,
          ptsX[v],
          ptsY[v],
          false,
        );
      }
      // End cap at vertex n-1.
      final lastS = segCount - 1;
      final ex = ptsX[n - 1], ey = ptsY[n - 1];
      final utxLast = tx[lastS], utyLast = ty[lastS];
      final ePlusX = ex + hw * (-utyLast), ePlusY = ey + hw * utxLast;
      final eMinusX = ex - hw * (-utyLast), eMinusY = ey - hw * utxLast;
      if (cap == 3) {
        dst.addVertex(ePlusX + hw * utxLast, ePlusY + hw * utyLast);
        dst.addVertex(eMinusX + hw * utxLast, eMinusY + hw * utyLast);
      } else if (cap == 2) {
        dst.addVertex(ePlusX, ePlusY);
        // Round semicircle via two quarter-turn normal bisections through tip.
        _strokeEmitNormalArc(
          dst,
          hw,
          sagittaTol,
          ex,
          ey,
          -utyLast,
          utxLast,
          utxLast,
          utyLast,
        );
        _strokeEmitNormalArc(
          dst,
          hw,
          sagittaTol,
          ex,
          ey,
          utxLast,
          utyLast,
          utyLast,
          -utxLast,
        );
      } else {
        dst.addVertex(ePlusX, ePlusY);
        dst.addVertex(eMinusX, eMinusY);
      }
      // Interior joins backward on -N side.
      for (var v = n - 2; v >= 1; v--) {
        _strokeAddJoin(
          dst,
          tx,
          ty,
          hw,
          miterSq,
          sagittaTol,
          join,
          v,
          v - 1,
          ptsX[v],
          ptsY[v],
          true,
        );
      }
      // Start cap at vertex 0.
      final sx = ptsX[0], sy = ptsY[0];
      final utx0 = tx[0], uty0 = ty[0];
      final sMinusX = sx - hw * (-uty0), sMinusY = sy - hw * utx0;
      if (cap == 3) {
        dst.addVertex(sMinusX - hw * utx0, sMinusY - hw * uty0);
      } else if (cap == 2) {
        dst.addVertex(sMinusX, sMinusY);
        _strokeEmitNormalArc(
          dst,
          hw,
          sagittaTol,
          sx,
          sy,
          uty0,
          -utx0,
          -utx0,
          -uty0,
        );
        _strokeEmitNormalArc(
          dst,
          hw,
          sagittaTol,
          sx,
          sy,
          -utx0,
          -uty0,
          -uty0,
          utx0,
        );
      } else {
        dst.addVertex(sMinusX, sMinusY);
      }
      dst.endContour();
    }
  }
}
