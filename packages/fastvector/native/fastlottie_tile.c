// Bit-Exact Back-to-Front Pre-Rasterization Scene-Diff Dirty-Tile Temporal Engine.
//
// Records solid draws into a flat bump-allocated C command stream, diffs
// 128-bit command signatures BEFORE rasterization, and executes strictly in
// Back-to-Front painter's order (SRC_OVER, 100% bit-exact with FLDense):
// - Identical frames: 0 clear, 0 fl_edge, 0 sweep.
// - Clean shapes (0 dirty 8x8 tiles): skipped before fl_edge/fl_bezier/fl_expand_stroke.
// - Fully dirty shapes: pure unmasked fl_dense_sweep_solid_direct (zero mask cost).
// - Partially dirty shapes: tightened sub-bbox + AOT NEON masked SRC_OVER sweep.

#include "fastlottie_tile.h"

#include <math.h>
#if defined(_MSC_VER)
#include <intrin.h>
#endif

#if defined(__APPLE__) && !defined(__wasm__)
#include <time.h>
#elif !defined(_WIN32) && !defined(__wasm__)
#include <time.h>
#endif

#ifndef FL_EXPORT
#if defined(_WIN32)
#define FL_EXPORT __declspec(dllexport)
#elif defined(__GNUC__) || defined(__clang__)
#define FL_EXPORT __attribute__((visibility("default")))
#else
#define FL_EXPORT
#endif
#endif

// Internal execution entrypoints in fastlottie_coverage.c & fastlottie_geometry.c.
extern int32_t fl_dense_exec_poly_xform(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time);

extern int32_t fl_dense_exec_poly(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time);

extern int32_t fl_dense_exec_bezier(
    void *dense_state, const float *pts, int32_t count, int32_t closing_curve,
    double ma, double mb, double mc, double md, double mtx, double mty,
    double flatness_sq,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time);

extern int32_t fl_dense_exec_poly_gradient(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    const uint32_t *lut, uint32_t opacity, int32_t radial, int32_t lut_opaque,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int32_t **span_buf_io, int32_t *span_cap_io,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time);

extern int32_t fl_flatten_bezier(
    const float *pts, int32_t count, int32_t closing_curve,
    float *x, float *y, int32_t start, int32_t capacity,
    double flatness_sq, int32_t transform,
    double a, double b, double c, double d, double tx, double ty);

extern int64_t fl_expand_stroke(
    const float *sx, const float *sy, int32_t vertices, const int32_t *starts,
    const int32_t *ends, const uint8_t *closed, int32_t contours, double hw,
    int32_t cap, int32_t join, double miter, double flatness, double *scratch,
    float *out_x, float *out_y, int32_t vertex_capacity, int32_t *out_starts,
    int32_t *out_ends, int32_t contour_capacity);

static inline int64_t fl_tile_now_ns(void) {
#if defined(__APPLE__) && !defined(__wasm__)
  return (int64_t)clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
#elif !defined(_WIN32) && !defined(__wasm__)
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (int64_t)ts.tv_sec * 1000000000LL + ts.tv_nsec;
#else
  return 0;
#endif
}

static inline int fl_tile_isfinite(double v) {
  return v == v && (v - v) == 0.0;
}

static inline int fl_tile_validate_contours(const int32_t *start,
                                            const int32_t *end,
                                            int32_t contours,
                                            int32_t vertices) {
  for (int32_t k = 0; k < contours; ++k) {
    const int32_t a = start[k];
    const int32_t b = end[k];
    if (a < 0 || b < a || b > vertices) return 0;
  }
  return 1;
}

#if defined(__ARM_NEON) || defined(__ARM_NEON__)
#include <arm_neon.h>
#endif

static inline int fl_tile_f32_all_finite(const float *p, int32_t n) {
  int32_t i = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
  const uint32x4_t vexp = vdupq_n_u32(0x7F800000u);
  uint32x4_t bad = vdupq_n_u32(0);
  for (; i <= n - 4; i += 4) {
    const uint32x4_t v = vreinterpretq_u32_f32(vld1q_f32(p + i));
    bad = vorrq_u32(bad, vceqq_u32(vandq_u32(v, vexp), vexp));
  }
  if (FL_TILE_UNLIKELY(vmaxvq_u32(bad) != 0)) return 0;
#endif
  for (; i < n; ++i) {
    uint32_t bits;
    memcpy(&bits, p + i, sizeof(bits));
    if (FL_TILE_UNLIKELY((bits & 0x7F800000u) == 0x7F800000u)) return 0;
  }
  return 1;
}

static inline int fl_ctz64(uint64_t v) {
#if defined(_MSC_VER) && (defined(_M_X64) || defined(_M_ARM64))
  unsigned long i;
  _BitScanForward64(&i, v);
  return (int)i;
#else
  return __builtin_ctzll(v);
#endif
}

static inline int fl_clz64(uint64_t v) {
#if defined(_MSC_VER) && (defined(_M_X64) || defined(_M_ARM64))
  unsigned long i;
  _BitScanReverse64(&i, v);
  return 63 - (int)i;
#else
  return __builtin_clzll(v);
#endif
}

static inline uint64_t fl_mask_range64(int lo, int hi) {
  // Inclusive [lo .. hi], 0 <= lo <= hi < 64.
  const int count = hi - lo + 1;
  const uint64_t ones = (count >= 64) ? ~UINT64_C(0) : ((UINT64_C(1) << count) - 1u);
  return ones << lo;
}

// Fast 128-bit streaming hash (2 independent Mix64 lanes).
typedef struct {
  uint64_t h0;
  uint64_t h1;
} FLHash128;

static inline FLHash128 fl_h128_init(uint64_t seed) {
  FLHash128 h = {
      seed ^ UINT64_C(0x9e3779b97f4a7c15),
      seed ^ UINT64_C(0xbf58476d1ce4e5b9),
  };
  return h;
}

static inline void fl_h128_u64(FLHash128 *h, uint64_t v) {
  h->h0 = (h->h0 ^ v) * UINT64_C(0x9e3779b97f4a7c15);
  h->h0 ^= h->h0 >> 30;
  h->h1 = (h->h1 + v + UINT64_C(0x94d049bb133111eb)) * UINT64_C(0xbf58476d1ce4e5b9);
  h->h1 ^= h->h1 >> 27;
}

static inline void fl_h128_dbl(FLHash128 *h, double d) {
  uint64_t bits = 0;
  // Normalize -0.0 to +0.0 so identical transforms always hash identically.
  if (d == 0.0) d = 0.0;
  memcpy(&bits, &d, 8);
  fl_h128_u64(h, bits);
}

static inline void fl_h128_bytes(FLHash128 *h, const void *ptr, size_t nbytes) {
  const uint8_t *p = (const uint8_t *)ptr;
  uint64_t h0 = h->h0;
  uint64_t h1 = h->h1;
  while (nbytes >= 16) {
    uint64_t v0, v1;
    memcpy(&v0, p, 8);
    memcpy(&v1, p + 8, 8);
    h0 = (h0 ^ v0) * UINT64_C(0x9e3779b97f4a7c15);
    h1 = (h1 ^ v1) * UINT64_C(0xbf58476d1ce4e5b9);
    p += 16;
    nbytes -= 16;
  }
  if (nbytes >= 8) {
    uint64_t v0;
    memcpy(&v0, p, 8);
    h0 = (h0 ^ v0) * UINT64_C(0x9e3779b97f4a7c15);
    p += 8;
    nbytes -= 8;
  }
  if (nbytes > 0) {
    uint64_t tail = 0;
    memcpy(&tail, p, nbytes);
    h1 = (h1 ^ tail ^ ((uint64_t)nbytes << 56)) * UINT64_C(0xbf58476d1ce4e5b9);
  }
  h->h0 = h0 ^ (h0 >> 30);
  h->h1 = h1 ^ (h1 >> 27);
}

FL_EXPORT void *fl_tile_new(void) {
  return calloc(1, sizeof(FLTileEngine));
}

FL_EXPORT void fl_tile_free(void *state) {
  FLTileEngine *e = state;
  if (!e) return;
  free(e->cmds);
  free(e->arena);
  free(e->dirty_bits);
  free(e->cur_sigs);
  free(e->prev_sigs);
  free(e->prev_fb);
  free(e->stroke_in_x);
  free(e->stroke_in_y);
  free(e->stroke_scratch);
  free(e->stroke_out_x);
  free(e->stroke_out_y);
  free(e->stroke_out_s);
  free(e->stroke_out_e);
  free(e->grad_luts);
  free(e->grad_spans);
  free(e->static_geoms);
  free(e->static_arena);
  free(e->batch_buf);
  free(e);
}

FL_EXPORT void fl_tile_trim(void *state, int32_t max_pixels, int32_t aggressive) {
  FLTileEngine *e = state;
  if (!e) return;
  if (aggressive || e->prev_fb_cap > max_pixels) {
    free(e->prev_fb);
    e->prev_fb = NULL;
    e->prev_fb_cap = 0;
    e->prev_valid = 0;
  }
  if (aggressive || e->arena_cap > (size_t)(256 * 1024)) {
    free(e->arena);
    e->arena = NULL;
    e->arena_cap = 0;
    e->arena_used = 0;
  }
  if (aggressive || e->cmd_cap > 512) {
    free(e->cmds);
    free(e->cur_sigs);
    free(e->prev_sigs);
    e->cmds = NULL;
    e->cur_sigs = NULL;
    e->prev_sigs = NULL;
    e->cmd_count = 0;
    e->cmd_cap = 0;
    e->cur_sig_cap = 0;
    e->prev_sig_count = 0;
    e->prev_sig_cap = 0;
    e->prev_valid = 0;
  }
  if (aggressive) {
    free(e->dirty_bits);
    e->dirty_bits = NULL;
    e->bits_cap = 0;
    free(e->stroke_in_x);
    free(e->stroke_in_y);
    free(e->stroke_scratch);
    free(e->stroke_out_x);
    free(e->stroke_out_y);
    free(e->stroke_out_s);
    free(e->stroke_out_e);
    e->stroke_in_x = NULL;
    e->stroke_in_y = NULL;
    e->stroke_scratch = NULL;
    e->stroke_scratch_cap = 0;
    e->stroke_out_x = NULL;
    e->stroke_out_y = NULL;
    e->stroke_out_vcap = 0;
    e->stroke_out_s = NULL;
    e->stroke_out_e = NULL;
    e->stroke_out_ccap = 0;
  }
  if (aggressive) {
    e->static_lut_count = 0;
    free(e->static_geoms);
    free(e->static_arena);
    e->static_geoms = NULL;
    e->static_arena = NULL;
    e->static_arena_used = 0;
    e->static_arena_cap = 0;
    e->static_geom_count = 0;
    free(e->batch_buf);
    e->batch_buf = NULL;
    e->batch_cap = 0;
  }
  if (aggressive || e->grad_lut_cap > 16) {
    free(e->grad_luts);
    e->grad_luts = NULL;
    e->grad_lut_count = 0;
    e->grad_lut_cap = 0;
  }
  if (aggressive || e->grad_span_cap > 4096) {
    free(e->grad_spans);
    e->grad_spans = NULL;
    e->grad_span_cap = 0;
  }
}

