#include <math.h>
#include <stdint.h>
#include <stdlib.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#define FV_HAS_NEON 1
#else
#define FV_HAS_NEON 0
#endif

#ifndef FL_EXPORT
#if defined(_WIN32)
#define FL_EXPORT __declspec(dllexport)
#else
#define FL_EXPORT __attribute__((visibility("default")))
#endif
#endif

// ---- Bundled stb_image codec (MIT / Public Domain) -------------------------
// Restricted to memory-only PNG, JPEG, BMP, GIF decoding with pre-decode
// dimension/pixel budget validation.
#define STBI_NO_STDIO
#define STBI_NO_FAILURE_STRINGS
#define STBI_ONLY_PNG
#define STBI_ONLY_JPEG
#define STBI_ONLY_BMP
#define STBI_ONLY_GIF
#define STBI_ASSERT(x) ((void)0)
#define STB_IMAGE_IMPLEMENTATION

#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wsign-compare"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#pragma GCC diagnostic ignored "-Wshift-negative-value"
#if defined(__clang__)
#pragma GCC diagnostic ignored "-Wc23-extensions"
#endif
#endif

#include "stb_image.h"

#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif

// ---- Pixel math helpers (premultiplied BGRA8888: 0xAARRGGBB little-endian) -

static inline uint32_t fv_scale_premul255(uint32_t px, uint32_t alpha255) {
  if (alpha255 >= 255u) return px;
  if (alpha255 == 0u || px == 0u) return 0u;
  uint32_t rb = (px & 0x00FF00FFu) * alpha255 + 0x00800080u;
  rb = ((rb + ((rb >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
  uint32_t ag = ((px >> 8) & 0x00FF00FFu) * alpha255 + 0x00800080u;
  ag = ((ag + ((ag >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
  return rb | (ag << 8);
}

static inline uint32_t fv_blend_src_over(uint32_t dst, uint32_t src) {
  uint32_t sa = src >> 24;
  if (sa == 0u) return dst;
  if (sa == 255u) return src;
  uint32_t inv = 255u - sa;
  uint32_t rb = (dst & 0x00FF00FFu) * inv + 0x00800080u;
  rb = ((rb + ((rb >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
  uint32_t ag = ((dst >> 8) & 0x00FF00FFu) * inv + 0x00800080u;
  ag = ((ag + ((ag >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
  return src + (rb | (ag << 8));
}

static inline uint32_t fv_lerp_premul256(uint32_t a, uint32_t b, uint32_t t) {
  if (t == 0u || a == b) return a;
  if (t >= 256u) return b;
  uint32_t inv = 256u - t;
  uint32_t rb =
      ((a & 0x00FF00FFu) * inv + (b & 0x00FF00FFu) * t + 0x00800080u) >> 8;
  uint32_t ag = (((a >> 8) & 0x00FF00FFu) * inv +
                 ((b >> 8) & 0x00FF00FFu) * t + 0x00800080u) >>
                8;
  return (rb & 0x00FF00FFu) | ((ag & 0x00FF00FFu) << 8);
}

static inline int32_t fv_tile_index(int32_t i, int32_t size, int32_t mode) {
  switch (mode) {
    case 0:  // clamp
      if (i < 0) return 0;
      if (i >= size) return size - 1;
      return i;
    case 1: {  // repeat
      int32_t m = i % size;
      return m < 0 ? m + size : m;
    }
    case 2: {  // mirror
      int32_t period = size << 1;
      int32_t p = i % period;
      if (p < 0) p += period;
      return p < size ? p : (period - 1 - p);
    }
    default:  // decal
      return (i < 0 || i >= size) ? -1 : i;
  }
}

static inline int fv_normalize_coord(
    double coord,
    int32_t size,
    int32_t mode,
    int32_t* out_floor,
    double* out_frac) {
  if (!isfinite(coord)) return 0;
  double reduced = coord;
  if (mode == 1) {
    // repeat: reduce into [0, size) before int32 conversion.
    double period = (double)size;
    reduced = fmod(coord, period);
    if (reduced < 0.0) reduced += period;
  } else if (mode == 2) {
    // mirror: reduce into [0, 2*size) before int32 conversion.
    double period = (double)size * 2.0;
    reduced = fmod(coord, period);
    if (reduced < 0.0) reduced += period;
  } else {
    // clamp (0) or decal (3): clamp outside [-2, size + 1] to avoid int32 UB
    // while preserving exact bilinear edge behavior at -1..size.
    double lo = -2.0;
    double hi = (double)size + 1.0;
    if (reduced < lo) reduced = lo;
    if (reduced > hi) reduced = hi;
  }
  double fl = floor(reduced);
  *out_floor = (int32_t)fl;
  if (out_frac) *out_frac = reduced - fl;
  return 1;
}

static inline uint32_t fv_sample_bilinear(
    const uint32_t* src,
    int32_t w,
    int32_t h,
    int32_t stride,
    double u,
    double v,
    int32_t tile_x,
    int32_t tile_y) {
  int32_t x0 = 0;
  int32_t y0 = 0;
  double fdx = 0.0;
  double fdy = 0.0;
  if (!fv_normalize_coord(u - 0.5, w, tile_x, &x0, &fdx) ||
      !fv_normalize_coord(v - 0.5, h, tile_y, &y0, &fdy)) {
    return 0u;
  }
  uint32_t fx = (uint32_t)llround(fdx * 256.0);
  uint32_t fy = (uint32_t)llround(fdy * 256.0);
  if (fx > 256u) fx = 256u;
  if (fy > 256u) fy = 256u;

  int32_t ix0 = fv_tile_index(x0, w, tile_x);
  int32_t ix1 = fv_tile_index(x0 + 1, w, tile_x);
  int32_t iy0 = fv_tile_index(y0, h, tile_y);
  int32_t iy1 = fv_tile_index(y0 + 1, h, tile_y);

  uint32_t p00 = (ix0 < 0 || iy0 < 0) ? 0u : src[(size_t)iy0 * (size_t)stride + (size_t)ix0];
  uint32_t p10 = (ix1 < 0 || iy0 < 0) ? 0u : src[(size_t)iy0 * (size_t)stride + (size_t)ix1];
  uint32_t p01 = (ix0 < 0 || iy1 < 0) ? 0u : src[(size_t)iy1 * (size_t)stride + (size_t)ix0];
  uint32_t p11 = (ix1 < 0 || iy1 < 0) ? 0u : src[(size_t)iy1 * (size_t)stride + (size_t)ix1];

  uint32_t top = fv_lerp_premul256(p00, p10, fx);
  uint32_t bot = fv_lerp_premul256(p01, p11, fx);
  return fv_lerp_premul256(top, bot, fy);
}

static inline uint32_t fv_sample_nearest(
    const uint32_t* src,
    int32_t w,
    int32_t h,
    int32_t stride,
    double u,
    double v,
    int32_t tile_x,
    int32_t tile_y) {
  int32_t x0 = 0;
  int32_t y0 = 0;
  if (!fv_normalize_coord(u, w, tile_x, &x0, NULL) ||
      !fv_normalize_coord(v, h, tile_y, &y0, NULL)) {
    return 0u;
  }
  int32_t ix = fv_tile_index(x0, w, tile_x);
  if (ix < 0) return 0u;
  int32_t iy = fv_tile_index(y0, h, tile_y);
  if (iy < 0) return 0u;
  return src[(size_t)iy * (size_t)stride + (size_t)ix];
}

static inline void fv_blend_bilinear_clamp_row_aligned(
    uint32_t* d,
    int32_t len,
    const uint32_t* src,
    int32_t src_w,
    int32_t src_h,
    int32_t src_stride,
    double u,
    double v,
    double inv_a,
    uint32_t alpha_scale) {
  double v_adj = v - 0.5;
  double lo_y = -2.0;
  double hi_y = (double)src_h + 1.0;
  if (v_adj < lo_y) v_adj = lo_y;
  if (v_adj > hi_y) v_adj = hi_y;
  double fl_y = floor(v_adj);
  int32_t y0 = (int32_t)fl_y;
  uint32_t fy = (uint32_t)llround((v_adj - fl_y) * 256.0);
  if (fy > 256u) fy = 256u;

  int32_t iy0 = y0 < 0 ? 0 : (y0 >= src_h ? src_h - 1 : y0);
  int32_t iy1 = (y0 + 1) < 0 ? 0 : ((y0 + 1) >= src_h ? src_h - 1 : y0 + 1);
  const uint32_t* r0 = src + (size_t)iy0 * (size_t)src_stride;
  const uint32_t* r1 = src + (size_t)iy1 * (size_t)src_stride;
  const int single_row = (iy0 == iy1 || fy == 0u);
  const int32_t max_ix = src_w - 1;

  int64_t u16 = (int64_t)llround((u - 0.5) * 65536.0);
  int64_t du16 = (int64_t)llround(inv_a * 65536.0);

  if (alpha_scale == 255u) {
    if (single_row) {
      for (int32_t col = 0; col < len; col++, u16 += du16) {
        int32_t ix = (int32_t)(u16 >> 16);
        uint32_t p00, p10;
        if ((uint32_t)ix < (uint32_t)max_ix) {
          p00 = r0[ix];
          p10 = r0[ix + 1];
        } else {
          int32_t ix0 = ix < 0 ? 0 : max_ix;
          int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
          p00 = r0[ix0];
          p10 = r0[ix1];
        }
        if ((p00 | p10) == 0u) continue;
        uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
        uint32_t s = fv_lerp_premul256(p00, p10, fx);
        if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
      }
    } else {
      for (int32_t col = 0; col < len; col++, u16 += du16) {
        int32_t ix = (int32_t)(u16 >> 16);
        uint32_t p00, p10, p01, p11;
        if ((uint32_t)ix < (uint32_t)max_ix) {
          p00 = r0[ix];
          p10 = r0[ix + 1];
          p01 = r1[ix];
          p11 = r1[ix + 1];
        } else {
          int32_t ix0 = ix < 0 ? 0 : max_ix;
          int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
          p00 = r0[ix0];
          p10 = r0[ix1];
          p01 = r1[ix0];
          p11 = r1[ix1];
        }
        if ((p00 | p10 | p01 | p11) == 0u) continue;
        uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
        uint32_t top = fv_lerp_premul256(p00, p10, fx);
        uint32_t bot = fv_lerp_premul256(p01, p11, fx);
        uint32_t s = fv_lerp_premul256(top, bot, fy);
        if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
      }
    }
  } else {
    if (single_row) {
      for (int32_t col = 0; col < len; col++, u16 += du16) {
        int32_t ix = (int32_t)(u16 >> 16);
        uint32_t p00, p10;
        if ((uint32_t)ix < (uint32_t)max_ix) {
          p00 = r0[ix];
          p10 = r0[ix + 1];
        } else {
          int32_t ix0 = ix < 0 ? 0 : max_ix;
          int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
          p00 = r0[ix0];
          p10 = r0[ix1];
        }
        if ((p00 | p10) == 0u) continue;
        uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
        uint32_t s = fv_lerp_premul256(p00, p10, fx);
        if (s != 0u) {
          s = fv_scale_premul255(s, alpha_scale);
          if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
        }
      }
    } else {
      for (int32_t col = 0; col < len; col++, u16 += du16) {
        int32_t ix = (int32_t)(u16 >> 16);
        uint32_t p00, p10, p01, p11;
        if ((uint32_t)ix < (uint32_t)max_ix) {
          p00 = r0[ix];
          p10 = r0[ix + 1];
          p01 = r1[ix];
          p11 = r1[ix + 1];
        } else {
          int32_t ix0 = ix < 0 ? 0 : max_ix;
          int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
          p00 = r0[ix0];
          p10 = r0[ix1];
          p01 = r1[ix0];
          p11 = r1[ix1];
        }
        if ((p00 | p10 | p01 | p11) == 0u) continue;
        uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
        uint32_t top = fv_lerp_premul256(p00, p10, fx);
        uint32_t bot = fv_lerp_premul256(p01, p11, fx);
        uint32_t s = fv_lerp_premul256(top, bot, fy);
        if (s != 0u) {
          s = fv_scale_premul255(s, alpha_scale);
          if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
        }
      }
    }
  }
}

static inline void fv_blend_bilinear_clamp_affine(
    uint32_t* d,
    int32_t len,
    const uint32_t* src,
    int32_t src_w,
    int32_t src_h,
    int32_t src_stride,
    double u,
    double v,
    double inv_a,
    double inv_b,
    uint32_t alpha_scale) {
  const int32_t max_ix = src_w - 1;
  const int32_t max_iy = src_h - 1;
  int64_t u16 = (int64_t)llround((u - 0.5) * 65536.0);
  int64_t v16 = (int64_t)llround((v - 0.5) * 65536.0);
  int64_t du16 = (int64_t)llround(inv_a * 65536.0);
  int64_t dv16 = (int64_t)llround(inv_b * 65536.0);

  if (alpha_scale == 255u) {
    for (int32_t col = 0; col < len; col++, u16 += du16, v16 += dv16) {
      int32_t ix = (int32_t)(u16 >> 16);
      int32_t iy = (int32_t)(v16 >> 16);
      uint32_t p00, p10, p01, p11;
      if ((uint32_t)ix < (uint32_t)max_ix && (uint32_t)iy < (uint32_t)max_iy) {
        const uint32_t* r0 = src + (size_t)iy * (size_t)src_stride + (size_t)ix;
        const uint32_t* r1 = r0 + (size_t)src_stride;
        p00 = r0[0];
        p10 = r0[1];
        p01 = r1[0];
        p11 = r1[1];
      } else {
        int32_t ix0 = ix < 0 ? 0 : (ix > max_ix ? max_ix : ix);
        int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
        int32_t iy0 = iy < 0 ? 0 : (iy > max_iy ? max_iy : iy);
        int32_t iy1 = (iy + 1) < 0 ? 0 : ((iy + 1) > max_iy ? max_iy : iy + 1);
        const uint32_t* r0 = src + (size_t)iy0 * (size_t)src_stride;
        const uint32_t* r1 = src + (size_t)iy1 * (size_t)src_stride;
        p00 = r0[ix0];
        p10 = r0[ix1];
        p01 = r1[ix0];
        p11 = r1[ix1];
      }
      if ((p00 | p10 | p01 | p11) == 0u) continue;
      uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
      uint32_t fy = ((uint32_t)(v16 & 0xFFFF) + 128u) >> 8;
      uint32_t top = fv_lerp_premul256(p00, p10, fx);
      uint32_t bot = fv_lerp_premul256(p01, p11, fx);
      uint32_t s = fv_lerp_premul256(top, bot, fy);
      if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
    }
  } else {
    for (int32_t col = 0; col < len; col++, u16 += du16, v16 += dv16) {
      int32_t ix = (int32_t)(u16 >> 16);
      int32_t iy = (int32_t)(v16 >> 16);
      uint32_t p00, p10, p01, p11;
      if ((uint32_t)ix < (uint32_t)max_ix && (uint32_t)iy < (uint32_t)max_iy) {
        const uint32_t* r0 = src + (size_t)iy * (size_t)src_stride + (size_t)ix;
        const uint32_t* r1 = r0 + (size_t)src_stride;
        p00 = r0[0];
        p10 = r0[1];
        p01 = r1[0];
        p11 = r1[1];
      } else {
        int32_t ix0 = ix < 0 ? 0 : (ix > max_ix ? max_ix : ix);
        int32_t ix1 = (ix + 1) < 0 ? 0 : ((ix + 1) > max_ix ? max_ix : ix + 1);
        int32_t iy0 = iy < 0 ? 0 : (iy > max_iy ? max_iy : iy);
        int32_t iy1 = (iy + 1) < 0 ? 0 : ((iy + 1) > max_iy ? max_iy : iy + 1);
        const uint32_t* r0 = src + (size_t)iy0 * (size_t)src_stride;
        const uint32_t* r1 = src + (size_t)iy1 * (size_t)src_stride;
        p00 = r0[ix0];
        p10 = r0[ix1];
        p01 = r1[ix0];
        p11 = r1[ix1];
      }
      if ((p00 | p10 | p01 | p11) == 0u) continue;
      uint32_t fx = ((uint32_t)(u16 & 0xFFFF) + 128u) >> 8;
      uint32_t fy = ((uint32_t)(v16 & 0xFFFF) + 128u) >> 8;
      uint32_t top = fv_lerp_premul256(p00, p10, fx);
      uint32_t bot = fv_lerp_premul256(p01, p11, fx);
      uint32_t s = fv_lerp_premul256(top, bot, fy);
      if (s != 0u) {
        s = fv_scale_premul255(s, alpha_scale);
        if (s != 0u) d[col] = fv_blend_src_over(d[col], s);
      }
    }
  }
}

// ---- Exported C11 Image Span Kernel ----------------------------------------

FL_EXPORT void fastvector_image_spans_v2(
    uint32_t* dst,
    int32_t dst_len,
    int32_t dst_stride,
    const int32_t* spans,
    int32_t span_count,
    const uint32_t* src,
    int32_t src_w,
    int32_t src_h,
    int32_t src_stride,
    double inv_a,
    double inv_b,
    double inv_c,
    double inv_d,
    double inv_tx,
    double inv_ty,
    int32_t tile_x,
    int32_t tile_y,
    int32_t filter_mode,
    uint32_t opacity_255) {
  if (!dst || !spans || !src || span_count <= 0 || src_w <= 0 || src_h <= 0 ||
      src_stride < src_w || dst_stride <= 0 || dst_len <= 0 ||
      opacity_255 == 0u) {
    return;
  }

  const int fast_clamp_bilinear =
      (filter_mode != 0 && tile_x == 0 && tile_y == 0 && src_w <= 16384 &&
       src_h <= 16384 && fabs(inv_a) < 16384.0 && fabs(inv_b) < 16384.0);
  const int row_aligned = (inv_b == 0.0);

  for (int32_t i = 0; i < span_count; i++) {
    uint32_t xy = (uint32_t)spans[i * 2];
    uint32_t run = (uint32_t)spans[i * 2 + 1];
    int32_t y = (int32_t)((xy >> 16) & 0xFFFFu);
    int32_t x = (int32_t)(xy & 0xFFFFu);
    int32_t len = (int32_t)(run >> 8);
    uint32_t coverage = (run & 0xFFu) + 1u;
    if (len <= 0) continue;

    int64_t row_off = (int64_t)y * (int64_t)dst_stride + (int64_t)x;
    if (row_off < 0 || row_off + len > (int64_t)dst_len) continue;
    uint32_t* d = dst + row_off;

    uint32_t alpha_scale =
        (coverage == 256u) ? opacity_255 : ((opacity_255 * coverage + 128u) >> 8);
    if (alpha_scale == 0u) continue;

    double py = (double)y + 0.5;
    double px0 = (double)x + 0.5;
    double u = inv_a * px0 + inv_c * py + inv_tx;
    double v = inv_b * px0 + inv_d * py + inv_ty;

    if (fast_clamp_bilinear) {
      double u_end = u + inv_a * (double)(len - 1);
      double v_end = v + inv_b * (double)(len - 1);
      if (fabs(u) < 32000.0 && fabs(u_end) < 32000.0 &&
          fabs(v) < 32000.0 && fabs(v_end) < 32000.0) {
        if (row_aligned) {
          fv_blend_bilinear_clamp_row_aligned(
              d, len, src, src_w, src_h, src_stride, u, v, inv_a, alpha_scale);
        } else {
          fv_blend_bilinear_clamp_affine(
              d,
              len,
              src,
              src_w,
              src_h,
              src_stride,
              u,
              v,
              inv_a,
              inv_b,
              alpha_scale);
        }
        continue;
      }
    }

    if (filter_mode == 0) {
      for (int32_t col = 0; col < len; col++) {
        uint32_t s = fv_sample_nearest(
            src, src_w, src_h, src_stride, u, v, tile_x, tile_y);
        if (s != 0u) {
          if (alpha_scale < 255u) s = fv_scale_premul255(s, alpha_scale);
          d[col] = fv_blend_src_over(d[col], s);
        }
        u += inv_a;
        v += inv_b;
      }
    } else {
      for (int32_t col = 0; col < len; col++) {
        uint32_t s = fv_sample_bilinear(
            src, src_w, src_h, src_stride, u, v, tile_x, tile_y);
        if (s != 0u) {
          if (alpha_scale < 255u) s = fv_scale_premul255(s, alpha_scale);
          d[col] = fv_blend_src_over(d[col], s);
        }
        u += inv_a;
        v += inv_b;
      }
    }
  }
}

// ---- Exported C11 Native Image Decoder (PNG/JPEG/BMP/GIF -> Premul BGRA) ---

FL_EXPORT uint32_t* fastvector_decode_image(
    const uint8_t* bytes,
    int32_t byte_len,
    int32_t max_dimension,
    int32_t max_pixels,
    int32_t* out_width,
    int32_t* out_height,
    int32_t* out_opaque) {
  if (!bytes || byte_len <= 0 || !out_width || !out_height || !out_opaque) {
    return NULL;
  }
  int w = 0, h = 0, comp = 0;
  if (!stbi_info_from_memory(bytes, byte_len, &w, &h, &comp)) {
    return NULL;
  }
  // Top-down BMPs store negative biHeight in stbi_info_from_memory.
  if (h < 0 && h != INT32_MIN) h = -h;
  if (w <= 0 || h <= 0 || w > max_dimension || h > max_dimension ||
      (int64_t)w * (int64_t)h > (int64_t)max_pixels) {
    return NULL;
  }
  stbi_uc* raw = stbi_load_from_memory(bytes, byte_len, &w, &h, &comp, 4);
  if (!raw) return NULL;

  // Re-verify post-decode dimensions against budget.
  if (w <= 0 || h <= 0 || w > max_dimension || h > max_dimension ||
      (int64_t)w * (int64_t)h > (int64_t)max_pixels) {
    stbi_image_free(raw);
    return NULL;
  }

  // Convert straight RGBA8888 -> premultiplied BGRA8888 in-place.
  size_t count = (size_t)w * (size_t)h;
  uint32_t* pixels = (uint32_t*)raw;
  int32_t opaque = 1;
  size_t i = 0;

#if FV_HAS_NEON
  // Fast NEON path when image has no alpha channel (JPEG / 24-bit PNG/BMP):
  // just swizzle R <-> B and set A = 255 for 16 pixels per iteration.
  if (comp == 1 || comp == 3) {
    for (; i + 16 <= count; i += 16) {
      uint8x16x4_t rgba = vld4q_u8(raw + i * 4);
      uint8x16x4_t bgra;
      bgra.val[0] = rgba.val[2];
      bgra.val[1] = rgba.val[1];
      bgra.val[2] = rgba.val[0];
      bgra.val[3] = vdupq_n_u8(255);
      vst4q_u8(raw + i * 4, bgra);
    }
  } else {
    // Vectorized exact straight RGBA -> premultiplied BGRA8888 for 8 pixels/iter.
    // Exact identity: (c * a + 127) / 255 == ((t + (t >> 8)) >> 8) where t = c * a + 128.
    uint16x8_t v128 = vdupq_n_u16(128);
    uint8x8_t min_alpha = vdup_n_u8(255);
    for (; i + 8 <= count; i += 8) {
      uint8x8x4_t rgba = vld4_u8(raw + i * 4);
      uint8x8_t a = rgba.val[3];
      min_alpha = vmin_u8(min_alpha, a);
      uint16x8_t tr = vaddq_u16(vmull_u8(rgba.val[0], a), v128);
      uint16x8_t tg = vaddq_u16(vmull_u8(rgba.val[1], a), v128);
      uint16x8_t tb = vaddq_u16(vmull_u8(rgba.val[2], a), v128);
      uint8x8x4_t bgra;
      bgra.val[0] = vshrn_n_u16(vaddq_u16(tb, vshrq_n_u16(tb, 8)), 8);
      bgra.val[1] = vshrn_n_u16(vaddq_u16(tg, vshrq_n_u16(tg, 8)), 8);
      bgra.val[2] = vshrn_n_u16(vaddq_u16(tr, vshrq_n_u16(tr, 8)), 8);
      bgra.val[3] = a;
      vst4_u8(raw + i * 4, bgra);
    }
    uint64_t alpha_lanes = vget_lane_u64(vreinterpret_u64_u8(min_alpha), 0);
    if (alpha_lanes != UINT64_C(0xFFFFFFFFFFFFFFFF)) {
      opaque = 0;
    }
  }
#endif

  for (; i < count; i++) {
    uint8_t* p = raw + i * 4;
    uint32_t r = p[0];
    uint32_t g = p[1];
    uint32_t b = p[2];
    uint32_t a = p[3];
    if (a == 255u) {
      pixels[i] = 0xFF000000u | (r << 16) | (g << 8) | b;
    } else if (a == 0u) {
      opaque = 0;
      pixels[i] = 0u;
    } else {
      opaque = 0;
      uint32_t pr = (r * a + 127u) / 255u;
      uint32_t pg = (g * a + 127u) / 255u;
      uint32_t pb = (b * a + 127u) / 255u;
      pixels[i] = (a << 24) | (pr << 16) | (pg << 8) | pb;
    }
  }

  *out_width = w;
  *out_height = h;
  *out_opaque = opaque;
  return pixels;
}

FL_EXPORT void fastvector_free_decoded_image(uint32_t* pixels) {
  if (pixels) stbi_image_free(pixels);
}
