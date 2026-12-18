#include <math.h>
#include <stdint.h>
#include <string.h>

#if defined(__ARM_NEON) || defined(__ARM_NEON__)
#include <arm_neon.h>
#endif

#ifndef FL_EXPORT
#if defined(_WIN32)
#define FL_EXPORT __declspec(dllexport)
#else
#define FL_EXPORT __attribute__((visibility("default")))
#endif
#endif

#if defined(__clang__)
#pragma clang fp contract(off)
#elif defined(__GNUC__)
#pragma GCC optimize ("fp-contract=off")
#elif defined(_MSC_VER)
#pragma fp_contract(off)
#endif

typedef struct {
  float *x, *y;
  int32_t start, count, capacity, remaining;
  double last_x, last_y;
} FLPolyline;

static inline int vertex(FLPolyline *out, double x, double y) {
  const int32_t n = out->count;
  if (n > out->start &&
      fabs(x - out->last_x) + fabs(y - out->last_y) < 1e-7) return 0;
  if (n >= out->capacity) return -1;
  const float fx = (float)x, fy = (float)y;
  out->x[n] = fx;
  out->y[n] = fy;
  out->last_x = (double)fx;
  out->last_y = (double)fy;
  out->count = n + 1;
  return 0;
}

// Wang's formula cubic flattener in double precision (100% bit-exact with
// PolyPath.addCubic), falling back to iterative De Casteljau for >64 segs.
static int cubic(FLPolyline *out, double x0, double y0, double x1,
                 double y1, double x2, double y2, double x3, double y3,
                 double flatness_sq, int start_depth) {
  if (flatness_sq > 0.0 && start_depth == 0) {
    const double d1x = x0 - 2.0 * x1 + x2;
    const double d1y = y0 - 2.0 * y1 + y2;
    const double d2x = x1 - 2.0 * x2 + x3;
    const double d2y = y1 - 2.0 * y2 + y3;
    const double m1 = d1x * d1x + d1y * d1y;
    const double m2 = d2x * d2x + d2y * d2y;
    const double m = m1 > m2 ? m1 : m2;
    const double scaled = m * (0.5625 / flatness_sq);
    if (isfinite(scaled) && scaled <= 16777216.0) {
      if (scaled <= 1.0) {
        if (--out->remaining < 0) return -2;
        return vertex(out, x3, y3);
      }
      int n = (int)sqrt(sqrt(scaled)) + 1;
      if (n < 2) n = 2;
      if (n > 64) n = 64;
      if ((out->remaining -= n) < 0) return -2;
      const double ax = d2x - d1x, ay = d2y - d1y;
      const double bx = 3.0 * d1x, by = 3.0 * d1y;
      const double cx = 3.0 * (x1 - x0), cy = 3.0 * (y1 - y0);
      const double inv_n = 1.0 / (double)n;
      for (int k = 1; k < n; ++k) {
        const double t = (double)k * inv_n;
        const double px = ((ax * t + bx) * t + cx) * t + x0;
        const double py = ((ay * t + by) * t + cy) * t + y0;
        const int r = vertex(out, px, py);
        if (r) return r;
      }
      return vertex(out, x3, y3);
    }
  }
  const double limit_sq = flatness_sq * 16.0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
  typedef struct {
    float64x2_t p0, p1, p2, p3;
    int depth;
  } FLGeoCubic;
  FLGeoCubic stk[12];
  int sp = 0;
  float64x2_t p0 = {x0, y0};
  float64x2_t p1 = {x1, y1};
  float64x2_t p2 = {x2, y2};
  float64x2_t p3 = {x3, y3};
  int depth = start_depth;
  const float64x2_t vhalf = vdupq_n_f64(0.5);
  const float64x2_t v2 = vdupq_n_f64(2.0);
  const float64x2_t v3 = vdupq_n_f64(3.0);

  for (;;) {
    if (--out->remaining < 0) return -2;
    int emit_now = (depth >= 10);
    if (!emit_now) {
      const float64x2_t d1v = vsubq_f64(vmulq_f64(v3, p1), vaddq_f64(vmulq_f64(v2, p0), p3));
      const float64x2_t d2v = vsubq_f64(vmulq_f64(v3, p2), vaddq_f64(p0, vmulq_f64(v2, p3)));
      const float64x2_t sq1 = vmulq_f64(d1v, d1v);
      const float64x2_t sq2 = vmulq_f64(d2v, d2v);
      const double d1 = vgetq_lane_f64(sq1, 0) + vgetq_lane_f64(sq1, 1);
      const double d2 = vgetq_lane_f64(sq2, 0) + vgetq_lane_f64(sq2, 1);
      if (!isfinite(d1) || !isfinite(d2)) return -2;
      if (d1 <= limit_sq && d2 <= limit_sq) emit_now = 1;
    }
    if (emit_now) {
      const int r = vertex(out, vgetq_lane_f64(p3, 0), vgetq_lane_f64(p3, 1));
      if (r) return r;
      if (sp == 0) return 0;
      --sp;
      p0 = stk[sp].p0; p1 = stk[sp].p1; p2 = stk[sp].p2; p3 = stk[sp].p3;
      depth = stk[sp].depth;
      continue;
    }
    const float64x2_t p01 = vmulq_f64(vaddq_f64(p0, p1), vhalf);
    const float64x2_t p12 = vmulq_f64(vaddq_f64(p1, p2), vhalf);
    const float64x2_t p23 = vmulq_f64(vaddq_f64(p2, p3), vhalf);
    const float64x2_t p012 = vmulq_f64(vaddq_f64(p01, p12), vhalf);
    const float64x2_t p123 = vmulq_f64(vaddq_f64(p12, p23), vhalf);
    const float64x2_t m = vmulq_f64(vaddq_f64(p012, p123), vhalf);
    stk[sp++] = (FLGeoCubic){m, p123, p23, p3, depth + 1};
    p1 = p01; p2 = p012; p3 = m;
    depth++;
  }
#else
  typedef struct {
    double x0, y0, x1, y1, x2, y2, x3, y3;
    int depth;
  } FLGeoCubic;
  FLGeoCubic stk[12];
  int sp = 0;
  int depth = start_depth;
  for (;;) {
    if (--out->remaining < 0) return -2;
    int emit_now = (depth >= 10);
    if (!emit_now) {
      const double dx1 = 3.0 * x1 - (2.0 * x0 + x3);
      const double dy1 = 3.0 * y1 - (2.0 * y0 + y3);
      const double dx2 = 3.0 * x2 - (x0 + 2.0 * x3);
      const double dy2 = 3.0 * y2 - (y0 + 2.0 * y3);
      const double d1 = dx1 * dx1 + dy1 * dy1;
      const double d2 = dx2 * dx2 + dy2 * dy2;
      if (!isfinite(d1) || !isfinite(d2)) return -2;
      if (d1 <= limit_sq && d2 <= limit_sq) emit_now = 1;
    }
    if (emit_now) {
      const int r = vertex(out, x3, y3);
      if (r) return r;
      if (sp == 0) return 0;
      --sp;
      x0 = stk[sp].x0; y0 = stk[sp].y0; x1 = stk[sp].x1; y1 = stk[sp].y1;
      x2 = stk[sp].x2; y2 = stk[sp].y2; x3 = stk[sp].x3; y3 = stk[sp].y3;
      depth = stk[sp].depth;
      continue;
    }
    const double x01 = (x0 + x1) * 0.5, y01 = (y0 + y1) * 0.5;
    const double x12 = (x1 + x2) * 0.5, y12 = (y1 + y2) * 0.5;
    const double x23 = (x2 + x3) * 0.5, y23 = (y2 + y3) * 0.5;
    const double x012 = (x01 + x12) * 0.5, y012 = (y01 + y12) * 0.5;
    const double x123 = (x12 + x23) * 0.5, y123 = (y12 + y23) * 0.5;
    const double mx = (x012 + x123) * 0.5, my = (y012 + y123) * 0.5;
    stk[sp++] = (FLGeoCubic){mx, my, x123, y123, x23, y23, x3, y3, depth + 1};
    x1 = x01; y1 = y01; x2 = x012; y2 = y012; x3 = mx; y3 = my;
    depth++;
  }
#endif
}