FL_EXPORT void fl_tile_set_profile(void *state, int64_t *counters) {
  FLTileEngine *e = state;
  if (e) e->prof = counters;
}

FL_EXPORT void fl_tile_invalidate_temporal(void *state) {
  FLTileEngine *e = state;
  if (e) {
    e->prev_valid = 0;
    e->static_lut_count = 0;
  }
}

static inline int fl_tile_ensure_cmds(FLTileEngine *e, uint32_t extra) {
  if (FL_TILE_LIKELY(e->cmd_count + extra <= e->cmd_cap)) return 1;
  uint32_t next = e->cmd_cap ? e->cmd_cap * 2 : 256;
  while (next < e->cmd_count + extra) next *= 2;
  FLStreamCmd *p = (FLStreamCmd *)realloc(e->cmds, (size_t)next * sizeof(FLStreamCmd));
  if (!p) return 0;
  e->cmds = p;
  e->cmd_cap = next;
  return 1;
}

static inline int fl_tile_ensure_sigs(FLTileEngine *e, uint32_t extra) {
  if (FL_TILE_LIKELY(e->cmd_count + extra <= e->cur_sig_cap)) return 1;
  uint32_t next = e->cur_sig_cap ? e->cur_sig_cap * 2 : 256;
  while (next < e->cmd_count + extra) next *= 2;
  FLCmdSig *p = (FLCmdSig *)realloc(e->cur_sigs, (size_t)next * sizeof(FLCmdSig));
  if (!p) return 0;
  e->cur_sigs = p;
  e->cur_sig_cap = next;
  return 1;
}

static inline uint32_t fl_tile_arena_alloc(FLTileEngine *e, size_t nbytes) {
  const size_t aligned = (e->arena_used + 7u) & ~(size_t)7u;
  const size_t need = aligned + nbytes;
  if (FL_TILE_UNLIKELY(need > e->arena_cap)) {
    size_t next = e->arena_cap ? e->arena_cap * 2 : 65536;
    while (next < need) next *= 2;
    uint8_t *p = (uint8_t *)realloc(e->arena, next);
    if (!p) return UINT32_MAX;
    e->arena = p;
    e->arena_cap = next;
  }
  e->arena_used = need;
  return (uint32_t)aligned;
}

static inline int fl_tile_ensure_stroke_scratch(FLTileEngine *e, int32_t vertices) {
  const int32_t need_sc = vertices * 4;
  if (need_sc > e->stroke_scratch_cap) {
    int32_t cap = e->stroke_scratch_cap ? e->stroke_scratch_cap * 2 : 1024;
    while (cap < need_sc) cap *= 2;
    double *p = (double *)realloc(e->stroke_scratch, (size_t)cap * sizeof(double));
    if (!p) return 0;
    e->stroke_scratch = p;
    e->stroke_scratch_cap = cap;
  }
  if (e->stroke_out_vcap < 8192) {
    float *ox = (float *)realloc(e->stroke_out_x, 8192 * sizeof(float));
    if (!ox) return 0;
    e->stroke_out_x = ox;
    float *oy = (float *)realloc(e->stroke_out_y, 8192 * sizeof(float));
    if (!oy) return 0;
    e->stroke_out_y = oy;
    e->stroke_out_vcap = 8192;
  }
  if (e->stroke_out_ccap < 256) {
    int32_t *os = (int32_t *)realloc(e->stroke_out_s, 256 * sizeof(int32_t));
    if (!os) return 0;
    e->stroke_out_s = os;
    int32_t *oe = (int32_t *)realloc(e->stroke_out_e, 256 * sizeof(int32_t));
    if (!oe) return 0;
    e->stroke_out_e = oe;
    e->stroke_out_ccap = 256;
  }
  return 1;
}

FL_EXPORT int32_t fl_tile_begin_frame(
    void *state, int32_t width, int32_t height,
    int32_t temporal_mode, int32_t dst_has_prev) {
  FLTileEngine *e = state;
  if (!e || width <= 0 || height <= 0 || width > 4096 || height > 4096) return 0;

  const int32_t tx8 = (width + 7) >> 3;
  const int32_t ty8 = (height + 7) >> 3;
  const int32_t rwords = (tx8 + 63) >> 6;
  const int32_t nwords = ty8 * rwords;

  if (nwords > e->bits_cap) {
    uint64_t *db = (uint64_t *)realloc(e->dirty_bits, (size_t)nwords * sizeof(uint64_t));
    if (!db) return 0;
    e->dirty_bits = db;
    e->bits_cap = nwords;
  }

  if (temporal_mode) {
    if (e->prev_w != width || e->prev_h != height) {
      e->prev_valid = 0;
      e->prev_w = width;
      e->prev_h = height;
    }
    if (!dst_has_prev) {
      const int32_t npx = width * height;
      if (npx > e->prev_fb_cap) {
        uint32_t *fb = (uint32_t *)realloc(e->prev_fb, (size_t)npx * sizeof(uint32_t));
        if (!fb) return 0;
        e->prev_fb = fb;
        e->prev_fb_cap = npx;
        e->prev_valid = 0;
      }
    }
  } else {
    e->prev_valid = 0;
  }

  int32_t reset_static = 0;
  if (e->static_geoms &&
      (e->static_geom_count >= 384 ||
       e->static_arena_used > (size_t)(4 * 1024 * 1024))) {
    memset(e->static_geoms, 0,
           FL_STATIC_GEOM_SLOTS * sizeof(FLStaticGeomEntry));
    e->static_arena_used = 0;
    e->static_geom_count = 0;
    reset_static = 1;
  }

  e->width = width;
  e->height = height;
  e->tiles_x8 = tx8;
  e->tiles_y8 = ty8;
  e->row_words = rwords;
  e->temporal_mode = temporal_mode;
  e->dst_has_prev = dst_has_prev;
  e->cmd_count = 0;
  e->frame_dirty_mid = 0;
  e->arena_used = 0;
  e->grad_lut_count = 0;
  return reset_static ? 2 : 1;
}

static inline int fl_clip_bbox(const FLTileEngine *e, int32_t *x0, int32_t *y0,
                               int32_t *x1, int32_t *y1) {
  if (*x0 < 0) *x0 = 0;
  if (*y0 < 0) *y0 = 0;
  if (*x1 > e->width) *x1 = e->width;
  if (*y1 > e->height) *y1 = e->height;
  return (*x0 < *x1 && *y0 < *y1);
}

FL_EXPORT int32_t fl_tile_push_poly_xform(
    void *tile_state,
    const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint64_t geom_id) {
  FLTileEngine *e = tile_state;
  if (!e || !x || !y || !start || !end || vertices < 2 || contours < 1 ||
      !fl_tile_validate_contours(start, end, contours, vertices) ||
      !fl_tile_isfinite(ma) || !fl_tile_isfinite(mb) || !fl_tile_isfinite(mc) ||
      !fl_tile_isfinite(md) || !fl_tile_isfinite(mtx) || !fl_tile_isfinite(mty)) {
    return -2;
  }
  if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;
  if (FL_TILE_UNLIKELY(e->prof != NULL)) {
    e->prof[FL_TPROF_CALLS_XFORM_SOLID]++;
    if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
    else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
  }

  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;
  if (!fl_tile_ensure_cmds(e, 1)) return -2;
  if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

  const size_t vf_bytes = (size_t)vertices * sizeof(float);
  const size_t ci_bytes = (size_t)contours * sizeof(int32_t);
  const size_t total_bytes = vf_bytes * 2 + ci_bytes * 2;
  const uint32_t off = fl_tile_arena_alloc(e, total_bytes);
  if (off == UINT32_MAX) return -2;

  uint8_t *dst_p = e->arena + off;
  memcpy(dst_p, x, vf_bytes);
  memcpy(dst_p + vf_bytes, y, vf_bytes);
  memcpy(dst_p + vf_bytes * 2, start, ci_bytes);
  memcpy(dst_p + vf_bytes * 2 + ci_bytes, end, ci_bytes);

  const uint32_t idx = e->cmd_count++;
  FLStreamCmd *c = e->cmds + idx;
  c->kind = FL_CMD_POLY_XFORM;
  c->odd = (uint8_t)(odd != 0);
  c->closing = 0;
  c->cap_join = 0;
  c->color = color;
  c->x0 = x0;
  c->y0 = y0;
  c->x1 = x1;
  c->y1 = y1;
  c->vertices = vertices;
  c->contours = contours;
  c->data_off = off;
  c->ma = ma;
  c->mb = mb;
  c->mc = mc;
  c->md = md;
  c->mtx = mtx;
  c->mty = mty;

  if (do_hash) {
    FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)c->odd << 8) | FL_CMD_POLY_XFORM);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
    fl_h128_dbl(&h, ma);
    fl_h128_dbl(&h, mb);
    fl_h128_dbl(&h, mc);
    fl_h128_dbl(&h, md);
    fl_h128_dbl(&h, mtx);
    fl_h128_dbl(&h, mty);
    if (geom_id != 0) {
      fl_h128_u64(&h, geom_id);
    } else {
      fl_h128_bytes(&h, dst_p, total_bytes);
    }
    e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

FL_EXPORT int32_t fl_tile_push_poly(
    void *tile_state,
    const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color) {
  FLTileEngine *e = tile_state;
  if (!e || !x || !y || !start || !end || vertices < 2 || contours < 1 ||
      !fl_tile_validate_contours(start, end, contours, vertices)) {
    return -2;
  }
  if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;
  if (FL_TILE_UNLIKELY(e->prof != NULL)) {
    e->prof[FL_TPROF_CALLS_SOLID_BORROWED]++;
    if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
    else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
  }

  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;
  if (!fl_tile_ensure_cmds(e, 1)) return -2;
  if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

  const size_t vf_bytes = (size_t)vertices * sizeof(float);
  const size_t ci_bytes = (size_t)contours * sizeof(int32_t);
  const size_t total_bytes = vf_bytes * 2 + ci_bytes * 2;
  const uint32_t off = fl_tile_arena_alloc(e, total_bytes);
  if (off == UINT32_MAX) return -2;

  uint8_t *dst_p = e->arena + off;
  memcpy(dst_p, x, vf_bytes);
  memcpy(dst_p + vf_bytes, y, vf_bytes);
  memcpy(dst_p + vf_bytes * 2, start, ci_bytes);
  memcpy(dst_p + vf_bytes * 2 + ci_bytes, end, ci_bytes);

  const uint32_t idx = e->cmd_count++;
  FLStreamCmd *c = e->cmds + idx;
  c->kind = FL_CMD_POLY;
  c->odd = (uint8_t)(odd != 0);
  c->closing = 0;
  c->cap_join = 0;
  c->color = color;
  c->x0 = x0;
  c->y0 = y0;
  c->x1 = x1;
  c->y1 = y1;
  c->vertices = vertices;
  c->contours = contours;
  c->data_off = off;

  if (do_hash) {
    FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)c->odd << 8) | FL_CMD_POLY);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
    fl_h128_bytes(&h, dst_p, total_bytes);
    e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

