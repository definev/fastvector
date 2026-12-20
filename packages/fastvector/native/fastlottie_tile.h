#ifndef FASTLOTTIE_TILE_H
#define FASTLOTTIE_TILE_H

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#if defined(__GNUC__) || defined(__clang__)
#define FL_TILE_UNLIKELY(x) __builtin_expect(!!(x), 0)
#define FL_TILE_LIKELY(x) __builtin_expect(!!(x), 1)
#else
#define FL_TILE_UNLIKELY(x) (x)
#define FL_TILE_LIKELY(x) (x)
#endif

// Must match FL_PROF_* layout in fastlottie_coverage.c.
enum {
  FL_TPROF_FLAGS = 0,
  FL_TPROF_EDGE_NS = 1,
  FL_TPROF_SWEEP_NS = 2,
  FL_TPROF_CALLS_XFORM_SOLID = 3,
  FL_TPROF_CALLS_BEZIER_SOLID = 4,
  FL_TPROF_CALLS_SOLID_BORROWED = 5,
  FL_TPROF_OPAQUE_SWEEP_CALLS = 12,
  FL_TPROF_TRANSLUCENT_SWEEP_CALLS = 13
};

enum {
  FL_CMD_POLY_XFORM = 0,
  FL_CMD_POLY = 1,
  FL_CMD_BEZIER = 2,
  FL_CMD_STROKE = 3,
  FL_CMD_GRADIENT = 4,
  FL_CMD_POLY_XFORM_STATIC = 5,
  FL_CMD_BEZIER_STROKE = 6
};

#define FL_STATIC_GEOM_SLOTS 512

typedef struct {
  uint64_t geom_id;
  uint32_t data_off;
  int32_t vertices;
  int32_t contours;
} FLStaticGeomEntry;

typedef struct {
  double ia, ib, ic, id, itx, ity;
  double sx, sy, ex, ey;
  const uint32_t *borrowed_lut;
  uint32_t lut_idx;
  uint32_t opacity;
  uint8_t radial;
  uint8_t lut_opaque;
  uint8_t _pad[6];
} FLGradPayload;

// Every command passes fl_clip_bbox before recording. Both the stream
// and its temporal signatures only store coordinates in [0, 4096].
// Keep the external batch format and all geometry arithmetic full width.
typedef struct {
  uint64_t h0;
  uint64_t h1;
  uint16_t x0, y0, x1, y1;
} FLCmdSig;

typedef struct {
  uint8_t kind;
  uint8_t odd;
  uint8_t closing;
  uint8_t cap_join; // low nibble: cap, high nibble: join
  uint32_t color;
  uint16_t x0, y0, x1, y1;
  int32_t vertices;
  int32_t contours;
  uint32_t data_off; // byte offset in arena (8-byte aligned)
  double ma, mb, mc, md, mtx, mty;
  double param0; // flatness_sq (bezier) or hw (stroke)
  double param1; // miter (stroke)
  double param2; // flatness (stroke)
} FLStreamCmd;

typedef struct {
  int32_t width, height;
  int32_t tiles_x8, tiles_y8, row_words;

  // Recorded draw command stream for current batch (flat bump-allocated arena).
  FLStreamCmd *cmds;
  uint32_t cmd_count, cmd_cap;
  int32_t frame_dirty_mid;

  uint8_t *arena;
  size_t arena_used, arena_cap;

  // 8x8 dirty tile bitmask (1 bit per 8x8 tile, row-major [tiles_y8 * row_words]).
  // For width <= 512, row_words == 1 -> entire row fits in ONE uint64_t!
  uint64_t *dirty_bits;
  int32_t bits_cap;

  // Pre-rasterization Temporal Scene-Diff state (Phase 3).
  int32_t temporal_mode;
  int32_t dst_has_prev;
  int32_t prev_valid;
  int32_t prev_w, prev_h;

  FLCmdSig *cur_sigs;
  uint32_t cur_sig_cap;
  FLCmdSig *prev_sigs;
  uint32_t prev_sig_count, prev_sig_cap;

  uint32_t *prev_fb;
  int32_t prev_fb_cap;

  // Reusable native scratch buffers for deferred stroke expansion.
  float *stroke_in; // One allocation for both 1024-element columns.
  double *stroke_scratch;
  int32_t stroke_scratch_cap;
  float *stroke_out_x;
  float *stroke_out_y;
  int32_t stroke_out_vcap;
  int32_t *stroke_out_s;
  int32_t *stroke_out_e;
  int32_t stroke_out_ccap;

  // Persistent static LUT metadata cache (cleared on invalidate_temporal / aggressive trim).
  // Pointers borrow Dart's _staticGradientLuts NativePixelBuffers, which flush & invalidate
  // this cache before any disposal or eviction.
  const uint32_t *static_lut_ptrs[64];
  uint64_t static_lut_h0[64];
  uint64_t static_lut_h1[64];
  uint8_t static_lut_opaque[64];
  uint32_t static_lut_count;

  // Per-frame dynamic (copied) 1024-entry gradient LUT pool & reusable span scratch.
  uint32_t *grad_luts;       // grad_lut_cap * 1024 uint32_t
  uint32_t grad_lut_count, grad_lut_cap;
  int32_t *grad_spans;       // grad_span_cap * 2 int32_t
  int32_t grad_span_cap;

  // Persistent static polyline geometry cache (zero per-frame memcpy/hash).
  FLStaticGeomEntry *static_geoms;
  uint8_t *static_arena;
  size_t static_arena_used, static_arena_cap;
  uint32_t static_geom_count;

  // Shared native command batch buffer written directly from Dart (1 FFI call/frame).
  uint8_t *batch_buf;
  uint32_t batch_cap;

  int64_t *prof;
} FLTileEngine;

#endif // FASTLOTTIE_TILE_H