FL_EXPORT int32_t fl_flatten_bezier(
    const float *pts, int32_t count, int32_t closing_curve,
    float *x, float *y, int32_t start, int32_t capacity,
    double flatness_sq, int32_t transform,
    double a, double b, double c, double d, double tx, double ty) {
  if (!pts || !x || !y || count < 1 || count > 128 || start < 0 ||
      capacity < start || capacity - start > 8192) return -2;
  FLPolyline out = {x, y, start, start, capacity, 8192, 0.0, 0.0};
  double lx = pts[0], ly = pts[1];
  int result = vertex(&out, transform ? a * lx + c * ly + tx : lx,
                           transform ? b * lx + d * ly + ty : ly);
  if (result) return result;
  const int limit = closing_curve ? count : count - 1;
  for (int step = 1; step <= limit; ++step) {
    const int p = (step - 1) * 6, k = (step % count) * 6;
    const double ox = pts[p + 4], oy = pts[p + 5];
    const double ix = pts[k + 2], iy = pts[k + 3];
    const double nx = pts[k], ny = pts[k + 1];
    if (fabs(ox) <= 1e-4 && fabs(oy) <= 1e-4 &&
        fabs(ix) <= 1e-4 && fabs(iy) <= 1e-4) {
      result = vertex(&out, transform ? a * nx + c * ny + tx : nx,
                            transform ? b * nx + d * ny + ty : ny);
    } else {
      const double x1 = (double)pts[p] + ox, y1 = (double)pts[p + 1] + oy;
      const double x2 = nx + ix, y2 = ny + iy;
      if (transform) {
        result = cubic(&out,
          a * lx + c * ly + tx, b * lx + d * ly + ty,
          a * x1 + c * y1 + tx, b * x1 + d * y1 + ty,
          a * x2 + c * y2 + tx, b * x2 + d * y2 + ty,
          a * nx + c * ny + tx, b * nx + d * ny + ty, flatness_sq, 0);
      } else {
        result = cubic(&out, lx, ly, x1, y1, x2, y2, nx, ny, flatness_sq, 0);
      }
    }
    if (result) return result;
    lx = nx;
    ly = ny;
  }
  return out.count;
}