FL_EXPORT int32_t fl_tile_push_bezier(
    void *tile_state,
    const float *pts, int32_t count, int32_t closing_curve,
    double ma, double mb, double mc, double md, double mtx, double mty,
    double flatness_sq, int32_t odd,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, uint32_t color) {
  FLTileEngine *e = tile_state;
  if (!e || !pts || count < 1 || count > 128 ||
      !fl_tile_isfinite(ma) || !fl_tile_isfinite(mb) || !fl_tile_isfinite(mc) ||
      !fl_tile_isfinite(md) || !fl_tile_isfinite(mtx) || !fl_tile_isfinite(mty) ||
      !fl_tile_isfinite(flatness_sq) || flatness_sq < 0.0) {
    return -2;
  }
  const int32_t pt_floats = count * 6;
  if (!fl_tile_f32_all_finite(pts, pt_floats)) return -2;
  if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;
  if (FL_TILE_UNLIKELY(e->prof != NULL)) {
    e->prof[FL_TPROF_CALLS_BEZIER_SOLID]++;
    if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
    else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
  }

  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;
  if (!fl_tile_ensure_cmds(e, 1)) return -2;
  if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

  const size_t total_bytes = (size_t)pt_floats * sizeof(float);
  const uint32_t off = fl_tile_arena_alloc(e, total_bytes);
  if (off == UINT32_MAX) return -2;

  uint8_t *dst_p = e->arena + off;
  memcpy(dst_p, pts, total_bytes);

  const uint32_t idx = e->cmd_count++;
  FLStreamCmd *c = e->cmds + idx;
  c->kind = FL_CMD_BEZIER;
  c->odd = (uint8_t)(odd != 0);
  c->closing = (uint8_t)(closing_curve != 0);
  c->cap_join = 0;
  c->color = color;
  c->x0 = x0;
  c->y0 = y0;
  c->x1 = x1;
  c->y1 = y1;
  c->vertices = count;
  c->contours = 0;
  c->data_off = off;
  c->ma = ma;
  c->mb = mb;
  c->mc = mc;
  c->md = md;
  c->mtx = mtx;
  c->mty = mty;
  c->param0 = flatness_sq;

  if (do_hash) {
    FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)c->closing << 16) |
                               ((uint64_t)c->odd << 8) | FL_CMD_BEZIER);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
    fl_h128_u64(&h, (uint64_t)(uint32_t)count);
    fl_h128_dbl(&h, ma);
    fl_h128_dbl(&h, mb);
    fl_h128_dbl(&h, mc);
    fl_h128_dbl(&h, md);
    fl_h128_dbl(&h, mtx);
    fl_h128_dbl(&h, mty);
    fl_h128_dbl(&h, flatness_sq);
    fl_h128_bytes(&h, dst_p, total_bytes);
    e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

FL_EXPORT int32_t fl_tile_push_stroke(
    void *tile_state,
    const float *sx, const float *sy, int32_t vertices, const int32_t *starts,
    const int32_t *ends, const uint8_t *closed, int32_t contours, double hw,
    int32_t cap, int32_t join, double miter, double flatness,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, uint32_t color) {
  FLTileEngine *e = tile_state;
  if (!e || !sx || !sy || !starts || !ends || !closed ||
      vertices < 1 || vertices > 1024 || contours < 1 || contours > 128 ||
      !fl_tile_validate_contours(starts, ends, contours, vertices) ||
      !fl_tile_isfinite(hw) || hw <= 0.0 ||
      !fl_tile_isfinite(miter) || !fl_tile_isfinite(flatness) ||
      !fl_tile_isfinite(ma) || !fl_tile_isfinite(mb) || !fl_tile_isfinite(mc) ||
      !fl_tile_isfinite(md) || !fl_tile_isfinite(mtx) || !fl_tile_isfinite(mty)) {
    return -2;
  }
  if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;
  if (FL_TILE_UNLIKELY(e->prof != NULL)) {
    e->prof[FL_TPROF_CALLS_SOLID_BORROWED]++;
    if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
    else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
  }

  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;
  if (!fl_tile_ensure_cmds(e, 1)) return -2;
  if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

  const size_t vf_bytes = (size_t)vertices * sizeof(float);
  const size_t ci_bytes = (size_t)contours * sizeof(int32_t);
  const size_t cl_bytes = (size_t)contours;
  const size_t total_bytes = vf_bytes * 2 + ci_bytes * 2 + cl_bytes;
  const uint32_t off = fl_tile_arena_alloc(e, total_bytes);
  if (off == UINT32_MAX) return -2;

  uint8_t *dst_p = e->arena + off;
  memcpy(dst_p, sx, vf_bytes);
  memcpy(dst_p + vf_bytes, sy, vf_bytes);
  memcpy(dst_p + vf_bytes * 2, starts, ci_bytes);
  memcpy(dst_p + vf_bytes * 2 + ci_bytes, ends, ci_bytes);
  memcpy(dst_p + vf_bytes * 2 + ci_bytes * 2, closed, cl_bytes);

  const uint32_t idx = e->cmd_count++;
  FLStreamCmd *c = e->cmds + idx;
  c->kind = FL_CMD_STROKE;
  c->odd = 0;
  c->closing = 0;
  c->cap_join = (uint8_t)((cap & 0xF) | ((join & 0xF) << 4));
  c->color = color;
  c->x0 = x0;
  c->y0 = y0;
  c->x1 = x1;
  c->y1 = y1;
  c->vertices = vertices;
  c->contours = contours;
  c->data_off = off;
  c->ma = ma;
  c->mb = mb;
  c->mc = mc;
  c->md = md;
  c->mtx = mtx;
  c->mty = mty;
  c->param0 = hw;
  c->param1 = miter;
  c->param2 = flatness;

  if (do_hash) {
    FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)c->cap_join << 8) | FL_CMD_STROKE);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
    fl_h128_dbl(&h, ma);
    fl_h128_dbl(&h, mb);
    fl_h128_dbl(&h, mc);
    fl_h128_dbl(&h, md);
    fl_h128_dbl(&h, mtx);
    fl_h128_dbl(&h, mty);
    fl_h128_dbl(&h, hw);
    fl_h128_dbl(&h, miter);
    fl_h128_dbl(&h, flatness);
    fl_h128_bytes(&h, dst_p, total_bytes);
    e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

static inline void fl_tile_hash_and_check_lut(
    const uint32_t *lut, uint64_t *out_h0, uint64_t *out_h1, uint8_t *out_opaque) {
  FLHash128 lh = fl_h128_init(UINT64_C(0x475241444C555431));
  fl_h128_bytes(&lh, lut, 1024 * sizeof(uint32_t));
  uint32_t acc = 0xFF000000u;
  for (int i = 0; i < 1024; ++i) acc &= lut[i];
  *out_h0 = lh.h0;
  *out_h1 = lh.h1;
  *out_opaque = (acc >= 0xFF000000u) ? 1 : 0;
}

static int fl_tile_intern_lut(FLTileEngine *e, const uint32_t *lut,
                              int32_t lut_is_static,
                              const uint32_t **out_borrowed, uint32_t *out_idx,
                              uint64_t *out_h0, uint64_t *out_h1,
                              uint8_t *out_opaque) {
  if (lut_is_static) {
    const uint32_t n = e->static_lut_count;
    for (uint32_t i = 0; i < n; ++i) {
      if (e->static_lut_ptrs[i] == lut) {
        *out_borrowed = lut;
        *out_idx = 0;
        *out_h0 = e->static_lut_h0[i];
        *out_h1 = e->static_lut_h1[i];
        *out_opaque = e->static_lut_opaque[i];
        return 1;
      }
    }
    fl_tile_hash_and_check_lut(lut, out_h0, out_h1, out_opaque);
    if (n < 64) {
      e->static_lut_ptrs[n] = lut;
      e->static_lut_h0[n] = *out_h0;
      e->static_lut_h1[n] = *out_h1;
      e->static_lut_opaque[n] = *out_opaque;
      e->static_lut_count = n + 1;
    }
    *out_borrowed = lut;
    *out_idx = 0;
    return 1;
  }
  if (e->grad_lut_count >= e->grad_lut_cap) {
    uint32_t next = e->grad_lut_cap ? e->grad_lut_cap * 2 : 8;
    uint32_t *nl = (uint32_t *)realloc(e->grad_luts, (size_t)next * 1024 * sizeof(uint32_t));
    if (!nl) return 0;
    e->grad_luts = nl;
    e->grad_lut_cap = next;
  }
  const uint32_t idx = e->grad_lut_count++;
  uint32_t *dst_lut = e->grad_luts + (size_t)idx * 1024;
  memcpy(dst_lut, lut, 1024 * sizeof(uint32_t));
  fl_tile_hash_and_check_lut(dst_lut, out_h0, out_h1, out_opaque);
  *out_borrowed = NULL;
  *out_idx = idx;
  return 1;
}