typedef struct {
  FLPolyline points;
  int32_t *starts, *ends;
  int32_t contours, contour_capacity;
  double hw, sagitta, miter_sq;
  int32_t cap, join;
} FLStroke;

static inline int stroke_begin(FLStroke *out) {
  if (out->contours == out->contour_capacity)
    return -1;
  out->points.start = out->points.count;
  out->starts[out->contours] = out->points.count;
  return 0;
}

static inline void stroke_end(FLStroke *out) {
  FLPolyline *p = &out->points;
  if (p->count - p->start > 1 &&
      fabs(p->last_x - p->x[p->start]) +
              fabs(p->last_y - p->y[p->start]) <
          1e-7)
    --p->count;
  if (p->count > p->start)
    out->ends[out->contours++] = p->count;
}

// Iterative in-order arc subdivision: 100% identical emission order & remaining
// decrements to recursive stroke_arc, with zero call-frame overhead.
static int stroke_arc(FLStroke *out, double cx, double cy, double nx0,
                      double ny0, double nx1, double ny1) {
  typedef struct {
    double nx0, ny0, nx1, ny1;
    int depth;
  } FLArcItem;
  FLArcItem stk[8];
  int sp = 0;
  int depth = 0;
  const double hw = out->hw;
  const double min_sagitta = out->sagitta;

  for (;;) {
    if (--out->points.remaining < 0)
      return -2;
    double mx = nx0 + nx1, my = ny0 + ny1;
    const double len_sq = mx * mx + my * my;
    if (len_sq > 1e-12 && depth < 5) {
      const double inv_len = 1.0 / sqrt(len_sq);
      mx *= inv_len;
      my *= inv_len;
      const double sagitta = hw * (1.0 - (nx0 * mx + ny0 * my));
      if (sagitta > min_sagitta) {
        stk[sp++] = (FLArcItem){mx, my, nx1, ny1, depth + 1};
        nx1 = mx;
        ny1 = my;
        ++depth;
        continue;
      }
    }
    if (depth == 0) {
      return vertex(&out->points, cx + hw * nx1, cy + hw * ny1);
    }
    if (sp == 0) return 0;
    --sp;
    nx0 = stk[sp].nx0;
    ny0 = stk[sp].ny0;
    nx1 = stk[sp].nx1;
    ny1 = stk[sp].ny1;
    depth = stk[sp].depth;
    const int r = vertex(&out->points, cx + hw * nx0, cy + hw * ny0);
    if (r) return r;
  }
}

static inline int stroke_emit_arc(FLStroke *out, double cx, double cy,
                                  double nx0, double ny0,
                                  double nx1, double ny1) {
  const int r = stroke_arc(out, cx, cy, nx0, ny0, nx1, ny1);
  return r ? r : vertex(&out->points, cx + out->hw * nx1, cy + out->hw * ny1);
}

static inline int stroke_join(FLStroke *out, const double *tx, const double *ty,
                              int s0, int s1, double vx, double vy,
                              int reversed) {
  const double sign = reversed ? -1.0 : 1.0;
  const double u0x = tx[s0] * sign, u0y = ty[s0] * sign;
  const double u1x = tx[s1] * sign, u1y = ty[s1] * sign;
  const double n0x = -u0y, n0y = u0x, n1x = -u1y, n1y = u1x;
  const double dot = u0x * u1x + u0y * u1y;
  const double cross = u0x * u1y - u0y * u1x;
  const double hw = out->hw;
  const double ax = vx + hw * n0x, ay = vy + hw * n0y;
  const double bx = vx + hw * n1x, by = vy + hw * n1y;
  if (fabs(cross) < 1e-4 && dot > 0)
    return vertex(&out->points, (ax + bx) * 0.5, (ay + by) * 0.5);
  if (cross >= 0.0 && !(cross < 1e-4 && dot < -0.999)) {
    int r = vertex(&out->points, ax, ay);
    if (r)
      return r;
    r = vertex(&out->points, vx, vy);
    if (r)
      return r;
    return vertex(&out->points, bx, by);
  }
  if (out->join == 1 && 1.0 + dot > 1e-6 &&
      2.0 <= out->miter_sq * (1.0 + dot)) {
    const double scale = hw / (1.0 + dot);
    return vertex(&out->points, vx + (n0x + n1x) * scale,
                  vy + (n0y + n1y) * scale);
  }
  int r = vertex(&out->points, ax, ay);
  if (r)
    return r;
  if (out->join == 2) {
    if (dot < -0.999) {
      r = stroke_emit_arc(out, vx, vy, n0x, n0y, u0x, u0y);
      if (r)
        return r;
      return stroke_emit_arc(out, vx, vy, u0x, u0y, n1x, n1y);
    }
    return stroke_emit_arc(out, vx, vy, n0x, n0y, n1x, n1y);
  }
  return vertex(&out->points, bx, by);
}