FL_EXPORT int32_t fl_tile_push_gradient(
    void *tile_state,
    const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    const uint32_t *lut, int32_t lut_is_static, uint32_t opacity, int32_t radial,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey) {
  FLTileEngine *e = tile_state;
  if (!e || !x || !y || !start || !end || !lut ||
      vertices < 2 || contours < 1 || opacity > 255 ||
      !fl_tile_validate_contours(start, end, contours, vertices) ||
      !fl_tile_isfinite(ia) || !fl_tile_isfinite(ib) || !fl_tile_isfinite(ic) ||
      !fl_tile_isfinite(id) || !fl_tile_isfinite(itx) || !fl_tile_isfinite(ity) ||
      !fl_tile_isfinite(sx) || !fl_tile_isfinite(sy) ||
      !fl_tile_isfinite(ex) || !fl_tile_isfinite(ey)) {
    return -2;
  }
  if (opacity == 0 || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;

  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;
  if (!fl_tile_ensure_cmds(e, 1)) return -2;
  if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

  const uint32_t *borrowed_lut = NULL;
  uint32_t lut_idx = 0;
  uint64_t lut_h0 = 0, lut_h1 = 0;
  uint8_t lut_opaque = 0;
  if (!fl_tile_intern_lut(e, lut, lut_is_static, &borrowed_lut, &lut_idx,
                          &lut_h0, &lut_h1, &lut_opaque)) {
    return -2;
  }

  const size_t gp_bytes = sizeof(FLGradPayload);
  const size_t vf_bytes = (size_t)vertices * sizeof(float);
  const size_t ci_bytes = (size_t)contours * sizeof(int32_t);
  const size_t poly_bytes = vf_bytes * 2 + ci_bytes * 2;
  const uint32_t off = fl_tile_arena_alloc(e, gp_bytes + poly_bytes);
  if (off == UINT32_MAX) return -2;

  FLGradPayload gp = {
      ia, ib, ic, id, itx, ity,
      sx, sy, ex, ey,
      borrowed_lut, lut_idx, opacity, radial ? 1 : 0, lut_opaque, {0},
  };
  uint8_t *dst_p = e->arena + off;
  memcpy(dst_p, &gp, gp_bytes);
  uint8_t *poly_p = dst_p + gp_bytes;
  memcpy(poly_p, x, vf_bytes);
  memcpy(poly_p + vf_bytes, y, vf_bytes);
  memcpy(poly_p + vf_bytes * 2, start, ci_bytes);
  memcpy(poly_p + vf_bytes * 2 + ci_bytes, end, ci_bytes);

  const uint32_t idx = e->cmd_count++;
  FLStreamCmd *c = e->cmds + idx;
  c->kind = FL_CMD_GRADIENT;
  c->odd = (uint8_t)(odd != 0);
  c->closing = 0;
  c->cap_join = 0;
  c->color = opacity;
  c->x0 = x0;
  c->y0 = y0;
  c->x1 = x1;
  c->y1 = y1;
  c->vertices = vertices;
  c->contours = contours;
  c->data_off = off;

  if (do_hash) {
    FLHash128 h = fl_h128_init(((uint64_t)opacity << 32) | ((uint64_t)(radial != 0) << 16) |
                               ((uint64_t)c->odd << 8) | FL_CMD_GRADIENT);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
    fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
    fl_h128_u64(&h, lut_h0);
    fl_h128_u64(&h, lut_h1);
    fl_h128_dbl(&h, ia);
    fl_h128_dbl(&h, ib);
    fl_h128_dbl(&h, ic);
    fl_h128_dbl(&h, id);
    fl_h128_dbl(&h, itx);
    fl_h128_dbl(&h, ity);
    fl_h128_dbl(&h, sx);
    fl_h128_dbl(&h, sy);
    fl_h128_dbl(&h, ex);
    fl_h128_dbl(&h, ey);
    fl_h128_bytes(&h, poly_p, poly_bytes);
    e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

// Mark all 8x8 tiles overlapping [x0, y0, x1, y1) in bitmask `bits`.
static inline void fl_mark_rect_bits(uint64_t *bits, int32_t row_words,
                                     int32_t tx_limit, int32_t ty_limit,
                                     int32_t x0, int32_t y0, int32_t x1, int32_t y1) {
  if (x0 >= x1 || y0 >= y1) return;
  int32_t tx0 = x0 >> 3;
  int32_t tx1 = (x1 - 1) >> 3;
  int32_t ty0 = y0 >> 3;
  int32_t ty1 = (y1 - 1) >> 3;
  if (tx0 < 0) tx0 = 0;
  if (ty0 < 0) ty0 = 0;
  if (tx1 >= tx_limit) tx1 = tx_limit - 1;
  if (ty1 >= ty_limit) ty1 = ty_limit - 1;
  if (tx0 > tx1 || ty0 > ty1) return;

  if (FL_TILE_LIKELY(row_words == 1)) {
    const uint64_t xmask = fl_mask_range64(tx0, tx1);
    for (int32_t ty = ty0; ty <= ty1; ++ty) {
      bits[ty] |= xmask;
    }
  } else {
    const int32_t w0 = tx0 >> 6;
    const int32_t w1 = tx1 >> 6;
    for (int32_t ty = ty0; ty <= ty1; ++ty) {
      uint64_t *row = bits + (size_t)ty * row_words;
      for (int32_t w = w0; w <= w1; ++w) {
        const int lo = (w == w0) ? (tx0 & 63) : 0;
        const int hi = (w == w1) ? (tx1 & 63) : 63;
        row[w] |= fl_mask_range64(lo, hi);
      }
    }
  }
}

// Intersect [x0, y0, x1, y1) with `dirty_bits` and shrink to the tightest dirty
// 8x8 tile sub-bbox.
// Returns:
//   0 -> ZERO dirty tiles intersect (100% clean -> skip shape completely!)
//   1 -> PARTIAL dirty tiles intersect (sweep with dirty_bits mask)
//   2 -> ALL 8x8 tiles in tightened [x0..x1) x [y0..y1) are dirty (unmasked direct sweep!)
static inline int fl_tighten_dirty_bbox(
    const uint64_t *dirty_bits, int32_t row_words,
    int32_t tx_limit, int32_t ty_limit,
    int32_t *x0, int32_t *y0, int32_t *x1, int32_t *y1) {
  int32_t tx0 = *x0 >> 3;
  int32_t tx1 = (*x1 - 1) >> 3;
  int32_t ty0 = *y0 >> 3;
  int32_t ty1 = (*y1 - 1) >> 3;
  if (tx0 < 0) tx0 = 0;
  if (ty0 < 0) ty0 = 0;
  if (tx1 >= tx_limit) tx1 = tx_limit - 1;
  if (ty1 >= ty_limit) ty1 = ty_limit - 1;
  if (tx0 > tx1 || ty0 > ty1) return 0;

  if (FL_TILE_LIKELY(row_words == 1)) {
    const uint64_t xmask = fl_mask_range64(tx0, tx1);
    uint64_t union_x = 0;
    uint64_t inter_x = xmask;
    int32_t first_ty = -1, last_ty = -1;
    for (int32_t ty = ty0; ty <= ty1; ++ty) {
      const uint64_t m = dirty_bits[ty] & xmask;
      if (m) {
        if (first_ty < 0) first_ty = ty;
        last_ty = ty;
        union_x |= m;
      }
      inter_x &= m;
    }
    if (!union_x) return 0;
    const int32_t min_tx = fl_ctz64(union_x);
    const int32_t max_tx = 63 - fl_clz64(union_x);
    const int32_t nx0 = min_tx << 3;
    const int32_t ny0 = first_ty << 3;
    const int32_t nx1 = (max_tx + 1) << 3;
    const int32_t ny1 = (last_ty + 1) << 3;
    if (nx0 > *x0) *x0 = nx0;
    if (ny0 > *y0) *y0 = ny0;
    if (nx1 < *x1) *x1 = nx1;
    if (ny1 < *y1) *y1 = ny1;
    if (*x0 >= *x1 || *y0 >= *y1) return 0;
    if (inter_x == xmask) return 2;
    const uint64_t tight_xmask = fl_mask_range64(min_tx, max_tx);
    for (int32_t ty = first_ty; ty <= last_ty; ++ty) {
      if ((dirty_bits[ty] & tight_xmask) != tight_xmask) return 1;
    }
    return 2;
  }

  const int32_t w0 = tx0 >> 6;
  const int32_t w1 = tx1 >> 6;
  int32_t first_ty = -1, last_ty = -1;
  int32_t min_tx = tx_limit, max_tx = -1;
  int all_set = 1;
  for (int32_t ty = ty0; ty <= ty1; ++ty) {
    const uint64_t *row = dirty_bits + (size_t)ty * row_words;
    for (int32_t w = w0; w <= w1; ++w) {
      const int lo = (w == w0) ? (tx0 & 63) : 0;
      const int hi = (w == w1) ? (tx1 & 63) : 63;
      const uint64_t mask = fl_mask_range64(lo, hi);
      const uint64_t m = row[w] & mask;
      if (m != mask) all_set = 0;
      if (m) {
        if (first_ty < 0) first_ty = ty;
        last_ty = ty;
        const int32_t ltx = (w << 6) + fl_ctz64(m);
        const int32_t rtx = (w << 6) + (63 - fl_clz64(m));
        if (ltx < min_tx) min_tx = ltx;
        if (rtx > max_tx) max_tx = rtx;
      }
    }
  }
  if (first_ty < 0) return 0;
  const int32_t nx0 = min_tx << 3;
  const int32_t ny0 = first_ty << 3;
  const int32_t nx1 = (max_tx + 1) << 3;
  const int32_t ny1 = (last_ty + 1) << 3;
  if (nx0 > *x0) *x0 = nx0;
  if (ny0 > *y0) *y0 = ny0;
  if (nx1 < *x1) *x1 = nx1;
  if (ny1 < *y1) *y1 = ny1;
  if (*x0 >= *x1 || *y0 >= *y1) return 0;
  return all_set ? 2 : 1;
}

static inline int fl_all_tiles_dirty(const FLTileEngine *e) {
  const int32_t tx_cnt = e->tiles_x8, ty_cnt = e->tiles_y8;
  const int32_t rw = e->row_words;
  if (FL_TILE_LIKELY(rw == 1)) {
    const uint64_t full = fl_mask_range64(0, tx_cnt - 1);
    for (int32_t ty = 0; ty < ty_cnt; ++ty) {
      if ((e->dirty_bits[ty] & full) != full) return 0;
    }
    return 1;
  }
  const uint64_t last = fl_mask_range64(0, (tx_cnt - 1) & 63);
  for (int32_t ty = 0; ty < ty_cnt; ++ty) {
    const uint64_t *row = e->dirty_bits + (size_t)ty * rw;
    for (int32_t w = 0; w < rw - 1; ++w) {
      if (row[w] != ~UINT64_C(0)) return 0;
    }
    if ((row[rw - 1] & last) != last) return 0;
  }
  return 1;
}

// Clear only 8x8 tiles set in `dirty_bits` (coalesced contiguous runs per 8px band).
static void fl_clear_dirty_tiles(const FLTileEngine *e, uint32_t *dst,
                                 int32_t origin_x, int32_t origin_y,
                                 int32_t stride) {
  const int32_t W = e->width, H = e->height;
  const int32_t tx_cnt = e->tiles_x8, ty_cnt = e->tiles_y8;
  const int32_t rw = e->row_words;

  for (int32_t ty = 0; ty < ty_cnt; ++ty) {
    const uint64_t *drow = e->dirty_bits + (size_t)ty * rw;
    const int32_t py0 = ty << 3;
    const int32_t th = (py0 + 8 <= H) ? 8 : (H - py0);

    if (FL_TILE_LIKELY(rw == 1)) {
      uint64_t m = drow[0];
      if (!m) continue;
      if (m == fl_mask_range64(0, tx_cnt - 1) && stride == W && origin_x == 0) {
        memset(dst + (int64_t)(py0 - origin_y) * stride, 0,
               (size_t)th * (size_t)stride * sizeof(uint32_t));
        continue;
      }
      while (m) {
        const int32_t s = fl_ctz64(m);
        // Find contiguous run of 1-bits starting at s:
        const uint64_t inv = ~(m >> s);
        const int32_t len = inv ? fl_ctz64(inv) : (64 - s);
        const int32_t end_t = (s + len <= tx_cnt) ? (s + len) : tx_cnt;
        m &= ~fl_mask_range64(s, end_t - 1);
        const int32_t px0 = s << 3;
        const int32_t px1 = (end_t << 3) < W ? (end_t << 3) : W;
        const size_t nbytes = (size_t)(px1 - px0) * sizeof(uint32_t);
        uint32_t *d = dst + (int64_t)(py0 - origin_y) * stride + (px0 - origin_x);
        for (int32_t r = 0; r < th; ++r, d += stride) memset(d, 0, nbytes);
      }
    } else {
      for (int32_t w = 0; w < rw; ++w) {
        uint64_t m = drow[w];
        while (m) {
          const int32_t s = fl_ctz64(m);
          const uint64_t inv = ~(m >> s);
          const int32_t len = inv ? fl_ctz64(inv) : (64 - s);
          const int32_t t0 = (w << 6) + s;
          int32_t t1 = t0 + len;
          if (t1 > tx_cnt) t1 = tx_cnt;
          m &= ~fl_mask_range64(s, (t1 - (w << 6)) - 1);
          const int32_t px0 = t0 << 3;
          const int32_t px1 = (t1 << 3) < W ? (t1 << 3) : W;
          const size_t nbytes = (size_t)(px1 - px0) * sizeof(uint32_t);
          uint32_t *d = dst + (int64_t)(py0 - origin_y) * stride + (px0 - origin_x);
          for (int32_t r = 0; r < th; ++r, d += stride) memset(d, 0, nbytes);
        }
      }
    }
  }
}

// Sync `dst` <-> `prev_fb` when temporalReuseDst == false:
// - Clean tiles (dirty == 0): copy prev_fb -> dst
// - Dirty tiles (dirty == 1): copy dst -> prev_fb
static void fl_sync_prev_fb(const FLTileEngine *e, uint32_t *dst,
                            int32_t origin_x, int32_t origin_y,
                            int32_t stride) {
  const int32_t W = e->width, H = e->height;
  const int32_t tx_cnt = e->tiles_x8, ty_cnt = e->tiles_y8;
  const int32_t rw = e->row_words;
  const int packed = (stride == W && origin_x == 0 && origin_y == 0);
  const uint64_t full_w1 = (rw == 1) ? fl_mask_range64(0, tx_cnt - 1) : 0;

  for (int32_t ty = 0; ty < ty_cnt; ++ty) {
    const uint64_t *drow = e->dirty_bits + (size_t)ty * rw;
    const int32_t py0 = ty << 3;
    const int32_t th = (py0 + 8 <= H) ? 8 : (H - py0);

    if (FL_TILE_LIKELY(rw == 1 && packed)) {
      const uint64_t dm = drow[0] & full_w1;
      uint32_t *d_band = dst + (size_t)py0 * W;
      uint32_t *p_band = e->prev_fb + (size_t)py0 * W;
      if (dm == 0) {
        memcpy(d_band, p_band, (size_t)th * (size_t)W * sizeof(uint32_t));
        continue;
      }
      if (dm == full_w1) {
        memcpy(p_band, d_band, (size_t)th * (size_t)W * sizeof(uint32_t));
        continue;
      }
    }

    for (int32_t tx = 0; tx < tx_cnt; ++tx) {
      const int is_dirty = (drow[tx >> 6] >> (tx & 63)) & 1u;
      int32_t tx_end = tx + 1;
      while (tx_end < tx_cnt &&
             (((drow[tx_end >> 6] >> (tx_end & 63)) & 1u) == (uint64_t)is_dirty)) {
        tx_end++;
      }
      const int32_t px0 = tx << 3;
      const int32_t px1 = (tx_end << 3) < W ? (tx_end << 3) : W;
      const size_t nbytes = (size_t)(px1 - px0) * sizeof(uint32_t);
      uint32_t *d = dst + (int64_t)(py0 - origin_y) * stride + (px0 - origin_x);
      uint32_t *p = e->prev_fb + (size_t)py0 * W + px0;
      if (is_dirty) {
        for (int32_t r = 0; r < th; ++r, d += stride, p += W) memcpy(p, d, nbytes);
      } else {
        for (int32_t r = 0; r < th; ++r, d += stride, p += W) memcpy(d, p, nbytes);
      }
      tx = tx_end - 1;
    }
  }
}

static inline const FLStaticGeomEntry *fl_static_geom_find(
    const FLTileEngine *e, uint64_t geom_id) {
  if (!e->static_geoms || geom_id == 0) return NULL;
  uint32_t slot = (uint32_t)((geom_id * UINT64_C(0x9e3779b97f4a7c15)) >> 55) &
                  (FL_STATIC_GEOM_SLOTS - 1);
  for (uint32_t probe = 0; probe < FL_STATIC_GEOM_SLOTS; ++probe) {
    const FLStaticGeomEntry *ent = e->static_geoms + slot;
    if (ent->geom_id == geom_id) return ent;
    if (ent->geom_id == 0) return NULL;
    slot = (slot + 1) & (FL_STATIC_GEOM_SLOTS - 1);
  }
  return NULL;
}

FL_EXPORT uint8_t *fl_tile_batch_ptr(void *state, uint32_t min_bytes) {
  FLTileEngine *e = state;
  if (!e) return NULL;
  if (min_bytes < 65536) min_bytes = 65536;
  if (min_bytes > 0x80000000u) return NULL;
  if (min_bytes <= e->batch_cap) return e->batch_buf;
  uint32_t ncap = e->batch_cap ? e->batch_cap : 65536;
  while (ncap < min_bytes) ncap <<= 1;
  uint8_t *nb = (uint8_t *)realloc(e->batch_buf, (size_t)ncap);
  if (!nb) return NULL;
  e->batch_buf = nb;
  e->batch_cap = ncap;
  return e->batch_buf;
}

// Register an immutable polyline once into `e->static_arena`.
// Returns: 1 = registered/present, 2 = cache reset then registered, 0 = failed.
FL_EXPORT int32_t fl_tile_register_static_geom(
    void *state, uint64_t geom_id,
    const float *x, const float *y,
    const int32_t *start, const int32_t *end,
    int32_t vertices, int32_t contours) {
  FLTileEngine *e = state;
  if (!e || geom_id == 0 || !x || !y || !start || !end ||
      vertices < 2 || contours < 1 ||
      !fl_tile_validate_contours(start, end, contours, vertices)) {
    return 0;
  }
  if (fl_static_geom_find(e, geom_id) != NULL) return 1;

  const size_t vf_bytes = (size_t)vertices * sizeof(float);
  const size_t ci_bytes = (size_t)contours * sizeof(int32_t);
  const size_t total_bytes = vf_bytes * 2 + ci_bytes * 2;
  const size_t aligned_bytes = (total_bytes + 7u) & ~(size_t)7u;

  if (!e->static_geoms) {
    e->static_geoms = (FLStaticGeomEntry *)calloc(
        FL_STATIC_GEOM_SLOTS, sizeof(FLStaticGeomEntry));
    if (!e->static_geoms) return 0;
  }
  if (e->static_geom_count >= 480 ||
      e->static_arena_used + aligned_bytes > (size_t)(8 * 1024 * 1024)) {
    return 0;
  }

  const size_t need = e->static_arena_used + aligned_bytes;
  if (need > e->static_arena_cap) {
    size_t ncap = e->static_arena_cap ? e->static_arena_cap : 65536;
    while (ncap < need) ncap <<= 1;
    uint8_t *na = (uint8_t *)realloc(e->static_arena, ncap);
    if (!na) return 0;
    e->static_arena = na;
    e->static_arena_cap = ncap;
  }

  const uint32_t off = (uint32_t)e->static_arena_used;
  e->static_arena_used = need;
  uint8_t *dst_p = e->static_arena + off;
  memcpy(dst_p, x, vf_bytes);
  memcpy(dst_p + vf_bytes, y, vf_bytes);
  memcpy(dst_p + vf_bytes * 2, start, ci_bytes);
  memcpy(dst_p + vf_bytes * 2 + ci_bytes, end, ci_bytes);

  uint32_t slot = (uint32_t)((geom_id * UINT64_C(0x9e3779b97f4a7c15)) >> 55) &
                  (FL_STATIC_GEOM_SLOTS - 1);
  while (e->static_geoms[slot].geom_id != 0) {
    slot = (slot + 1) & (FL_STATIC_GEOM_SLOTS - 1);
  }
  e->static_geoms[slot] = (FLStaticGeomEntry){geom_id, off, vertices, contours};
  e->static_geom_count++;
  return 1;
}

static inline void fl_exec_cmd(
    void *dense_state, FLTileEngine *e, const FLStreamCmd *c,
    int32_t ax0, int32_t ay0, int32_t ax1, int32_t ay1,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *edge_ns, int64_t *sweep_ns, int do_time) {
  const uint8_t kind = c->kind & 0x7Fu;
  if (kind == FL_CMD_POLY_XFORM_STATIC) {
    const uint8_t *base = e->static_arena + c->data_off;
    const size_t vf = (size_t)c->vertices * sizeof(float);
    const size_t ci = (size_t)c->contours * sizeof(int32_t);
    const float *x = (const float *)base;
    const float *y = (const float *)(base + vf);
    const int32_t *s = (const int32_t *)(base + vf * 2);
    const int32_t *en = (const int32_t *)(base + vf * 2 + ci);
    fl_dense_exec_poly_xform(
        dense_state, x, y, s, en, c->contours,
        c->ma, c->mb, c->mc, c->md, c->mtx, c->mty,
        ax0, ay0, ax1, ay1, c->odd, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
    return;
  }
  const uint8_t *base =
      ((c->kind & 0x80u) ? e->batch_buf : e->arena) + c->data_off;
  if (kind == FL_CMD_POLY_XFORM) {
    const size_t vf = (size_t)c->vertices * sizeof(float);
    const size_t ci = (size_t)c->contours * sizeof(int32_t);
    const float *x = (const float *)base;
    const float *y = (const float *)(base + vf);
    const int32_t *s = (const int32_t *)(base + vf * 2);
    const int32_t *en = (const int32_t *)(base + vf * 2 + ci);
    fl_dense_exec_poly_xform(
        dense_state, x, y, s, en, c->contours,
        c->ma, c->mb, c->mc, c->md, c->mtx, c->mty,
        ax0, ay0, ax1, ay1, c->odd, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
  } else if (kind == FL_CMD_POLY) {
    const size_t vf = (size_t)c->vertices * sizeof(float);
    const size_t ci = (size_t)c->contours * sizeof(int32_t);
    const float *x = (const float *)base;
    const float *y = (const float *)(base + vf);
    const int32_t *s = (const int32_t *)(base + vf * 2);
    const int32_t *en = (const int32_t *)(base + vf * 2 + ci);
    fl_dense_exec_poly(
        dense_state, x, y, s, en, c->contours,
        ax0, ay0, ax1, ay1, c->odd, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
  } else if (kind == FL_CMD_BEZIER) {
    const float *pts = (const float *)base;
    fl_dense_exec_bezier(
        dense_state, pts, c->vertices, c->closing,
        c->ma, c->mb, c->mc, c->md, c->mtx, c->mty, c->param0,
        ax0, ay0, ax1, ay1, c->odd, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
  } else if (kind == FL_CMD_STROKE) {
    if (!fl_tile_ensure_stroke_scratch(e, c->vertices)) return;
    const int64_t ts0 = do_time ? fl_tile_now_ns() : 0;
    const size_t vf = (size_t)c->vertices * sizeof(float);
    const size_t ci = (size_t)c->contours * sizeof(int32_t);
    const float *sx = (const float *)base;
    const float *sy = (const float *)(base + vf);
    const int32_t *starts = (const int32_t *)(base + vf * 2);
    const int32_t *ends = (const int32_t *)(base + vf * 2 + ci);
    const uint8_t *closed = base + vf * 2 + ci * 2;
    const int64_t packed = fl_expand_stroke(
        sx, sy, c->vertices, starts, ends, closed, c->contours,
        c->param0, c->cap_join & 0xF, (c->cap_join >> 4) & 0xF,
        c->param1, c->param2, e->stroke_scratch,
        e->stroke_out_x, e->stroke_out_y, e->stroke_out_vcap,
        e->stroke_out_s, e->stroke_out_e, e->stroke_out_ccap);
    if (do_time) *edge_ns += (fl_tile_now_ns() - ts0);
    if (packed <= 0) return;
    const int32_t out_contours = (int32_t)(packed >> 32);
    if (out_contours <= 0) return;
    fl_dense_exec_poly_xform(
        dense_state, e->stroke_out_x, e->stroke_out_y,
        e->stroke_out_s, e->stroke_out_e, out_contours,
        c->ma, c->mb, c->mc, c->md, c->mtx, c->mty,
        ax0, ay0, ax1, ay1, 0, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
  } else if (kind == FL_CMD_BEZIER_STROKE) {
    if (!e->stroke_in_x) {
      e->stroke_in_x = (float *)malloc(1024 * sizeof(float));
      e->stroke_in_y = (float *)malloc(1024 * sizeof(float));
      if (!e->stroke_in_x || !e->stroke_in_y) return;
    }
    const int64_t ts0 = do_time ? fl_tile_now_ns() : 0;
    const float *pts = (const float *)base;
    const double flatness = c->param2;
    const int32_t nv = fl_flatten_bezier(
        pts, c->vertices, c->closing,
        e->stroke_in_x, e->stroke_in_y, 0, 1024,
        flatness * flatness, 0, 1.0, 0.0, 0.0, 1.0, 0.0, 0.0);
    if (nv < 1 || nv > 1024) {
      if (do_time) *edge_ns += (fl_tile_now_ns() - ts0);
      return;
    }
    if (!fl_tile_ensure_stroke_scratch(e, nv)) {
      if (do_time) *edge_ns += (fl_tile_now_ns() - ts0);
      return;
    }
    const int32_t s0 = 0;
    const int32_t e0 = nv;
    const uint8_t cl0 = c->closing;
    const int64_t packed = fl_expand_stroke(
        e->stroke_in_x, e->stroke_in_y, nv, &s0, &e0, &cl0, 1,
        c->param0, c->cap_join & 0xF, (c->cap_join >> 4) & 0xF,
        c->param1, flatness, e->stroke_scratch,
        e->stroke_out_x, e->stroke_out_y, e->stroke_out_vcap,
        e->stroke_out_s, e->stroke_out_e, e->stroke_out_ccap);
    if (do_time) *edge_ns += (fl_tile_now_ns() - ts0);
    if (packed <= 0) return;
    const int32_t out_contours = (int32_t)(packed >> 32);
    if (out_contours <= 0) return;
    fl_dense_exec_poly_xform(
        dense_state, e->stroke_out_x, e->stroke_out_y,
        e->stroke_out_s, e->stroke_out_e, out_contours,
        c->ma, c->mb, c->mc, c->md, c->mtx, c->mty,
        ax0, ay0, ax1, ay1, 0, c->color,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        edge_ns, sweep_ns, do_time);
  } else if (kind == FL_CMD_GRADIENT) {
    FLGradPayload gp;
    memcpy(&gp, base, sizeof(FLGradPayload));
    const uint8_t *poly_p = base + sizeof(FLGradPayload);
    const size_t vf = (size_t)c->vertices * sizeof(float);
    const size_t ci = (size_t)c->contours * sizeof(int32_t);
    const float *x = (const float *)poly_p;
    const float *y = (const float *)(poly_p + vf);
    const int32_t *s = (const int32_t *)(poly_p + vf * 2);
    const int32_t *en = (const int32_t *)(poly_p + vf * 2 + ci);
    const uint32_t *lut =
        gp.borrowed_lut ? gp.borrowed_lut : (e->grad_luts + (size_t)gp.lut_idx * 1024);
    fl_dense_exec_poly_gradient(
        dense_state, x, y, s, en, c->contours,
        ax0, ay0, ax1, ay1, c->odd,
        lut, gp.opacity, gp.radial, gp.lut_opaque,
        gp.ia, gp.ib, gp.ic, gp.id, gp.itx, gp.ity,
        gp.sx, gp.sy, gp.ex, gp.ey,
        dst, dst_len, origin_x, origin_y, stride, dirty_bits, dirty_words,
        &e->grad_spans, &e->grad_span_cap,
        edge_ns, sweep_ns, do_time);
  }
}

FL_EXPORT void fl_tile_flush(
    void *dense_state, void *tile_state, uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride,
    int32_t load_dst_backdrop, int32_t is_final_flush) {
  FLTileEngine *e = tile_state;
  if (!dense_state || !e || !dst || dst_len <= 0 || stride <= 0) return;

  const int32_t W = e->width, H = e->height;
  if (W <= 0 || H <= 0 || origin_x > 0 || origin_y > 0 ||
      (int64_t)W - origin_x > stride ||
      (int64_t)(H - 1 - origin_y) * stride + ((int64_t)W - origin_x) > dst_len) {
    return;
  }

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  int64_t edge_ns = 0;
  int64_t sweep_ns = 0;

  const int32_t tx_cnt = e->tiles_x8, ty_cnt = e->tiles_y8;
  const int32_t rw = e->row_words;
  const int32_t nwords = ty_cnt * rw;
  const int use_temporal =
      e->temporal_mode && e->prev_valid && !load_dst_backdrop && is_final_flush &&
      !e->frame_dirty_mid;
  const int save_temporal =
      e->temporal_mode && is_final_flush && !load_dst_backdrop && !e->frame_dirty_mid;
  int all_dirty = 0;

  if (!load_dst_backdrop) {
    if (use_temporal) {
      // --- PRE-RASTERIZATION SCENE-DIFF (128-bit command signatures) ---
      const int64_t td0 = do_time ? fl_tile_now_ns() : 0;
      memset(e->dirty_bits, 0, (size_t)nwords * sizeof(uint64_t));

      const uint32_t prev_n = e->prev_sig_count;
      const uint32_t cur_n = e->cmd_count;
      const uint32_t min_n = prev_n < cur_n ? prev_n : cur_n;
      const FLCmdSig *ps = e->prev_sigs;
      const FLCmdSig *cs = e->cur_sigs;

      uint32_t p = 0;
      while (p < min_n && ps[p].h0 == cs[p].h0 && ps[p].h1 == cs[p].h1) p++;
      uint32_t s = 0;
      while (s < min_n - p &&
             ps[prev_n - 1 - s].h0 == cs[cur_n - 1 - s].h0 &&
             ps[prev_n - 1 - s].h1 == cs[cur_n - 1 - s].h1) {
        s++;
      }

      if (p == prev_n && p == cur_n) {
        // IDENTICAL FRAME: 0 dirty tiles -> ZERO clear, ZERO fl_edge, ZERO sweep!
        if (!e->dst_has_prev && e->prev_fb) {
          const int64_t tc0 = do_time ? fl_tile_now_ns() : 0;
          if (stride == W && origin_x == 0 && origin_y == 0) {
            memcpy(dst, e->prev_fb, (size_t)W * (size_t)H * sizeof(uint32_t));
          } else {
            for (int32_t r = 0; r < H; ++r) {
              memcpy(dst + (int64_t)(r - origin_y) * stride - origin_x,
                     e->prev_fb + (size_t)r * W, (size_t)W * sizeof(uint32_t));
            }
          }
          if (do_time) sweep_ns += (fl_tile_now_ns() - tc0);
        }
        if (do_time) {
          edge_ns += (fl_tile_now_ns() - td0);
          e->prof[FL_TPROF_EDGE_NS] += edge_ns;
          e->prof[FL_TPROF_SWEEP_NS] += sweep_ns;
        }
        return;
      }

      if (prev_n == cur_n) {
        for (uint32_t i = p; i < cur_n - s; ++i) {
          if (ps[i].h0 != cs[i].h0 || ps[i].h1 != cs[i].h1) {
            fl_mark_rect_bits(e->dirty_bits, rw, tx_cnt, ty_cnt,
                              ps[i].x0, ps[i].y0, ps[i].x1, ps[i].y1);
            fl_mark_rect_bits(e->dirty_bits, rw, tx_cnt, ty_cnt,
                              cs[i].x0, cs[i].y0, cs[i].x1, cs[i].y1);
          }
        }
      } else {
        for (uint32_t i = p; i < prev_n - s; ++i) {
          fl_mark_rect_bits(e->dirty_bits, rw, tx_cnt, ty_cnt,
                            ps[i].x0, ps[i].y0, ps[i].x1, ps[i].y1);
        }
        for (uint32_t i = p; i < cur_n - s; ++i) {
          fl_mark_rect_bits(e->dirty_bits, rw, tx_cnt, ty_cnt,
                            cs[i].x0, cs[i].y0, cs[i].x1, cs[i].y1);
        }
      }

      all_dirty = fl_all_tiles_dirty(e);
      if (do_time) edge_ns += (fl_tile_now_ns() - td0);

      // Clear dirty tiles (or fast contiguous memset if all tiles are dirty).
      const int64_t tc0 = do_time ? fl_tile_now_ns() : 0;
      if (all_dirty) {
        if (stride == W && origin_x == 0 && origin_y == 0) {
          memset(dst, 0, (size_t)W * (size_t)H * sizeof(uint32_t));
        } else {
          for (int32_t r = 0; r < H; ++r) {
            memset(dst + (int64_t)(r - origin_y) * stride - origin_x, 0,
                   (size_t)W * sizeof(uint32_t));
          }
        }
      } else {
        fl_clear_dirty_tiles(e, dst, origin_x, origin_y, stride);
      }
      if (do_time) sweep_ns += (fl_tile_now_ns() - tc0);
    } else {
      // Fresh frame: contiguous fast clear of dst!
      const int64_t tc0 = do_time ? fl_tile_now_ns() : 0;
      if (stride == W && origin_x == 0 && origin_y == 0) {
        memset(dst, 0, (size_t)W * (size_t)H * sizeof(uint32_t));
      } else {
        for (int32_t r = 0; r < H; ++r) {
          memset(dst + (int64_t)(r - origin_y) * stride - origin_x, 0,
                 (size_t)W * sizeof(uint32_t));
        }
      }
      if (do_time) sweep_ns += (fl_tile_now_ns() - tc0);
    }

    // --- BIT-EXACT BACK-TO-FRONT SRC_OVER EXECUTION ---
    if (use_temporal && !all_dirty) {
      for (uint32_t i = 0; i < e->cmd_count; ++i) {
        const FLStreamCmd *c = e->cmds + i;
        int32_t ax0 = c->x0, ay0 = c->y0, ax1 = c->x1, ay1 = c->y1;
        const int st = fl_tighten_dirty_bbox(
            e->dirty_bits, rw, tx_cnt, ty_cnt, &ax0, &ay0, &ax1, &ay1);
        if (st == 0) {
          // 100% CLEAN -> SKIPPED BEFORE fl_edge / fl_bezier / fl_expand_stroke!
          continue;
        }
        if (st == 2) {
          // Every 8x8 tile in tightened bbox is dirty -> pure unmasked direct sweep!
          const int32_t ex0 = (c->kind == FL_CMD_GRADIENT) ? c->x0 : ax0;
          const int32_t ex1 = (c->kind == FL_CMD_GRADIENT) ? c->x1 : ax1;
          fl_exec_cmd(dense_state, e, c, ex0, ay0, ex1, ay1,
                      dst, dst_len, origin_x, origin_y, stride,
                      (c->kind == FL_CMD_GRADIENT && (ex0 != ax0 || ex1 != ax1))
                          ? e->dirty_bits
                          : NULL,
                      (c->kind == FL_CMD_GRADIENT && (ex0 != ax0 || ex1 != ax1))
                          ? rw
                          : 0,
                      &edge_ns, &sweep_ns, do_time);
        } else {
          const int32_t ex0 = (c->kind == FL_CMD_GRADIENT) ? c->x0 : ax0;
          const int32_t ex1 = (c->kind == FL_CMD_GRADIENT) ? c->x1 : ax1;
          fl_exec_cmd(dense_state, e, c, ex0, ay0, ex1, ay1,
                      dst, dst_len, origin_x, origin_y, stride,
                      e->dirty_bits, rw, &edge_ns, &sweep_ns, do_time);
        }
      }
    } else {
      for (uint32_t i = 0; i < e->cmd_count; ++i) {
        const FLStreamCmd *c = e->cmds + i;
        fl_exec_cmd(dense_state, e, c, c->x0, c->y0, c->x1, c->y1,
                    dst, dst_len, origin_x, origin_y, stride,
                    NULL, 0, &edge_ns, &sweep_ns, do_time);
      }
    }
  } else {
    // Trailing batch on top of existing dst backdrop (after mid-frame gradient/matte):
    // Execute Back-to-Front SRC_OVER directly into dst (100% bit-exact!).
    for (uint32_t i = 0; i < e->cmd_count; ++i) {
      const FLStreamCmd *c = e->cmds + i;
      fl_exec_cmd(dense_state, e, c, c->x0, c->y0, c->x1, c->y1,
                  dst, dst_len, origin_x, origin_y, stride,
                  NULL, 0, &edge_ns, &sweep_ns, do_time);
    }
  }

  if (save_temporal) {
    if (!e->dst_has_prev && e->prev_fb) {
      const int64_t ts0 = do_time ? fl_tile_now_ns() : 0;
      if (use_temporal && !all_dirty) {
        fl_sync_prev_fb(e, dst, origin_x, origin_y, stride);
      } else {
        if (stride == W && origin_x == 0 && origin_y == 0) {
          memcpy(e->prev_fb, dst, (size_t)W * (size_t)H * sizeof(uint32_t));
        } else {
          for (int32_t r = 0; r < H; ++r) {
            memcpy(e->prev_fb + (size_t)r * W,
                   dst + (int64_t)(r - origin_y) * stride - origin_x,
                   (size_t)W * sizeof(uint32_t));
          }
        }
      }
      if (do_time) sweep_ns += (fl_tile_now_ns() - ts0);
    }
    // Zero-copy swap cur_sigs <-> prev_sigs!
    FLCmdSig *tmp_s = e->prev_sigs;
    uint32_t tmp_cap = e->prev_sig_cap;
    e->prev_sigs = e->cur_sigs;
    e->prev_sig_cap = e->cur_sig_cap;
    e->prev_sig_count = e->cmd_count;
    e->cur_sigs = tmp_s;
    e->cur_sig_cap = tmp_cap;
    e->prev_valid = 1;
  } else if (is_final_flush) {
    e->prev_valid = 0;
  }

  if (!is_final_flush) {
    e->cmd_count = 0;
    e->frame_dirty_mid = 1;
    e->arena_used = 0;
    e->grad_lut_count = 0;
  }

  if (do_time) {
    e->prof[FL_TPROF_EDGE_NS] += edge_ns;
    e->prof[FL_TPROF_SWEEP_NS] += sweep_ns;
  }
}

static int32_t fl_tile_submit_batch_impl(void *tile_state, uint32_t bytes,
                                         int zero_copy) {
  FLTileEngine *e = tile_state;
  if (!e || !e->batch_buf || bytes == 0 || bytes > e->batch_cap) return 0;

  const int do_time = FL_TILE_UNLIKELY(e->prof != NULL) && (e->prof[FL_TPROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_tile_now_ns() : 0;
  const int do_hash = e->temporal_mode && !e->frame_dirty_mid;

  const uint8_t *p = e->batch_buf;
  const uint8_t *const end = p + bytes;

  while (p + 8 <= end) {
    uint32_t w0, color;
    memcpy(&w0, p, 4);
    memcpy(&color, p + 4, 4);
    const uint8_t kind = (uint8_t)(w0 & 0xFFu);

    if (kind == FL_CMD_POLY_XFORM_STATIC) {
      if (FL_TILE_UNLIKELY(p + 80 > end)) return -2;
      int32_t x0, y0, x1, y1;
      uint64_t geom_id;
      double m[6];
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&geom_id, p + 24, 8);
      memcpy(m, p + 32, 48);
      p += 80;
      if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      if (FL_TILE_UNLIKELY(!fl_tile_isfinite(m[0]) || !fl_tile_isfinite(m[1]) ||
                           !fl_tile_isfinite(m[2]) || !fl_tile_isfinite(m[3]) ||
                           !fl_tile_isfinite(m[4]) || !fl_tile_isfinite(m[5]))) {
        return -2;
      }
      const FLStaticGeomEntry *ge = fl_static_geom_find(e, geom_id);
      if (FL_TILE_UNLIKELY(!ge)) return -2;
      if (FL_TILE_UNLIKELY(e->prof != NULL)) {
        e->prof[FL_TPROF_CALLS_XFORM_SOLID]++;
        if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
        else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
      }
      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;

      const uint8_t odd = (uint8_t)((w0 >> 8) & 1u);
      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = FL_CMD_POLY_XFORM_STATIC;
      c->odd = odd;
      c->closing = 0;
      c->cap_join = 0;
      c->color = color;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = ge->vertices;
      c->contours = ge->contours;
      c->data_off = ge->data_off;
      c->ma = m[0]; c->mb = m[1]; c->mc = m[2];
      c->md = m[3]; c->mtx = m[4]; c->mty = m[5];

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)odd << 8) | FL_CMD_POLY_XFORM);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, geom_id);
        fl_h128_dbl(&h, m[0]); fl_h128_dbl(&h, m[1]); fl_h128_dbl(&h, m[2]);
        fl_h128_dbl(&h, m[3]); fl_h128_dbl(&h, m[4]); fl_h128_dbl(&h, m[5]);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else if (kind == FL_CMD_BEZIER) {
      if (FL_TILE_UNLIKELY(p + 88 > end)) return -2;
      int32_t x0, y0, x1, y1, count;
      double m[7];
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&count, p + 24, 4);
      memcpy(m, p + 32, 56);
      const uint8_t *pts_p = p + 88;
      if (FL_TILE_UNLIKELY(count < 1 || count > 128)) return -2;
      const size_t total_bytes = (size_t)count * 6u * sizeof(float);
      const size_t rec_bytes = 88u + ((total_bytes + 7u) & ~(size_t)7u);
      if (FL_TILE_UNLIKELY(p + rec_bytes > end)) return -2;
      p += rec_bytes;

      if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      if (FL_TILE_UNLIKELY(!fl_tile_f32_all_finite((const float *)pts_p, count * 6))) {
        return -2;
      }
      if (FL_TILE_UNLIKELY(e->prof != NULL)) {
        e->prof[FL_TPROF_CALLS_BEZIER_SOLID]++;
        if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
        else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
      }
      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;
      uint32_t off;
      const uint8_t *hash_p;
      uint8_t cmd_kind;
      if (zero_copy) {
        off = (uint32_t)(pts_p - e->batch_buf);
        hash_p = pts_p;
        cmd_kind = (uint8_t)(FL_CMD_BEZIER | 0x80u);
      } else {
        off = fl_tile_arena_alloc(e, total_bytes);
        if (off == UINT32_MAX) return -2;
        uint8_t *dst_p = e->arena + off;
        memcpy(dst_p, pts_p, total_bytes);
        hash_p = dst_p;
        cmd_kind = FL_CMD_BEZIER;
      }

      const uint8_t odd = (uint8_t)((w0 >> 8) & 1u);
      const uint8_t closing = (uint8_t)((w0 >> 16) & 1u);
      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = cmd_kind;
      c->odd = odd;
      c->closing = closing;
      c->cap_join = 0;
      c->color = color;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = count;
      c->contours = 0;
      c->data_off = off;
      c->ma = m[0]; c->mb = m[1]; c->mc = m[2];
      c->md = m[3]; c->mtx = m[4]; c->mty = m[5];
      c->param0 = m[6];

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)closing << 16) |
                                   ((uint64_t)odd << 8) | FL_CMD_BEZIER);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, (uint64_t)(uint32_t)count);
        fl_h128_dbl(&h, m[0]); fl_h128_dbl(&h, m[1]); fl_h128_dbl(&h, m[2]);
        fl_h128_dbl(&h, m[3]); fl_h128_dbl(&h, m[4]); fl_h128_dbl(&h, m[5]);
        fl_h128_dbl(&h, m[6]);
        fl_h128_bytes(&h, hash_p, total_bytes);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else if (kind == FL_CMD_STROKE) {
      if (FL_TILE_UNLIKELY(p + 104 > end)) return -2;
      int32_t x0, y0, x1, y1, vertices, contours;
      double m[9];
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&vertices, p + 24, 4);
      memcpy(&contours, p + 28, 4);
      memcpy(m, p + 32, 72);
      const uint8_t *pay = p + 104;
      // A one-vertex contour can still draw a round or square cap.
      if (FL_TILE_UNLIKELY(vertices < 1 || contours < 1)) return -2;
      const size_t total_bytes = (size_t)vertices * 8u + (size_t)contours * 9u;
      const size_t rec_bytes = 104u + ((total_bytes + 7u) & ~(size_t)7u);
      if (FL_TILE_UNLIKELY(p + rec_bytes > end)) return -2;
      {
        const int32_t *starts = (const int32_t *)(pay + (size_t)vertices * 8u);
        const int32_t *ends = starts + contours;
        if (FL_TILE_UNLIKELY(
                !fl_tile_validate_contours(starts, ends, contours, vertices))) {
          return -2;
        }
      }
      p += rec_bytes;

      if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      if (FL_TILE_UNLIKELY(e->prof != NULL)) {
        e->prof[FL_TPROF_CALLS_SOLID_BORROWED]++;
        if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
        else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
      }
      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;
      uint32_t off;
      const uint8_t *hash_p;
      uint8_t cmd_kind;
      if (zero_copy) {
        off = (uint32_t)(pay - e->batch_buf);
        hash_p = pay;
        cmd_kind = (uint8_t)(FL_CMD_STROKE | 0x80u);
      } else {
        off = fl_tile_arena_alloc(e, total_bytes);
        if (off == UINT32_MAX) return -2;
        uint8_t *dst_p = e->arena + off;
        memcpy(dst_p, pay, total_bytes);
        hash_p = dst_p;
        cmd_kind = FL_CMD_STROKE;
      }

      const uint8_t cap_join = (uint8_t)((w0 >> 8) & 0xFFu);
      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = cmd_kind;
      c->odd = 0;
      c->closing = 0;
      c->cap_join = cap_join;
      c->color = color;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = vertices;
      c->contours = contours;
      c->data_off = off;
      c->ma = m[0]; c->mb = m[1]; c->mc = m[2];
      c->md = m[3]; c->mtx = m[4]; c->mty = m[5];
      c->param0 = m[6]; c->param1 = m[7]; c->param2 = m[8];

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)cap_join << 8) | FL_CMD_STROKE);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
        fl_h128_dbl(&h, m[0]); fl_h128_dbl(&h, m[1]); fl_h128_dbl(&h, m[2]);
        fl_h128_dbl(&h, m[3]); fl_h128_dbl(&h, m[4]); fl_h128_dbl(&h, m[5]);
        fl_h128_dbl(&h, m[6]); fl_h128_dbl(&h, m[7]); fl_h128_dbl(&h, m[8]);
        fl_h128_bytes(&h, hash_p, total_bytes);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else if (kind == FL_CMD_POLY) {
      if (FL_TILE_UNLIKELY(p + 32 > end)) return -2;
      int32_t x0, y0, x1, y1, vertices, contours;
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&vertices, p + 24, 4);
      memcpy(&contours, p + 28, 4);
      const uint8_t *pay = p + 32;
      if (FL_TILE_UNLIKELY(vertices < 2 || contours < 1)) return -2;
      const size_t total_bytes = (size_t)vertices * 8u + (size_t)contours * 8u;
      const size_t rec_bytes = 32u + ((total_bytes + 7u) & ~(size_t)7u);
      if (FL_TILE_UNLIKELY(p + rec_bytes > end)) return -2;
      {
        const int32_t *starts = (const int32_t *)(pay + (size_t)vertices * 8u);
        const int32_t *ends = starts + contours;
        if (FL_TILE_UNLIKELY(
                !fl_tile_validate_contours(starts, ends, contours, vertices))) {
          return -2;
        }
      }
      p += rec_bytes;

      if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      if (FL_TILE_UNLIKELY(e->prof != NULL)) {
        e->prof[FL_TPROF_CALLS_SOLID_BORROWED]++;
        if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
        else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
      }
      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;
      uint32_t off;
      const uint8_t *hash_p;
      uint8_t cmd_kind;
      if (zero_copy) {
        off = (uint32_t)(pay - e->batch_buf);
        hash_p = pay;
        cmd_kind = (uint8_t)(FL_CMD_POLY | 0x80u);
      } else {
        off = fl_tile_arena_alloc(e, total_bytes);
        if (off == UINT32_MAX) return -2;
        uint8_t *dst_p = e->arena + off;
        memcpy(dst_p, pay, total_bytes);
        hash_p = dst_p;
        cmd_kind = FL_CMD_POLY;
      }

      const uint8_t odd = (uint8_t)((w0 >> 8) & 1u);
      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = cmd_kind;
      c->odd = odd;
      c->closing = 0;
      c->cap_join = 0;
      c->color = color;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = vertices;
      c->contours = contours;
      c->data_off = off;

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)odd << 8) | FL_CMD_POLY);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
        fl_h128_bytes(&h, hash_p, total_bytes);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else if (kind == FL_CMD_GRADIENT) {
      if (FL_TILE_UNLIKELY(p + 120 > end)) return -2;
      int32_t x0, y0, x1, y1, vertices, contours;
      uint64_t lut_addr;
      double g[10];
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&vertices, p + 24, 4);
      memcpy(&contours, p + 28, 4);
      memcpy(&lut_addr, p + 32, 8);
      memcpy(g, p + 40, 80);
      const uint8_t *pay = p + 120;
      if (FL_TILE_UNLIKELY(vertices < 2 || contours < 1 || lut_addr == 0)) return -2;
      const size_t total_bytes = (size_t)vertices * 8u + (size_t)contours * 8u;
      const size_t rec_bytes = 120u + ((total_bytes + 7u) & ~(size_t)7u);
      if (FL_TILE_UNLIKELY(p + rec_bytes > end)) return -2;
      {
        const int32_t *starts = (const int32_t *)(pay + (size_t)vertices * 8u);
        const int32_t *ends = starts + contours;
        if (FL_TILE_UNLIKELY(
                !fl_tile_validate_contours(starts, ends, contours, vertices))) {
          return -2;
        }
      }
      p += rec_bytes;

      const uint32_t opacity = color;
      if (opacity == 0 || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      const uint32_t *lut = (const uint32_t *)(uintptr_t)lut_addr;
      const uint8_t odd = (uint8_t)((w0 >> 8) & 1u);
      const uint8_t radial = (uint8_t)((w0 >> 16) & 1u);

      uint64_t lut_h0 = 0, lut_h1 = 0;
      uint8_t lut_opaque = 0;
      int cached_idx = -1;
      for (uint32_t i = 0; i < e->static_lut_count; ++i) {
        if (e->static_lut_ptrs[i] == lut) {
          cached_idx = (int)i;
          break;
        }
      }
      if (cached_idx >= 0) {
        lut_h0 = e->static_lut_h0[cached_idx];
        lut_h1 = e->static_lut_h1[cached_idx];
        lut_opaque = e->static_lut_opaque[cached_idx];
      } else {
        fl_tile_hash_and_check_lut(lut, &lut_h0, &lut_h1, &lut_opaque);
        if (e->static_lut_count < 64) {
          const uint32_t s = e->static_lut_count++;
          e->static_lut_ptrs[s] = lut;
          e->static_lut_h0[s] = lut_h0;
          e->static_lut_h1[s] = lut_h1;
          e->static_lut_opaque[s] = lut_opaque;
        }
      }

      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;
      const size_t arena_bytes = sizeof(FLGradPayload) + total_bytes;
      const uint32_t off = fl_tile_arena_alloc(e, arena_bytes);
      if (off == UINT32_MAX) return -2;

      FLGradPayload gp;
      gp.ia = g[0]; gp.ib = g[1]; gp.ic = g[2];
      gp.id = g[3]; gp.itx = g[4]; gp.ity = g[5];
      gp.sx = g[6]; gp.sy = g[7]; gp.ex = g[8]; gp.ey = g[9];
      gp.borrowed_lut = lut;
      gp.lut_idx = 0;
      gp.opacity = opacity;
      gp.radial = radial;
      gp.lut_opaque = (uint8_t)(lut_opaque && opacity >= 255);
      memset(gp._pad, 0, sizeof(gp._pad));

      uint8_t *dst_p = e->arena + off;
      memcpy(dst_p, &gp, sizeof(FLGradPayload));
      uint8_t *poly_p = dst_p + sizeof(FLGradPayload);
      memcpy(poly_p, pay, total_bytes);

      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = FL_CMD_GRADIENT;
      c->odd = odd;
      c->closing = 0;
      c->cap_join = 0;
      c->color = opacity;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = vertices;
      c->contours = contours;
      c->data_off = off;

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)opacity << 32) | ((uint64_t)radial << 16) |
                                   ((uint64_t)odd << 8) | FL_CMD_GRADIENT);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)vertices << 32) | (uint32_t)contours);
        fl_h128_u64(&h, lut_h0);
        fl_h128_u64(&h, lut_h1);
        for (int k = 0; k < 10; ++k) fl_h128_dbl(&h, g[k]);
        fl_h128_bytes(&h, poly_p, total_bytes);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else if (kind == FL_CMD_BEZIER_STROKE) {
      if (FL_TILE_UNLIKELY(p + 104 > end)) return -2;
      int32_t x0, y0, x1, y1, count;
      double m[9];
      memcpy(&x0, p + 8, 4);
      memcpy(&y0, p + 12, 4);
      memcpy(&x1, p + 16, 4);
      memcpy(&y1, p + 20, 4);
      memcpy(&count, p + 24, 4);
      memcpy(m, p + 32, 72);
      const uint8_t *pts_p = p + 104;
      if (FL_TILE_UNLIKELY(count < 1 || count > 128)) return -2;
      const size_t total_bytes = (size_t)count * 6u * sizeof(float);
      const size_t rec_bytes = 104u + ((total_bytes + 7u) & ~(size_t)7u);
      if (FL_TILE_UNLIKELY(p + rec_bytes > end)) return -2;
      p += rec_bytes;

      if (!color || !fl_clip_bbox(e, &x0, &y0, &x1, &y1)) continue;
      if (FL_TILE_UNLIKELY(!fl_tile_f32_all_finite((const float *)pts_p, count * 6))) {
        return -2;
      }
      if (FL_TILE_UNLIKELY(e->prof != NULL)) {
        e->prof[FL_TPROF_CALLS_SOLID_BORROWED]++;
        if ((color >> 24) == 255) e->prof[FL_TPROF_OPAQUE_SWEEP_CALLS]++;
        else e->prof[FL_TPROF_TRANSLUCENT_SWEEP_CALLS]++;
      }
      if (!fl_tile_ensure_cmds(e, 1)) return -2;
      if (do_hash && !fl_tile_ensure_sigs(e, 1)) return -2;
      uint32_t off;
      const uint8_t *hash_p;
      uint8_t cmd_kind;
      if (zero_copy) {
        off = (uint32_t)(pts_p - e->batch_buf);
        hash_p = pts_p;
        cmd_kind = (uint8_t)(FL_CMD_BEZIER_STROKE | 0x80u);
      } else {
        off = fl_tile_arena_alloc(e, total_bytes);
        if (off == UINT32_MAX) return -2;
        uint8_t *dst_p = e->arena + off;
        memcpy(dst_p, pts_p, total_bytes);
        hash_p = dst_p;
        cmd_kind = FL_CMD_BEZIER_STROKE;
      }

      const uint8_t cap_join = (uint8_t)((w0 >> 8) & 0xFFu);
      const uint8_t closing = (uint8_t)((w0 >> 16) & 1u);
      const uint32_t idx = e->cmd_count++;
      FLStreamCmd *c = e->cmds + idx;
      c->kind = cmd_kind;
      c->odd = 0;
      c->closing = closing;
      c->cap_join = cap_join;
      c->color = color;
      c->x0 = x0; c->y0 = y0; c->x1 = x1; c->y1 = y1;
      c->vertices = count;
      c->contours = 0;
      c->data_off = off;
      c->ma = m[0]; c->mb = m[1]; c->mc = m[2];
      c->md = m[3]; c->mtx = m[4]; c->mty = m[5];
      c->param0 = m[6]; c->param1 = m[7]; c->param2 = m[8];

      if (do_hash) {
        FLHash128 h = fl_h128_init(((uint64_t)color << 32) | ((uint64_t)closing << 16) |
                                   ((uint64_t)cap_join << 8) | FL_CMD_BEZIER_STROKE);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x0 << 32) | (uint32_t)y0);
        fl_h128_u64(&h, ((uint64_t)(uint32_t)x1 << 32) | (uint32_t)y1);
        fl_h128_u64(&h, (uint64_t)(uint32_t)count);
        for (int k = 0; k < 9; ++k) fl_h128_dbl(&h, m[k]);
        fl_h128_bytes(&h, hash_p, total_bytes);
        e->cur_sigs[idx] = (FLCmdSig){h.h0, h.h1, x0, y0, x1, y1};
      }
    } else {
      return -2;
    }
  }

  if (do_time) e->prof[FL_TPROF_EDGE_NS] += (fl_tile_now_ns() - t0);
  return 0;
}

FL_EXPORT int32_t fl_tile_submit_batch(void *tile_state, uint32_t bytes) {
  return fl_tile_submit_batch_impl(tile_state, bytes, 0);
}

FL_EXPORT void fl_tile_submit_and_flush(
    void *dense_state, void *tile_state, uint32_t batch_bytes,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride,
    int32_t load_dst_backdrop, int32_t is_final_flush) {
  if (batch_bytes > 0) {
    if (fl_tile_submit_batch_impl(tile_state, batch_bytes, 1) < 0) {
      FLTileEngine *e = tile_state;
      if (e) e->frame_dirty_mid = 1;
    }
  }
  fl_tile_flush(dense_state, tile_state, dst, dst_len,
                origin_x, origin_y, stride, load_dst_backdrop, is_final_flush);
}