// Matches _expandStroke, including its duplicate thresholds and arc order.
// All storage is borrowed. Negative results leave partial output to be ignored.
// Input, output, and arc work are bounded so the FFI call can remain a leaf.
FL_EXPORT int64_t fl_expand_stroke(
    const float *sx, const float *sy, int32_t vertices, const int32_t *starts,
    const int32_t *ends, const uint8_t *closed, int32_t contours, double hw,
    int32_t cap, int32_t join, double miter, double flatness, double *scratch,
    float *x, float *y, int32_t vertex_capacity, int32_t *out_starts,
    int32_t *out_ends, int32_t contour_capacity) {
  if (!sx || !sy || !starts || !ends || !closed || !scratch || !x || !y ||
      !out_starts || !out_ends || vertices < 0 || vertices > 1024 ||
      contours < 0 || contours > 128 || vertex_capacity < 0 ||
      vertex_capacity > 8192 || contour_capacity < 0 ||
      contour_capacity > 256 || !isfinite(hw) || hw <= 0 || hw > 1e100 ||
      !isfinite(miter) || fabs(miter) > 1e100 || !isfinite(flatness))
    return -2;
  FLStroke out = {{x, y, 0, 0, vertex_capacity, 8192, 0.0, 0.0},
                  out_starts,
                  out_ends,
                  0,
                  contour_capacity,
                  hw,
                  flatness > 0 ? flatness * 0.5 : 0.12,
                  miter * miter,
                  cap,
                  join};
  double *px = scratch, *py = scratch + vertices;
  double *tx = scratch + vertices * 2, *ty = scratch + vertices * 3;
  // Avoid non-finite intermediate normals while retaining the Dart fallback.
  // Note: finite float32 values always satisfy |v| <= 3.4e38 < 1e100.
  {
    int i = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint32x4_t exp_mask = vdupq_n_u32(0x7F800000u);
    uint32x4_t bad = vdupq_n_u32(0);
    for (; i <= vertices - 4; i += 4) {
      const uint32x4_t bx = vreinterpretq_u32_f32(vld1q_f32(sx + i));
      const uint32x4_t by = vreinterpretq_u32_f32(vld1q_f32(sy + i));
      bad = vorrq_u32(bad, vceqq_u32(vandq_u32(bx, exp_mask), exp_mask));
      bad = vorrq_u32(bad, vceqq_u32(vandq_u32(by, exp_mask), exp_mask));
    }
    if (vmaxvq_u32(bad) != 0) return -2;
#endif
    for (; i < vertices; ++i) {
      uint32_t bx, by;
      memcpy(&bx, sx + i, 4);
      memcpy(&by, sy + i, 4);
      if ((bx & 0x7F800000u) == 0x7F800000u ||
          (by & 0x7F800000u) == 0x7F800000u)
        return -2;
    }
  }
#define FL_STROKE_TRY(expr)                                                    \
  do {                                                                         \
    const int r = (expr);                                                      \
    if (r)                                                                     \
      return r;                                                                \
  } while (0)
#define FL_STROKE_VERTEX(a, b) FL_STROKE_TRY(vertex(&out.points, (a), (b)))
#define FL_STROKE_ARC(a, b, c, d, e, f)                                        \
  FL_STROKE_TRY(stroke_emit_arc(&out, (a), (b), (c), (d), (e), (f)))
  int previous_end = 0;
  for (int k = 0; k < contours; ++k) {
    const int start = starts[k], end = ends[k];
    if (start < previous_end || end < start || end > vertices)
      return -2;
    previous_end = end;
    int n = 0;
    for (int i = start; i < end; ++i) {
      if (n == 0 || fabs(sx[i] - px[n - 1]) + fabs(sy[i] - py[n - 1]) >= 1e-6) {
        px[n] = sx[i];
        py[n++] = sy[i];
      }
    }
    if (closed[k] == 1 && n > 1 &&
        fabs(px[0] - px[n - 1]) + fabs(py[0] - py[n - 1]) < 1e-6)
      --n;
    if (!n)
      continue;
    if (n == 1) {
      const double cx = px[0], cy = py[0];
      if (cap == 2) {
        FL_STROKE_TRY(stroke_begin(&out));
        FL_STROKE_VERTEX(cx + hw, cy);
        FL_STROKE_ARC(cx, cy, 1, 0, 0, -1);
        FL_STROKE_ARC(cx, cy, 0, -1, -1, 0);
        FL_STROKE_ARC(cx, cy, -1, 0, 0, 1);
        FL_STROKE_ARC(cx, cy, 0, 1, 1, 0);
        stroke_end(&out);
      } else if (cap == 3) {
        FL_STROKE_TRY(stroke_begin(&out));
        FL_STROKE_VERTEX(cx - hw, cy - hw);
        FL_STROKE_VERTEX(cx - hw, cy + hw);
        FL_STROKE_VERTEX(cx + hw, cy + hw);
        FL_STROKE_VERTEX(cx + hw, cy - hw);
        stroke_end(&out);
      }
      continue;
    }
    const int segments = closed[k] == 1 ? n : n - 1;
    const int open_segs = n - 1;
    {
      int s = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
      const float64x2_t vzero = vdupq_n_f64(0.0);
      const float64x2_t veps = vdupq_n_f64(1e-9);
      for (; s <= open_segs - 2; s += 2) {
        const float64x2_t p0x = vld1q_f64(px + s);
        const float64x2_t p1x = vld1q_f64(px + s + 1);
        const float64x2_t p0y = vld1q_f64(py + s);
        const float64x2_t p1y = vld1q_f64(py + s + 1);
        const float64x2_t dx = vsubq_f64(p1x, p0x);
        const float64x2_t dy = vsubq_f64(p1y, p0y);
        const float64x2_t len = vsqrtq_f64(
            vaddq_f64(vmulq_f64(dx, dx), vmulq_f64(dy, dy)));
        const uint64x2_t ok = vcgtq_f64(len, veps);
        vst1q_f64(tx + s, vbslq_f64(ok, vdivq_f64(dx, len), vzero));
        vst1q_f64(ty + s, vbslq_f64(ok, vdivq_f64(dy, len), vzero));
      }
#endif
      for (; s < open_segs; ++s) {
        const double dx = px[s + 1] - px[s], dy = py[s + 1] - py[s];
        const double len = sqrt(dx * dx + dy * dy);
        tx[s] = len > 1e-9 ? dx / len : 0;
        ty[s] = len > 1e-9 ? dy / len : 0;
      }
      if (closed[k] == 1) {
        const double dx = px[0] - px[n - 1], dy = py[0] - py[n - 1];
        const double len = sqrt(dx * dx + dy * dy);
        tx[n - 1] = len > 1e-9 ? dx / len : 0;
        ty[n - 1] = len > 1e-9 ? dy / len : 0;
      }
    }
    FL_STROKE_TRY(stroke_begin(&out));
    if (closed[k] == 1) {
      int prev_seg = segments - 1;
      for (int v = 0; v < n; ++v) {
        FL_STROKE_TRY(stroke_join(&out, tx, ty, prev_seg, v, px[v], py[v], 0));
        prev_seg = v;
      }
      stroke_end(&out);
      FL_STROKE_TRY(stroke_begin(&out));
      for (int v = n - 1; v >= 0; --v) {
        const int prev_s = v == 0 ? segments - 1 : v - 1;
        FL_STROKE_TRY(stroke_join(&out, tx, ty, v, prev_s, px[v], py[v], 1));
      }
    } else {
      const double s0x = px[0] + hw * -ty[0], s0y = py[0] + hw * tx[0];
      FL_STROKE_VERTEX(cap == 3 ? s0x - hw * tx[0] : s0x,
                       cap == 3 ? s0y - hw * ty[0] : s0y);
      for (int v = 1; v < n - 1; ++v)
        FL_STROKE_TRY(stroke_join(&out, tx, ty, v - 1, v, px[v], py[v], 0));
      const int last = segments - 1;
      const double ex = px[n - 1], ey = py[n - 1], ux = tx[last], uy = ty[last];
      const double plus_x = ex + hw * -uy, plus_y = ey + hw * ux;
      const double minus_x = ex - hw * -uy, minus_y = ey - hw * ux;
      if (cap == 3) {
        FL_STROKE_VERTEX(plus_x + hw * ux, plus_y + hw * uy);
        FL_STROKE_VERTEX(minus_x + hw * ux, minus_y + hw * uy);
      } else if (cap == 2) {
        FL_STROKE_VERTEX(plus_x, plus_y);
        FL_STROKE_ARC(ex, ey, -uy, ux, ux, uy);
        FL_STROKE_ARC(ex, ey, ux, uy, uy, -ux);
      } else {
        FL_STROKE_VERTEX(plus_x, plus_y);
        FL_STROKE_VERTEX(minus_x, minus_y);
      }
      for (int v = n - 2; v >= 1; --v)
        FL_STROKE_TRY(stroke_join(&out, tx, ty, v, v - 1, px[v], py[v], 1));
      const double ax = px[0], ay = py[0], u0x = tx[0], u0y = ty[0];
      const double ax_minus = ax - hw * -u0y, ay_minus = ay - hw * u0x;
      if (cap == 3) {
        FL_STROKE_VERTEX(ax_minus - hw * u0x, ay_minus - hw * u0y);
      } else if (cap == 2) {
        FL_STROKE_VERTEX(ax_minus, ay_minus);
        FL_STROKE_ARC(ax, ay, u0y, -u0x, -u0x, -u0y);
        FL_STROKE_ARC(ax, ay, -u0x, -u0y, -u0y, u0x);
      } else {
        FL_STROKE_VERTEX(ax_minus, ay_minus);
      }
    }
    stroke_end(&out);
  }
#undef FL_STROKE_ARC
#undef FL_STROKE_VERTEX
#undef FL_STROKE_TRY
  return ((int64_t)out.contours << 32) | (uint32_t)out.points.count;
}

extern int32_t fl_dense_raster_solid_xform_unbounded(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color);

// Single-call fused stroke expansion -> affine transform -> 24.8 edges ->
// direct solid sweep. Eliminates Dart appendTransformed & 2nd FFI crossing.
FL_EXPORT int32_t fl_stroke_xform_solid_borrowed(
    void *state,
    const float *sx, const float *sy, int32_t vertices, const int32_t *starts,
    const int32_t *ends, const uint8_t *closed, int32_t contours, double hw,
    int32_t cap, int32_t join, double miter, double flatness, double *scratch,
    float *out_x, float *out_y, int32_t vertex_capacity, int32_t *out_starts,
    int32_t *out_ends, int32_t contour_capacity,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  if (!state || !dst || dst_len <= 0 || stride <= 0 ||
      x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      x1 - x0 > 512 || y1 - y0 > 512) {
    return -2;
  }
  if (!color) return 0;
  const int64_t packed = fl_expand_stroke(
      sx, sy, vertices, starts, ends, closed, contours, hw, cap, join, miter,
      flatness, scratch, out_x, out_y, vertex_capacity, out_starts, out_ends,
      contour_capacity);
  if (packed < 0) return (int32_t)packed;
  const int32_t out_contours = (int32_t)(packed >> 32);
  if (out_contours <= 0) return 0;
  return fl_dense_raster_solid_xform_unbounded(
      state, out_x, out_y, out_starts, out_ends, out_contours,
      ma, mb, mc, md, mtx, mty, x0, y0, x1, y1, 0,
      dst, dst_len, origin_x, origin_y, stride, color);
}
