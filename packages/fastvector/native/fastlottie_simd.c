#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#if defined(_MSC_VER)
#include <intrin.h>
#endif

#if defined(__ARM_NEON) || defined(__ARM_NEON__)
#include <arm_neon.h>
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
#include <emmintrin.h>
#elif defined(__wasm_simd128__)
#include <wasm_simd128.h>
#endif

#ifndef FL_EXPORT
#if defined(_WIN32)
#define FL_EXPORT __declspec(dllexport)
#else
#define FL_EXPORT __attribute__((visibility("default")))
#endif
#endif

static inline uint32_t scale_premul(uint32_t premul, uint32_t factor256) {
    if (factor256 >= 256) return premul;
    if (factor256 <= 0 || premul == 0) return 0;
    uint32_t rb = ((((premul & 0x00FF00FF) * factor256) + 0x00800080) >> 8) & 0x00FF00FF;
    uint32_t ag = ((((premul >> 8) & 0x00FF00FF) * factor256) + 0x00800080) & 0xFF00FF00;
    return rb | ag;
}

static inline uint32_t scale_premul_255(uint32_t premul, uint32_t factor255) {
    if (factor255 >= 255) return premul;
    if (factor255 <= 0 || premul == 0) return 0;
    uint32_t rb0 = (premul & 0x00FF00FF) * factor255 + 0x00800080;
    uint32_t rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
    uint32_t ag0 = ((premul >> 8) & 0x00FF00FF) * factor255 + 0x00800080;
    uint32_t ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
    return rb | ag;
}

static inline uint32_t src_over_ia(uint32_t s, uint32_t d, uint32_t ia) {
    uint32_t rb0 = (d & 0x00FF00FF) * ia + 0x00800080;
    uint32_t rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
    uint32_t ag0 = ((d >> 8) & 0x00FF00FF) * ia + 0x00800080;
    uint32_t ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
    return s + (rb | ag);
}

static inline uint32_t blend_src_over(uint32_t s, uint32_t d) {
    if (s == 0) return d;
    uint32_t sa = s >> 24;
    if (sa == 255 || d == 0) return s;
    return src_over_ia(s, d, 255 - sa);
}

FL_EXPORT void fastlottie_clear_pixels(uint32_t* dst, int32_t count) {
    if (dst && count > 0) {
        memset(dst, 0, (size_t)count * sizeof(uint32_t));
    }
}

FL_EXPORT void fastlottie_fill_solid_spans_v2(
    uint32_t* dst,
    int32_t dst_len,
    int32_t dstOriginX,
    int32_t dstOriginY,
    int32_t stride,
    const int32_t* data,
    int32_t spanCount,
    uint32_t srcPremul
) {
    if (!dst || dst_len <= 0 || stride <= 0 || !data || spanCount <= 0 || srcPremul == 0) return;

    const int32_t total = spanCount * 2;
    for (int32_t i = 0; i < total; i += 2) {
        uint32_t w0 = (uint32_t)data[i];
        uint32_t w1 = (uint32_t)data[i + 1];

        int32_t y = (int32_t)(w0 >> 16) - dstOriginY;
        int32_t x = (int32_t)(w0 & 0xFFFF) - dstOriginX;
        int32_t len = (int32_t)(w1 >> 8);
        uint32_t cov = (w1 & 0xFF) + 1;

        const int64_t row_off = (int64_t)y * stride + x;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;

        uint32_t effSrc = cov == 256 ? srcPremul : scale_premul(srcPremul, cov);
        if (effSrc == 0) continue;

        uint32_t sa = effSrc >> 24;
        uint32_t* row = dst + row_off;

        if (sa == 255) {
            int32_t p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
            if (len >= 4) {
                uint32x4_t val4 = vdupq_n_u32(effSrc);
                for (; p <= len - 16; p += 16) {
                    vst1q_u32(row + p + 0, val4);
                    vst1q_u32(row + p + 4, val4);
                    vst1q_u32(row + p + 8, val4);
                    vst1q_u32(row + p + 12, val4);
                }
                for (; p <= len - 4; p += 4) {
                    vst1q_u32(row + p, val4);
                }
                vst1q_u32(row + len - 4, val4);
                continue;
            }
#elif defined(__SSE2__) || defined(_M_X64)
            __m128i val4 = _mm_set1_epi32((int)effSrc);
            for (; p <= len - 4; p += 4) {
                _mm_storeu_si128((__m128i*)(row + p), val4);
            }
#elif defined(__wasm_simd128__)
            v128_t val4 = wasm_i32x4_splat((int32_t)effSrc);
            for (; p <= len - 4; p += 4) {
                wasm_v128_store(row + p, val4);
            }
#endif
            for (; p < len; p++) {
                row[p] = effSrc;
            }
        } else {
            uint32_t ia = 255 - sa;
            int32_t p = 0;
#if defined(__ARM_NEON)
            if (len >= 4) {
                uint8x16_t s16 = vreinterpretq_u8_u32(vdupq_n_u32(effSrc));
                uint8x8_t ia8 = vdup_n_u8((uint8_t)ia);
                uint16x8_t c128 = vdupq_n_u16(128);

                for (; p <= len - 4; p += 4) {
                    uint8x16_t d16 = vld1q_u8((const uint8_t*)(row + p));
                    
                    uint16x8_t prod_lo = vmlal_u8(c128, vget_low_u8(d16), ia8);
                    uint16x8_t prod_hi = vmlal_u8(c128, vget_high_u8(d16), ia8);

                    uint16x8_t term_lo = vaddq_u16(prod_lo, vshrq_n_u16(prod_lo, 8));
                    uint16x8_t term_hi = vaddq_u16(prod_hi, vshrq_n_u16(prod_hi, 8));

                    uint8x8_t res_lo = vshrn_n_u16(term_lo, 8);
                    uint8x8_t res_hi = vshrn_n_u16(term_hi, 8);

                    uint8x16_t out16 = vaddq_u8(s16, vcombine_u8(res_lo, res_hi));
                    vst1q_u8((uint8_t*)(row + p), out16);
                }
            }
#elif defined(__SSE2__) || defined(_M_X64)
            if (len >= 4) {
                __m128i s16 = _mm_set1_epi32((int)effSrc);
                __m128i ia16 = _mm_set1_epi16((short)ia);
                __m128i c128 = _mm_set1_epi16(128);
                __m128i zero = _mm_setzero_si128();

                for (; p <= len - 4; p += 4) {
                    __m128i d16 = _mm_loadu_si128((const __m128i*)(row + p));
                    __m128i d_lo = _mm_unpacklo_epi8(d16, zero);
                    __m128i d_hi = _mm_unpackhi_epi8(d16, zero);

                    __m128i prod_lo = _mm_add_epi16(_mm_mullo_epi16(d_lo, ia16), c128);
                    __m128i prod_hi = _mm_add_epi16(_mm_mullo_epi16(d_hi, ia16), c128);

                    __m128i term_lo = _mm_add_epi16(prod_lo, _mm_srli_epi16(prod_lo, 8));
                    __m128i term_hi = _mm_add_epi16(prod_hi, _mm_srli_epi16(prod_hi, 8));

                    __m128i res_lo = _mm_srli_epi16(term_lo, 8);
                    __m128i res_hi = _mm_srli_epi16(term_hi, 8);

                    __m128i res8 = _mm_packus_epi16(res_lo, res_hi);
                    __m128i out16 = _mm_add_epi8(s16, res8);
                    _mm_storeu_si128((__m128i*)(row + p), out16);
                }
            }
#elif defined(__wasm_simd128__)
            if (len >= 4) {
                v128_t s16 = wasm_i32x4_splat((int32_t)effSrc);
                v128_t ia16 = wasm_i16x8_splat((int16_t)ia);
                v128_t c128 = wasm_i16x8_splat(128);
                for (; p <= len - 4; p += 4) {
                    v128_t d16 = wasm_v128_load(row + p);
                    v128_t lo = wasm_i16x8_add(
                        wasm_i16x8_mul(wasm_u16x8_extend_low_u8x16(d16), ia16),
                        c128
                    );
                    v128_t hi = wasm_i16x8_add(
                        wasm_i16x8_mul(wasm_u16x8_extend_high_u8x16(d16), ia16),
                        c128
                    );
                    lo = wasm_u16x8_shr(wasm_i16x8_add(lo, wasm_u16x8_shr(lo, 8)), 8);
                    hi = wasm_u16x8_shr(wasm_i16x8_add(hi, wasm_u16x8_shr(hi, 8)), 8);
                    v128_t out16 = wasm_i8x16_add(s16, wasm_u8x16_narrow_i16x8(lo, hi));
                    wasm_v128_store(row + p, out16);
                }
            }
#endif
            for (; p < len; p++) {
                uint32_t d = row[p];
                row[p] = (d == 0) ? effSrc : src_over_ia(effSrc, d, ia);
            }
        }
    }
}

#if defined(__clang__) || defined(__GNUC__)
#define FL_ALWAYS_INLINE __attribute__((always_inline)) inline
#else
#define FL_ALWAYS_INLINE inline
#endif

static inline void store_src_over(uint32_t* dst, uint32_t s) {
    if (s == 0) return;
    const uint32_t sa = s >> 24;
    if (sa == 255) {
        *dst = s;
        return;
    }
    const uint32_t d = *dst;
    *dst = (d == 0) ? s : src_over_ia(s, d, 255 - sa);
}

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
#define FL_HAS_SIMD4 1

static inline uint8x16_t fl_neon_alpha_indices(void) {
    static const uint8_t idx[16] = {
        3, 3, 3, 3, 7, 7, 7, 7, 11, 11, 11, 11, 15, 15, 15, 15
    };
    return vld1q_u8(idx);
}

static inline uint8x16_t fl_neon_scale255_u8x16(
    uint8x16_t px, uint8x16_t factor, uint16x8_t c128
) {
    uint16x8_t lo = vmlal_u8(c128, vget_low_u8(px), vget_low_u8(factor));
    uint16x8_t hi = vmlal_u8(c128, vget_high_u8(px), vget_high_u8(factor));
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    return vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
}

static inline uint8x16_t fl_neon_scale256_u8x16(
    uint8x16_t px, uint8x8_t cov8, uint16x8_t c128
) {
    uint16x8_t lo = vmlal_u8(c128, vget_low_u8(px), cov8);
    uint16x8_t hi = vmlal_u8(c128, vget_high_u8(px), cov8);
    return vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
}

static inline void fl_neon_src_over_u8x16(
    uint32_t* dst, uint8x16_t s16, uint8x16_t alpha_idx, uint16x8_t c128
) {
    uint8x16_t ia16 = vmvnq_u8(vqtbl1q_u8(s16, alpha_idx));
    uint8x16_t d16 = vld1q_u8((const uint8_t*)dst);
    uint8x16_t scaled_d = fl_neon_scale255_u8x16(d16, ia16, c128);
    vst1q_u8((uint8_t*)dst, vaddq_u8(s16, scaled_d));
}

#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
#define FL_HAS_SIMD4 1

static inline __m128i fl_sse2_scale255_16(__m128i v, __m128i f, __m128i c128) {
    __m128i p = _mm_add_epi16(_mm_mullo_epi16(v, f), c128);
    return _mm_srli_epi16(_mm_add_epi16(p, _mm_srli_epi16(p, 8)), 8);
}

static inline __m128i fl_sse2_broadcast_alpha_16(__m128i px16) {
    return _mm_shufflehi_epi16(
        _mm_shufflelo_epi16(px16, _MM_SHUFFLE(3, 3, 3, 3)),
        _MM_SHUFFLE(3, 3, 3, 3)
    );
}

static inline void fl_sse2_src_over_u32x4(uint32_t* dst, __m128i s16) {
    const __m128i zero = _mm_setzero_si128();
    const __m128i c128 = _mm_set1_epi16(128);
    const __m128i c255 = _mm_set1_epi16(255);
    __m128i s_lo = _mm_unpacklo_epi8(s16, zero);
    __m128i s_hi = _mm_unpackhi_epi8(s16, zero);
    __m128i ia_lo = _mm_sub_epi16(c255, fl_sse2_broadcast_alpha_16(s_lo));
    __m128i ia_hi = _mm_sub_epi16(c255, fl_sse2_broadcast_alpha_16(s_hi));
    __m128i d16 = _mm_loadu_si128((const __m128i*)dst);
    __m128i d_lo = fl_sse2_scale255_16(_mm_unpacklo_epi8(d16, zero), ia_lo, c128);
    __m128i d_hi = fl_sse2_scale255_16(_mm_unpackhi_epi8(d16, zero), ia_hi, c128);
    __m128i out = _mm_add_epi8(s16, _mm_packus_epi16(d_lo, d_hi));
    _mm_storeu_si128((__m128i*)dst, out);
}

#elif defined(__wasm_simd128__)
#define FL_HAS_SIMD4 1

static inline v128_t fl_wasm_alpha_indices(void) {
    return wasm_i8x16_const(
        3, 3, 3, 3, 7, 7, 7, 7, 11, 11, 11, 11, 15, 15, 15, 15
    );
}

static inline v128_t fl_wasm_scale255_u8x16(v128_t px, v128_t f, v128_t c128) {
    v128_t lo = wasm_i16x8_add(
        wasm_i16x8_mul(wasm_u16x8_extend_low_u8x16(px), wasm_u16x8_extend_low_u8x16(f)),
        c128
    );
    v128_t hi = wasm_i16x8_add(
        wasm_i16x8_mul(wasm_u16x8_extend_high_u8x16(px), wasm_u16x8_extend_high_u8x16(f)),
        c128
    );
    lo = wasm_u16x8_shr(wasm_i16x8_add(lo, wasm_u16x8_shr(lo, 8)), 8);
    hi = wasm_u16x8_shr(wasm_i16x8_add(hi, wasm_u16x8_shr(hi, 8)), 8);
    return wasm_u8x16_narrow_i16x8(lo, hi);
}

static inline v128_t fl_wasm_scale256_u8x16(v128_t px, v128_t cov16, v128_t c128) {
    v128_t lo = wasm_u16x8_shr(
        wasm_i16x8_add(wasm_i16x8_mul(wasm_u16x8_extend_low_u8x16(px), cov16), c128),
        8
    );
    v128_t hi = wasm_u16x8_shr(
        wasm_i16x8_add(wasm_i16x8_mul(wasm_u16x8_extend_high_u8x16(px), cov16), c128),
        8
    );
    return wasm_u8x16_narrow_i16x8(lo, hi);
}

static inline void fl_wasm_src_over_u8x16(
    uint32_t* dst, v128_t s16, v128_t alpha_idx, v128_t c128
) {
    v128_t ia16 = wasm_v128_not(wasm_i8x16_swizzle(s16, alpha_idx));
    v128_t d16 = wasm_v128_load(dst);
    v128_t scaled_d = fl_wasm_scale255_u8x16(d16, ia16, c128);
    wasm_v128_store(dst, wasm_i8x16_add(s16, scaled_d));
}
#endif

static FL_ALWAYS_INLINE void composite_alpha_matte_impl(
    uint32_t* dst,
    int32_t dstOriginX,
    int32_t dstOriginY,
    int32_t dstStride,
    const uint32_t* layerBuf,
    const uint32_t* matteBuf,
    int32_t bw,
    int32_t bh,
    int32_t bx0,
    int32_t by0,
    int is_dst_out
) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint8x16_t alpha_idx = fl_neon_alpha_indices();
    const uint16x8_t c128 = vdupq_n_u16(128);
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
    const __m128i zero = _mm_setzero_si128();
    const __m128i c128 = _mm_set1_epi16(128);
    const __m128i c255 = _mm_set1_epi16(255);
#elif defined(__wasm_simd128__)
    const v128_t alpha_idx = fl_wasm_alpha_indices();
    const v128_t c128 = wasm_i16x8_splat(128);
#endif

    for (int32_t row = 0; row < bh; row++) {
        const uint32_t* tRow = layerBuf + (int64_t)row * bw;
        const uint32_t* mRow = matteBuf + (int64_t)row * bw;
        uint32_t* dRow = dst + ((int64_t)(by0 + row - dstOriginY) * dstStride) + (bx0 - dstOriginX);
        int32_t col = 0;

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        for (; col <= bw - 4; col += 4) {
            uint32x4_t t4 = vld1q_u32(tRow + col);
            if (vmaxvq_u32(t4) == 0) continue;
            uint8x16_t m16 = vreinterpretq_u8_u32(vld1q_u32(mRow + col));
            uint8x16_t factor16 = vqtbl1q_u8(m16, alpha_idx);
            if (is_dst_out) factor16 = vmvnq_u8(factor16);
            if (vmaxvq_u32(vreinterpretq_u32_u8(factor16)) == 0) continue;
            uint8x16_t masked16 = fl_neon_scale255_u8x16(
                vreinterpretq_u8_u32(t4), factor16, c128
            );
            fl_neon_src_over_u8x16(dRow + col, masked16, alpha_idx, c128);
        }
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
        for (; col <= bw - 4; col += 4) {
            __m128i t16 = _mm_loadu_si128((const __m128i*)(tRow + col));
            if (_mm_movemask_epi8(_mm_cmpeq_epi32(t16, zero)) == 0xFFFF) continue;
            __m128i m16 = _mm_loadu_si128((const __m128i*)(mRow + col));
            __m128i f_lo = fl_sse2_broadcast_alpha_16(_mm_unpacklo_epi8(m16, zero));
            __m128i f_hi = fl_sse2_broadcast_alpha_16(_mm_unpackhi_epi8(m16, zero));
            if (is_dst_out) {
                f_lo = _mm_sub_epi16(c255, f_lo);
                f_hi = _mm_sub_epi16(c255, f_hi);
            }
            if (_mm_movemask_epi8(_mm_cmpeq_epi16(_mm_or_si128(f_lo, f_hi), zero)) == 0xFFFF) {
                continue;
            }
            __m128i m_lo = fl_sse2_scale255_16(_mm_unpacklo_epi8(t16, zero), f_lo, c128);
            __m128i m_hi = fl_sse2_scale255_16(_mm_unpackhi_epi8(t16, zero), f_hi, c128);
            __m128i masked16 = _mm_packus_epi16(m_lo, m_hi);
            __m128i ia_lo = _mm_sub_epi16(c255, fl_sse2_broadcast_alpha_16(m_lo));
            __m128i ia_hi = _mm_sub_epi16(c255, fl_sse2_broadcast_alpha_16(m_hi));
            __m128i d16 = _mm_loadu_si128((const __m128i*)(dRow + col));
            __m128i d_lo = fl_sse2_scale255_16(_mm_unpacklo_epi8(d16, zero), ia_lo, c128);
            __m128i d_hi = fl_sse2_scale255_16(_mm_unpackhi_epi8(d16, zero), ia_hi, c128);
            __m128i out = _mm_add_epi8(masked16, _mm_packus_epi16(d_lo, d_hi));
            _mm_storeu_si128((__m128i*)(dRow + col), out);
        }
#elif defined(__wasm_simd128__)
        for (; col <= bw - 4; col += 4) {
            v128_t t16 = wasm_v128_load(tRow + col);
            if (!wasm_v128_any_true(t16)) continue;
            v128_t m16 = wasm_v128_load(mRow + col);
            v128_t factor16 = wasm_i8x16_swizzle(m16, alpha_idx);
            if (is_dst_out) factor16 = wasm_v128_not(factor16);
            if (!wasm_v128_any_true(factor16)) continue;
            v128_t masked16 = fl_wasm_scale255_u8x16(t16, factor16, c128);
            fl_wasm_src_over_u8x16(dRow + col, masked16, alpha_idx, c128);
        }
#endif

        for (; col < bw; col++) {
            uint32_t tPx = tRow[col];
            if (tPx == 0) continue;
            uint32_t mAlpha = mRow[col] >> 24;
            uint32_t factor = is_dst_out ? (255u - mAlpha) : mAlpha;
            if (factor == 0) continue;
            uint32_t masked = (factor == 255u) ? tPx : scale_premul_255(tPx, factor);
            store_src_over(dRow + col, masked);
        }
    }
}

FL_EXPORT void fastlottie_composite_matte(
    uint32_t* dst,
    int32_t dst_len,
    int32_t dstOriginX,
    int32_t dstOriginY,
    int32_t dstStride,
    const uint32_t* layerBuf,
    const uint32_t* matteBuf,
    int32_t bw,
    int32_t bh,
    int32_t bx0,
    int32_t by0,
    int32_t isDstOut,
    int32_t isLuma
) {
    if (!dst || dst_len <= 0 || dstStride <= 0 || !layerBuf || !matteBuf ||
        bw <= 0 || bh <= 0) {
        return;
    }
    const int64_t first_off = (int64_t)(by0 - dstOriginY) * dstStride + (bx0 - dstOriginX);
    const int64_t last_end = (int64_t)(by0 + bh - 1 - dstOriginY) * dstStride + (bx0 - dstOriginX) + bw;
    if (bx0 < dstOriginX || by0 < dstOriginY || first_off < 0 || last_end > dst_len) {
        return;
    }

    if (!isLuma) {
        if (isDstOut) {
            composite_alpha_matte_impl(
                dst, dstOriginX, dstOriginY, dstStride,
                layerBuf, matteBuf, bw, bh, bx0, by0, 1
            );
        } else {
            composite_alpha_matte_impl(
                dst, dstOriginX, dstOriginY, dstStride,
                layerBuf, matteBuf, bw, bh, bx0, by0, 0
            );
        }
        return;
    }

    for (int32_t row = 0; row < bh; row++) {
        const uint32_t* tRow = layerBuf + (int64_t)row * bw;
        const uint32_t* mRow = matteBuf + (int64_t)row * bw;
        uint32_t* dRow = dst + ((int64_t)(by0 + row - dstOriginY) * dstStride) + (bx0 - dstOriginX);

        for (int32_t col = 0; col < bw; col++) {
            uint32_t tPx = tRow[col];
            if (tPx == 0) continue;

            // Matte pixels are premultiplied (r = R_straight * mAlpha / 255),
            // so BT.601 luminance directly on premultiplied RGB yields
            // mAlpha * luma_straight, preserving AA and matte opacity.
            uint32_t mPx = mRow[col];
            uint32_t r = (mPx >> 16) & 0xFF;
            uint32_t g = (mPx >> 8) & 0xFF;
            uint32_t b = mPx & 0xFF;
            uint32_t lum = (19595 * r + 38470 * g + 7471 * b + 32768) >> 16;
            if (lum > 255) lum = 255;
            int32_t factor = isDstOut ? (int32_t)(255 - lum) : (int32_t)lum;

            if (factor <= 0) continue;
            uint32_t masked = (factor >= 255) ? tPx : scale_premul_255(tPx, (uint32_t)factor);
            store_src_over(dRow + col, masked);
        }
    }
}

/* Keep these integer equations in sync with _SwarBlender.blendPixel. */
static inline uint32_t blend_div255(uint32_t x) {
    x += 128;
    return (x + (x >> 8)) >> 8;
}

static inline uint32_t blend_channel(int sc, int dc, int sa, int da, int mode) {
    const int linear = sc * (255 - da) + dc * (255 - sa);
    const int s = sc * da, d = dc * sa, product = sc * dc;
    int overlap;
    switch (mode) {
        case 1: overlap = product; break;
        case 3:
        case 8:
            overlap = (mode == 3 ? 2 * dc <= da : 2 * sc <= sa)
                ? 2 * product : sa * da - 2 * (sa - sc) * (da - dc);
            break;
        case 4: overlap = s < d ? s : d; break;
        case 5: overlap = s > d ? s : d; break;
        case 10: overlap = s > d ? s - d : d - s; break;
        case 11: overlap = s + d - 2 * product; break;
        default: overlap = s; break;
    }
    return blend_div255((uint32_t)(linear + overlap));
}

static inline uint32_t blend_sat255(uint32_t x) { return x > 255 ? 255 : x; }

/* Hard Inner Shadow. src is a tightly packed, isolated layer plane.
 * Only RGB changes, so an in-place call may still read the original alpha. */
FL_EXPORT void fastlottie_inner_shadow(
    uint32_t* dst, int32_t dst_offset, int32_t dst_stride,
    const uint32_t* src, int32_t sw, int32_t sh,
    int32_t x0, int32_t y0, int32_t w, int32_t h,
    int32_t step_x, int32_t step_y, int32_t wx, int32_t wy,
    uint32_t tint, uint32_t opacity
) {
    const uint32_t r = (tint >> 16) & 255, g = (tint >> 8) & 255, b = tint & 255;
    for (int y = 0; y < h; ++y) {
        const int ya = y0 + y + step_y, yb = ya + 1;
        const uint32_t* a = ya >= 0 && ya < sh ? src + ya * sw : NULL;
        const uint32_t* b_row = yb >= 0 && yb < sh ? src + yb * sw : NULL;
        const uint32_t* base = src + (y0 + y) * sw + x0;
        uint32_t* out = dst + dst_offset + y * dst_stride;
        for (int x = 0; x < w; ++x) {
            uint32_t p = base[x];
            if (!p) continue;
            const int xa = x0 + x + step_x, xb = xa + 1;
            const int va = xa >= 0 && xa < sw, vb = xb >= 0 && xb < sw;
            const uint32_t aa = a && va ? a[xa] >> 24 : 0;
            const uint32_t ab = a && vb ? a[xb] >> 24 : 0;
            const uint32_t ba = b_row && va ? b_row[xa] >> 24 : 0;
            const uint32_t bb = b_row && vb ? b_row[xb] >> 24 : 0;
            if ((aa & ab & ba & bb) != 255) {
                const uint32_t edge = 255 - ((
                    (aa * (256 - wx) + ab * wx) * (256 - wy) +
                    (ba * (256 - wx) + bb * wx) * wy + 32768) >> 16);
                if (edge) {
                    p = (p & 0xff000000) |
                        (blend_div255(((p >> 16) & 255) * (255 - blend_div255(r * edge))) << 16) |
                        (blend_div255(((p >> 8) & 255) * (255 - blend_div255(g * edge))) << 8) |
                        blend_div255((p & 255) * (255 - blend_div255(b * edge)));
                }
            }
            out[x] = src == dst ? p : blend_src_over(scale_premul_255(p, opacity), out[x]);
        }
    }
}

static inline double fl_min3(double a, double b, double c) {
    double m = a < b ? a : b;
    return m < c ? m : c;
}

static inline double fl_max3(double a, double b, double c) {
    double m = a > b ? a : b;
    return m > c ? m : c;
}

static inline double fl_lum(double r, double g, double b) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    return 0.3 * r + 0.59 * g + 0.11 * b;
}

static inline double fl_sat(double r, double g, double b) {
    return fl_max3(r, g, b) - fl_min3(r, g, b);
}

static inline void fl_set_sat(
    double r, double g, double b, double sat,
    double *or_, double *og, double *ob
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    const double low = fl_min3(r, g, b);
    const double span = fl_sat(r, g, b);
    if (span == 0.0) {
        *or_ = 0.0;
        *og = 0.0;
        *ob = 0.0;
        return;
    }
    *or_ = (r - low) * sat / span;
    *og = (g - low) * sat / span;
    *ob = (b - low) * sat / span;
}

static inline void fl_set_lum(
    double r, double g, double b, double lum,
    double *or_, double *og, double *ob
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    const double delta = lum - fl_lum(r, g, b);
    const double low = fl_min3(r, g, b) + delta;
    const double high = fl_max3(r, g, b) + delta;
    double cr = r + delta, cg = g + delta, cb = b + delta;
    if (low < 0.0) {
        cr = lum + (cr - lum) * lum / (lum - low);
        cg = lum + (cg - lum) * lum / (lum - low);
        cb = lum + (cb - lum) * lum / (lum - low);
    }
    if (high > 1.0) {
        cr = lum + (cr - lum) * (1.0 - lum) / (high - lum);
        cg = lum + (cg - lum) * (1.0 - lum) / (high - lum);
        cb = lum + (cb - lum) * (1.0 - lum) / (high - lum);
    }
    *or_ = cr;
    *og = cg;
    *ob = cb;
}

static inline double fl_advanced_channel(double d, double s, int mode) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    if (mode == 6) {
        if (d == 0.0) return 0.0;
        if (s == 1.0) return 1.0;
        double v = d / (1.0 - s);
        return v < 1.0 ? v : 1.0;
    }
    if (mode == 7) {
        if (d == 1.0) return 1.0;
        if (s == 0.0) return 0.0;
        double v = (1.0 - d) / s;
        return 1.0 - (v < 1.0 ? v : 1.0);
    }
    if (s <= 0.5) return d - (1.0 - 2.0 * s) * d * (1.0 - d);
    const double curve = d <= 0.25 ? ((16.0 * d - 12.0) * d + 4.0) * d : sqrt(d);
    return d + (2.0 * s - 1.0) * (curve - d);
}

static inline uint32_t fl_premul_advanced(
    uint32_t sc, uint32_t dc, uint32_t sa, uint32_t da, uint32_t alpha, double overlap
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    const double v = ((double)sc * (double)(255 - da) +
                      (double)dc * (double)(255 - sa) +
                      (double)sa * (double)da * overlap) / 255.0;
    long r = lround(v);
    if (r < 0) return 0;
    if (r > (long)alpha) return alpha;
    return (uint32_t)r;
}

static inline uint32_t blend_advanced(
    uint32_t sr, uint32_t sg, uint32_t sb,
    uint32_t dr, uint32_t dg, uint32_t db,
    uint32_t sa, uint32_t da, uint32_t alpha, int mode
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    const double sr_f = (double)sr / (double)sa;
    const double sg_f = (double)sg / (double)sa;
    const double sb_f = (double)sb / (double)sa;
    const double dr_f = (double)dr / (double)da;
    const double dg_f = (double)dg / (double)da;
    const double db_f = (double)db / (double)da;
    double r, g, b;
    if (mode == 12) {
        double tr, tg, tb;
        fl_set_sat(sr_f, sg_f, sb_f, fl_sat(dr_f, dg_f, db_f), &tr, &tg, &tb);
        fl_set_lum(tr, tg, tb, fl_lum(dr_f, dg_f, db_f), &r, &g, &b);
    } else if (mode == 13) {
        double tr, tg, tb;
        fl_set_sat(dr_f, dg_f, db_f, fl_sat(sr_f, sg_f, sb_f), &tr, &tg, &tb);
        fl_set_lum(tr, tg, tb, fl_lum(dr_f, dg_f, db_f), &r, &g, &b);
    } else if (mode == 14) {
        fl_set_lum(sr_f, sg_f, sb_f, fl_lum(dr_f, dg_f, db_f), &r, &g, &b);
    } else if (mode == 15) {
        fl_set_lum(dr_f, dg_f, db_f, fl_lum(sr_f, sg_f, sb_f), &r, &g, &b);
    } else {
        r = fl_advanced_channel(dr_f, sr_f, mode);
        g = fl_advanced_channel(dg_f, sg_f, mode);
        b = fl_advanced_channel(db_f, sb_f, mode);
    }
    return (alpha << 24) |
        (fl_premul_advanced(sr, dr, sa, da, alpha, r) << 16) |
        (fl_premul_advanced(sg, dg, sa, da, alpha, g) << 8) |
        fl_premul_advanced(sb, db, sa, da, alpha, b);
}

static inline uint32_t blend_pixel(uint32_t src, uint32_t dst, int mode) {
    if (src == 0) return dst;
    if (dst == 0) return src;
    const uint32_t sa = src >> 24, da = dst >> 24;
    const uint32_t sr = (src >> 16) & 255, dr = (dst >> 16) & 255;
    const uint32_t sg = (src >> 8) & 255, dg = (dst >> 8) & 255;
    const uint32_t sb = src & 255, db = dst & 255;
    if (mode == 16) {
        return (blend_sat255(sa + da) << 24) |
            (blend_sat255(sr + dr) << 16) |
            (blend_sat255(sg + dg) << 8) | blend_sat255(sb + db);
    }
    const uint32_t a = sa + da - blend_div255(sa * da);
    if (mode == 6 || mode == 7 || mode == 9 || (mode >= 12 && mode <= 15)) {
        if (sa == 0) return dst;
        if (da == 0) return src;
        return blend_advanced(sr, sg, sb, dr, dg, db, sa, da, a, mode);
    }
    if (mode == 2) {
        return (a << 24) |
            ((sr + dr - blend_div255(sr * dr)) << 16) |
            ((sg + dg - blend_div255(sg * dg)) << 8) |
            (sb + db - blend_div255(sb * db));
    }
    return (a << 24) |
        (blend_channel(sr, dr, sa, da, mode) << 16) |
        (blend_channel(sg, dg, sa, da, mode) << 8) |
        blend_channel(sb, db, sa, da, mode);
}

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
static inline uint8x16_t fl_neon_scale255(
    uint8x16_t v, uint8x8_t factor8, uint16x8_t bias
) {
    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(v), factor8);
    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(v), factor8);
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    return vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
}

static inline uint8x16_t fl_neon_blend_src_over_4(
    uint8x16_t a, uint8x16_t b, uint8x16_t alpha_indices, uint16x8_t bias
) {
    const uint8x16_t inv_sa = vmvnq_u8(vqtbl1q_u8(a, alpha_indices));
    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(b), vget_low_u8(inv_sa));
    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(b), vget_high_u8(inv_sa));
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    return vqaddq_u8(a, vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8)));
}

static inline uint8x16_t fl_neon_blend_mul_4(
    uint8x16_t a, uint8x16_t b, uint8x16_t alpha_indices, uint16x8_t bias
) {
    const uint8x16_t inv_sa = vmvnq_u8(vqtbl1q_u8(a, alpha_indices));
    const uint8x16_t inv_da = vmvnq_u8(vqtbl1q_u8(b, alpha_indices));
    const uint8x8_t al = vget_low_u8(a), ah = vget_high_u8(a);
    const uint8x8_t bl = vget_low_u8(b), bh = vget_high_u8(b);
    uint16x8_t lo = vmlal_u8(bias, al, bl);
    uint16x8_t hi = vmlal_u8(bias, ah, bh);
    lo = vmlal_u8(lo, al, vget_low_u8(inv_da));
    hi = vmlal_u8(hi, ah, vget_high_u8(inv_da));
    lo = vmlal_u8(lo, bl, vget_low_u8(inv_sa));
    hi = vmlal_u8(hi, bh, vget_high_u8(inv_sa));
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    return vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
}

static inline uint8x16_t fl_neon_blend_screen_4(
    uint8x16_t a, uint8x16_t b, uint16x8_t bias
) {
    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(a), vget_low_u8(b));
    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(a), vget_high_u8(b));
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    const uint8x16_t product =
        vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
    return vsubq_u8(vaddq_u8(a, b), product);
}

static inline uint8x16_t fl_neon_blend_pdf_int_4(
    uint8x16_t a, uint8x16_t b, uint8x16_t alpha_indices, uint16x8_t bias,
    const int mode
) {
    static const uint8_t kAlphaMask[16] = {
        0, 0, 0, 255, 0, 0, 0, 255, 0, 0, 0, 255, 0, 0, 0, 255
    };
    const uint8x16_t sa = vqtbl1q_u8(a, alpha_indices);
    const uint8x16_t da = vqtbl1q_u8(b, alpha_indices);
    const uint8x16_t inv_sa = vmvnq_u8(sa);
    const uint8x16_t inv_da = vmvnq_u8(da);
    const uint8x8_t al = vget_low_u8(a), ah = vget_high_u8(a);
    const uint8x8_t bl = vget_low_u8(b), bh = vget_high_u8(b);
    const uint8x8_t sal = vget_low_u8(sa), sah = vget_high_u8(sa);
    const uint8x8_t dal = vget_low_u8(da), dah = vget_high_u8(da);

    uint16x8_t lo, hi;
    if (mode == 11) {
        // Exclusion: linear + overlap = sc*(255-dc) + dc*(255-sc) <= 65025
        lo = vmlal_u8(bias, al, vmvn_u8(bl));
        hi = vmlal_u8(bias, ah, vmvn_u8(bh));
        lo = vmlal_u8(lo, bl, vmvn_u8(al));
        hi = vmlal_u8(hi, bh, vmvn_u8(ah));
    } else {
        // linear = sc*(255-da) + dc*(255-sa) + 128
        lo = vmlal_u8(bias, al, vget_low_u8(inv_da));
        hi = vmlal_u8(bias, ah, vget_high_u8(inv_da));
        lo = vmlal_u8(lo, bl, vget_low_u8(inv_sa));
        hi = vmlal_u8(hi, bh, vget_high_u8(inv_sa));
        uint16x8_t ov_lo, ov_hi;
        if (mode == 4) {
            // Darken: min(sc*da, dc*sa)
            ov_lo = vminq_u16(vmull_u8(al, dal), vmull_u8(bl, sal));
            ov_hi = vminq_u16(vmull_u8(ah, dah), vmull_u8(bh, sah));
        } else if (mode == 5) {
            // Lighten: max(sc*da, dc*sa)
            ov_lo = vmaxq_u16(vmull_u8(al, dal), vmull_u8(bl, sal));
            ov_hi = vmaxq_u16(vmull_u8(ah, dah), vmull_u8(bh, sah));
        } else if (mode == 10) {
            // Difference: |sc*da - dc*sa|
            ov_lo = vabdq_u16(vmull_u8(al, dal), vmull_u8(bl, sal));
            ov_hi = vabdq_u16(vmull_u8(ah, dah), vmull_u8(bh, sah));
        } else {
            // Overlay (mode 3: 2*dc <= da) or HardLight (mode 8: 2*sc <= sa)
            const uint16x8_t cond_lo = (mode == 3)
                ? vcleq_u16(vshlq_n_u16(vmovl_u8(bl), 1), vmovl_u8(dal))
                : vcleq_u16(vshlq_n_u16(vmovl_u8(al), 1), vmovl_u8(sal));
            const uint16x8_t cond_hi = (mode == 3)
                ? vcleq_u16(vshlq_n_u16(vmovl_u8(bh), 1), vmovl_u8(dah))
                : vcleq_u16(vshlq_n_u16(vmovl_u8(ah), 1), vmovl_u8(sah));
            const uint16x8_t prod2_lo = vshlq_n_u16(vmull_u8(al, bl), 1);
            const uint16x8_t prod2_hi = vshlq_n_u16(vmull_u8(ah, bh), 1);
            const uint16x8_t inv2_lo = vshlq_n_u16(
                vmull_u8(vqsub_u8(sal, al), vqsub_u8(dal, bl)), 1);
            const uint16x8_t inv2_hi = vshlq_n_u16(
                vmull_u8(vqsub_u8(sah, ah), vqsub_u8(dah, bh)), 1);
            const uint16x8_t sda_lo = vmull_u8(sal, dal);
            const uint16x8_t sda_hi = vmull_u8(sah, dah);
            ov_lo = vbslq_u16(cond_lo, prod2_lo, vsubq_u16(sda_lo, inv2_lo));
            ov_hi = vbslq_u16(cond_hi, prod2_hi, vsubq_u16(sda_hi, inv2_hi));
        }
        lo = vaddq_u16(lo, ov_lo);
        hi = vaddq_u16(hi, ov_hi);
    }
    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
    const uint8x16_t rgb = vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
    // Alpha channel is always sa + da - div255(sa * da) (screen formula).
    const uint8x16_t screen_a = fl_neon_blend_screen_4(a, b, bias);
    return vbslq_u8(vld1q_u8(kAlphaMask), screen_a, rgb);
}
#endif

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
static inline
#if defined(__clang__) || defined(__GNUC__)
__attribute__((always_inline))
#endif
void fl_blend_rect_neon_loop(
    uint32_t *dst, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t width, int32_t height,
    const int mode, const int has_alpha, uint32_t alpha255
) {
    const uint8_t indices[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
    const uint8x16_t alpha_indices = vld1q_u8(indices);
    const uint16x8_t bias = vdupq_n_u16(128);
    const uint8x8_t alpha8 = vdup_n_u8((uint8_t)alpha255);
    for (int y = 0; y < height; ++y) {
        uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
        const uint32_t *s = src + (int64_t)y * width;
        int x = 0;
        for (; x <= width - 4; x += 4) {
            const uint32x4_t s4 = vld1q_u32(s + x);
            if (vmaxvq_u32(s4) == 0) continue;
            uint8x16_t a = vreinterpretq_u8_u32(s4);
            if (has_alpha) a = fl_neon_scale255(a, alpha8, bias);
            const uint8x16_t b = vreinterpretq_u8_u32(vld1q_u32(d + x));
            uint8x16_t out;
            if (mode == 0) {
                out = fl_neon_blend_src_over_4(a, b, alpha_indices, bias);
            } else if (mode == 1) {
                out = fl_neon_blend_mul_4(a, b, alpha_indices, bias);
            } else if (mode == 2) {
                out = fl_neon_blend_screen_4(a, b, bias);
            } else {
                out = fl_neon_blend_pdf_int_4(a, b, alpha_indices, bias, mode);
            }
            vst1q_u32(d + x, vreinterpretq_u32_u8(out));
        }
        for (; x < width; ++x) {
            uint32_t sp = s[x];
            if (sp == 0) continue;
            if (has_alpha) {
                sp = scale_premul_255(sp, alpha255);
                if (sp == 0) continue;
            }
            d[x] = mode == 0
                ? blend_src_over(sp, d[x])
                : blend_pixel(sp, d[x], mode);
        }
    }
}
#endif

static inline
#if defined(__clang__) || defined(__GNUC__)
__attribute__((always_inline))
#endif
void fl_blend_rect_core(
    uint32_t *dst, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t width, int32_t height,
    int32_t mode, const int has_alpha, uint32_t alpha255
) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    switch (mode) {
        case 0: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 0, has_alpha, alpha255); return;
        case 1: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 1, has_alpha, alpha255); return;
        case 2: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 2, has_alpha, alpha255); return;
        case 3: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 3, has_alpha, alpha255); return;
        case 4: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 4, has_alpha, alpha255); return;
        case 5: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 5, has_alpha, alpha255); return;
        case 8: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 8, has_alpha, alpha255); return;
        case 10: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 10, has_alpha, alpha255); return;
        case 11: fl_blend_rect_neon_loop(dst, dst_offset, dst_stride, src, width, height, 11, has_alpha, alpha255); return;
        default: break;
    }
#elif defined(__ARM_NEON) || defined(__ARM_NEON__)
    if (mode == 2 && !has_alpha) {
        const uint16x8_t bias = vdupq_n_u16(128);
        for (int y = 0; y < height; ++y) {
            uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
            const uint32_t *s = src + (int64_t)y * width;
            int x = 0;
            for (; x <= width - 4; x += 4) {
                const uint8x16_t a = vreinterpretq_u8_u32(vld1q_u32(s + x));
                const uint8x16_t b = vreinterpretq_u8_u32(vld1q_u32(d + x));
                uint16x8_t lo = vmlal_u8(bias, vget_low_u8(a), vget_low_u8(b));
                uint16x8_t hi = vmlal_u8(bias, vget_high_u8(a), vget_high_u8(b));
                lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
                hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
                const uint8x16_t product =
                    vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8));
                const uint8x16_t result = vsubq_u8(vaddq_u8(a, b), product);
                vst1q_u32(d + x, vreinterpretq_u32_u8(result));
            }
            for (; x < width; ++x) d[x] = blend_pixel(s[x], d[x], 2);
        }
        return;
    }
#elif defined(__wasm_simd128__)
    if (mode == 0 && !has_alpha) {
        const v128_t alpha_idx = fl_wasm_alpha_indices();
        const v128_t bias = wasm_i16x8_splat(128);
        for (int y = 0; y < height; ++y) {
            uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
            const uint32_t *s = src + (int64_t)y * width;
            int x = 0;
            for (; x <= width - 4; x += 4) {
                const v128_t a = wasm_v128_load(s + x);
                if (!wasm_v128_any_true(a)) continue;
                const v128_t b = wasm_v128_load(d + x);
                const v128_t inv_sa = wasm_v128_not(wasm_i8x16_swizzle(a, alpha_idx));
                const v128_t scaled = fl_wasm_scale255_u8x16(b, inv_sa, bias);
                wasm_v128_store(d + x, wasm_u8x16_add_sat(a, scaled));
            }
            for (; x < width; ++x) d[x] = blend_src_over(s[x], d[x]);
        }
        return;
    }
    if (mode == 1 && !has_alpha) {
        const v128_t alpha_idx = fl_wasm_alpha_indices();
        const v128_t bias = wasm_i16x8_splat(128);
        for (int y = 0; y < height; ++y) {
            uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
            const uint32_t *s = src + (int64_t)y * width;
            int x = 0;
            for (; x <= width - 4; x += 4) {
                const v128_t a = wasm_v128_load(s + x);
                if (!wasm_v128_any_true(a)) continue;
                const v128_t b = wasm_v128_load(d + x);
                if (!wasm_v128_any_true(b)) {
                    wasm_v128_store(d + x, a);
                    continue;
                }
                const v128_t inv_sa = wasm_v128_not(wasm_i8x16_swizzle(a, alpha_idx));
                const v128_t inv_da = wasm_v128_not(wasm_i8x16_swizzle(b, alpha_idx));
                const v128_t al = wasm_u16x8_extend_low_u8x16(a);
                const v128_t ah = wasm_u16x8_extend_high_u8x16(a);
                const v128_t bl = wasm_u16x8_extend_low_u8x16(b);
                const v128_t bh = wasm_u16x8_extend_high_u8x16(b);
                v128_t lo = wasm_i16x8_add(bias, wasm_i16x8_mul(al, bl));
                v128_t hi = wasm_i16x8_add(bias, wasm_i16x8_mul(ah, bh));
                lo = wasm_i16x8_add(
                    lo, wasm_i16x8_mul(al, wasm_u16x8_extend_low_u8x16(inv_da))
                );
                hi = wasm_i16x8_add(
                    hi, wasm_i16x8_mul(ah, wasm_u16x8_extend_high_u8x16(inv_da))
                );
                lo = wasm_i16x8_add(
                    lo, wasm_i16x8_mul(bl, wasm_u16x8_extend_low_u8x16(inv_sa))
                );
                hi = wasm_i16x8_add(
                    hi, wasm_i16x8_mul(bh, wasm_u16x8_extend_high_u8x16(inv_sa))
                );
                lo = wasm_u16x8_shr(wasm_i16x8_add(lo, wasm_u16x8_shr(lo, 8)), 8);
                hi = wasm_u16x8_shr(wasm_i16x8_add(hi, wasm_u16x8_shr(hi, 8)), 8);
                wasm_v128_store(d + x, wasm_u8x16_narrow_i16x8(lo, hi));
            }
            for (; x < width; ++x) d[x] = blend_pixel(s[x], d[x], 1);
        }
        return;
    }
    if (mode == 2 && !has_alpha) {
        const v128_t bias = wasm_i16x8_splat(128);
        for (int y = 0; y < height; ++y) {
            uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
            const uint32_t *s = src + (int64_t)y * width;
            int x = 0;
            for (; x <= width - 4; x += 4) {
                const v128_t a = wasm_v128_load(s + x);
                if (!wasm_v128_any_true(a)) continue;
                const v128_t b = wasm_v128_load(d + x);
                const v128_t prod = fl_wasm_scale255_u8x16(a, b, bias);
                wasm_v128_store(d + x, wasm_i8x16_sub(wasm_i8x16_add(a, b), prod));
            }
            for (; x < width; ++x) d[x] = blend_pixel(s[x], d[x], 2);
        }
        return;
    }
#endif
    uint32_t prev_src = 0, prev_dst = 0, result = 0;
    for (int y = 0; y < height; ++y) {
        uint32_t *dst_row = dst + dst_offset + (int64_t)y * dst_stride;
        const uint32_t *src_row = src + (int64_t)y * width;
        for (int x = 0; x < width; ++x) {
            uint32_t s = src_row[x];
            if (s == 0) continue;
            if (has_alpha) {
                s = scale_premul_255(s, alpha255);
                if (s == 0) continue;
            }
            const uint32_t d = dst_row[x];
            if (s != prev_src || d != prev_dst) {
                prev_src = s;
                prev_dst = d;
                result = mode == 0 ? blend_src_over(s, d) : blend_pixel(s, d, mode);
            }
            dst_row[x] = result;
        }
    }
}

FL_EXPORT void fastlottie_blend_rect(
    uint32_t *dst, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t width, int32_t height, int32_t mode
) {
    if (!dst || !src || width <= 0 || height <= 0 || dst_stride <= 0 || dst_offset < 0) {
        return;
    }
    fl_blend_rect_core(dst, dst_offset, dst_stride, src, width, height, mode, 0, 255);
}

FL_EXPORT void fastlottie_blend_rect_alpha(
    uint32_t *dst, int32_t dst_len, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t width, int32_t height,
    int32_t mode, uint32_t alpha255
) {
    if (!dst || dst_len <= 0 || !src || width <= 0 || height <= 0 ||
        dst_stride <= 0 || dst_offset < 0 || alpha255 == 0) {
        return;
    }
    const int64_t last_off = (int64_t)dst_offset + (int64_t)(height - 1) * dst_stride + width;
    if (last_off > dst_len) return;
    if (alpha255 >= 255) {
        fl_blend_rect_core(dst, dst_offset, dst_stride, src, width, height, mode, 0, 255);
        return;
    }
    fl_blend_rect_core(dst, dst_offset, dst_stride, src, width, height, mode, 1, alpha255);
}

FL_EXPORT void fastlottie_blend_subrect_alpha(
    uint32_t *dst, int32_t dst_len, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t src_len, int32_t src_offset, int32_t src_stride,
    int32_t width, int32_t height, int32_t mode, uint32_t alpha255
) {
    if (!dst || dst_len <= 0 || !src || src_len <= 0 || width <= 0 || height <= 0 ||
        dst_stride <= 0 || src_stride <= 0 || dst_offset < 0 || src_offset < 0 || alpha255 == 0) {
        return;
    }
    const int64_t last_dst = (int64_t)dst_offset + (int64_t)(height - 1) * dst_stride + width;
    const int64_t last_src = (int64_t)src_offset + (int64_t)(height - 1) * src_stride + width;
    if (last_dst > dst_len || last_src > src_len) return;
    if (src_offset == 0 && src_stride == width) {
        fastlottie_blend_rect_alpha(dst, dst_len, dst_offset, dst_stride, src, width, height, mode, alpha255);
        return;
    }
    const int has_alpha = alpha255 < 255;
    if (!has_alpha) alpha255 = 255;
    for (int32_t y = 0; y < height; ++y) {
        fl_blend_rect_core(
            dst,
            dst_offset + (int32_t)((int64_t)y * dst_stride),
            dst_stride,
            src + src_offset + (int64_t)y * src_stride,
            width,
            1,
            mode,
            has_alpha,
            alpha255
        );
    }
}

// Fast native compositor for SVG/Lottie mattes, SourceAlpha, Porter-Duff
// dstIn/dstOut/srcIn, and mode color-filter srcIn (feDropShadow).
// op:
//   0 = dstIn (alpha)
//   1 = dstOut (inverted alpha)
//   2 = srcIn
//   3 = bt709 luminance -> dstIn
//   4 = bt709 luminance -> dstOut
//   5 = bt601 luma -> dstIn
//   6 = bt601 luma -> dstOut
//   7 = sourceAlpha -> srcOver
//   8 = colorFilter.mode(param_premul, srcIn) -> srcOver
FL_EXPORT void fastlottie_matte_composite(
    uint32_t *dst, int32_t dst_len, int32_t dst_offset, int32_t dst_stride,
    const uint32_t *src, int32_t src_len, int32_t src_offset, int32_t src_stride,
    int32_t width, int32_t height, int32_t op, uint32_t param_premul
) {
    if (!dst || dst_len <= 0 || !src || src_len <= 0 || width <= 0 || height <= 0 ||
        dst_stride <= 0 || src_stride <= 0 || dst_offset < 0 || src_offset < 0) {
        return;
    }
    const int64_t last_dst = (int64_t)dst_offset + (int64_t)(height - 1) * dst_stride + width;
    const int64_t last_src = (int64_t)src_offset + (int64_t)(height - 1) * src_stride + width;
    if (last_dst > dst_len || last_src > src_len) return;

    switch (op) {
        case 0: // dstIn
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const uint8_t a_idx_arr[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
                const uint8x16_t a_idx = vld1q_u8(a_idx_arr);
                const uint16x8_t bias = vdupq_n_u16(128);
                for (; x <= width - 4; x += 4) {
                    const uint8x16_t sv = vreinterpretq_u8_u32(vld1q_u32(s + x));
                    const uint8x16_t sa = vqtbl1q_u8(sv, a_idx);
                    const uint8x16_t dv = vreinterpretq_u8_u32(vld1q_u32(d + x));
                    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(dv), vget_low_u8(sa));
                    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(dv), vget_high_u8(sa));
                    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
                    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
                    vst1q_u32(d + x, vreinterpretq_u32_u8(vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8))));
                }
#endif
                for (; x < width; ++x) {
                    const uint32_t sa = s[x] >> 24;
                    if (sa == 255) continue;
                    d[x] = sa == 0 ? 0 : scale_premul_255(d[x], sa);
                }
            }
            return;

        case 1: // dstOut
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const uint8_t a_idx_arr[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
                const uint8x16_t a_idx = vld1q_u8(a_idx_arr);
                const uint16x8_t bias = vdupq_n_u16(128);
                for (; x <= width - 4; x += 4) {
                    const uint8x16_t sv = vreinterpretq_u8_u32(vld1q_u32(s + x));
                    const uint8x16_t inv_sa = vmvnq_u8(vqtbl1q_u8(sv, a_idx));
                    const uint8x16_t dv = vreinterpretq_u8_u32(vld1q_u32(d + x));
                    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(dv), vget_low_u8(inv_sa));
                    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(dv), vget_high_u8(inv_sa));
                    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
                    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
                    vst1q_u32(d + x, vreinterpretq_u32_u8(vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8))));
                }
#endif
                for (; x < width; ++x) {
                    const uint32_t sa = s[x] >> 24;
                    if (sa == 0) continue;
                    d[x] = sa == 255 ? 0 : scale_premul_255(d[x], 255u - sa);
                }
            }
            return;

        case 2: // srcIn
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const uint8_t a_idx_arr[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
                const uint8x16_t a_idx = vld1q_u8(a_idx_arr);
                const uint16x8_t bias = vdupq_n_u16(128);
                for (; x <= width - 4; x += 4) {
                    const uint8x16_t dv = vreinterpretq_u8_u32(vld1q_u32(d + x));
                    const uint8x16_t da = vqtbl1q_u8(dv, a_idx);
                    const uint8x16_t sv = vreinterpretq_u8_u32(vld1q_u32(s + x));
                    uint16x8_t lo = vmlal_u8(bias, vget_low_u8(sv), vget_low_u8(da));
                    uint16x8_t hi = vmlal_u8(bias, vget_high_u8(sv), vget_high_u8(da));
                    lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
                    hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
                    vst1q_u32(d + x, vreinterpretq_u32_u8(vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8))));
                }
#endif
                for (; x < width; ++x) {
                    const uint32_t da = d[x] >> 24;
                    if (da == 0) { d[x] = 0; continue; }
                    const uint32_t sv = s[x];
                    d[x] = sv == 0 ? 0 : (da == 255 ? sv : scale_premul_255(sv, da));
                }
            }
            return;

        case 3: // bt709 dstIn
        case 4: // bt709 dstOut
        case 5: // bt601 dstIn
        case 6: // bt601 dstOut
        {
            const int invert = (op == 4 || op == 6);
            // Fixed-point 16-bit weights summing to 65536 (exact to <0.5 LSB):
            // BT.709: 0.2126*65536=13933, 0.7152*65536=46871, 0.0722*65536=4732
            // BT.601: 0.299*65536=19595,  0.587*65536=38470,  0.114*65536=7471
            const uint32_t wr = (op <= 4) ? 13933u : 19595u;
            const uint32_t wg = (op <= 4) ? 46871u : 38470u;
            const uint32_t wb = (op <= 4) ? 4732u  : 7471u;
            // Note: In SVG & Lottie, VectorColorFilter.matrix operates on
            // unpremultiplied RGB: luma_alpha = wr*R_straight + wg*G_straight + wb*B_straight.
            // Because VectorCanvasEffects.compositeMatte applies the luminance
            // matrix BEFORE multiplying by matte alpha (or on premultiplied pixels
            // with alpha already baked in for opaque matte):
            // Wait: match software_backend.dart exact semantics (unpremul RGB -> luma)!
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                for (int32_t x = 0; x < width; ++x) {
                    const uint32_t px = s[x];
                    const uint32_t a = px >> 24;
                    uint32_t outA;
                    if (a == 0 || (px & 0x00FFFFFFu) == 0) {
                        outA = 0;
                    } else if (a == 255u) {
                        const uint32_t r = (px >> 16) & 255u;
                        const uint32_t g = (px >> 8) & 255u;
                        const uint32_t b = px & 255u;
                        outA = (r * wr + g * wg + b * wb + 32768u) >> 16;
                        if (outA > 255u) outA = 255u;
                    } else {
                        uint32_t r = ((px >> 16) & 255u) * 255u / a;
                        uint32_t g = ((px >> 8) & 255u) * 255u / a;
                        uint32_t b = (px & 255u) * 255u / a;
                        if (r > 255u) r = 255u;
                        if (g > 255u) g = 255u;
                        if (b > 255u) b = 255u;
                        outA = (r * wr + g * wg + b * wb + 32768u) >> 16;
                        if (outA > 255u) outA = 255u;
                    }
                    const uint32_t factor = invert ? (255u - outA) : outA;
                    if (factor == 0) {
                        d[x] = 0;
                    } else if (factor != 255u) {
                        d[x] = scale_premul_255(d[x], factor);
                    }
                }
            }
            return;
        }

        case 7: // sourceAlpha -> srcOver
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                for (int32_t x = 0; x < width; ++x) {
                    const uint32_t sa = s[x] & 0xFF000000u;
                    if (sa == 0) continue;
                    d[x] = sa == 0xFF000000u ? sa : blend_src_over(sa, d[x]);
                }
            }
            return;

        case 8: // mode_srcIn(param_premul) -> srcOver (FeDropShadow fast path!)
            for (int32_t y = 0; y < height; ++y) {
                uint32_t *d = dst + dst_offset + (int64_t)y * dst_stride;
                const uint32_t *s = src + src_offset + (int64_t)y * src_stride;
                int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const uint8_t a_idx_arr[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
                const uint8x16_t a_idx = vld1q_u8(a_idx_arr);
                const uint16x8_t bias = vdupq_n_u16(128);
                const uint8x16_t cvec = vreinterpretq_u8_u32(vdupq_n_u32(param_premul));
                for (; x <= width - 4; x += 4) {
                    const uint32x4_t s32 = vld1q_u32(s + x);
                    if (vmaxvq_u32(s32) == 0) continue;
                    const uint8x16_t sa = vqtbl1q_u8(vreinterpretq_u8_u32(s32), a_idx);
                    // tinted = scale_premul_255(param_premul, sa)
                    uint16x8_t tlo = vmlal_u8(bias, vget_low_u8(cvec), vget_low_u8(sa));
                    uint16x8_t thi = vmlal_u8(bias, vget_high_u8(cvec), vget_high_u8(sa));
                    tlo = vaddq_u16(tlo, vshrq_n_u16(tlo, 8));
                    thi = vaddq_u16(thi, vshrq_n_u16(thi, 8));
                    const uint8x16_t tinted = vcombine_u8(vshrn_n_u16(tlo, 8), vshrn_n_u16(thi, 8));
                    // srcOver(tinted, dst)
                    const uint8x16_t inv_ta = vmvnq_u8(vqtbl1q_u8(tinted, a_idx));
                    const uint8x16_t dv = vreinterpretq_u8_u32(vld1q_u32(d + x));
                    uint16x8_t dlo = vmlal_u8(bias, vget_low_u8(dv), vget_low_u8(inv_ta));
                    uint16x8_t dhi = vmlal_u8(bias, vget_high_u8(dv), vget_high_u8(inv_ta));
                    dlo = vaddq_u16(dlo, vshrq_n_u16(dlo, 8));
                    dhi = vaddq_u16(dhi, vshrq_n_u16(dhi, 8));
                    const uint8x16_t scaled_d = vcombine_u8(vshrn_n_u16(dlo, 8), vshrn_n_u16(dhi, 8));
                    vst1q_u32(d + x, vreinterpretq_u32_u8(vqaddq_u8(tinted, scaled_d)));
                }
#endif
                for (; x < width; ++x) {
                    const uint32_t sa = s[x] >> 24;
                    if (sa == 0) continue;
                    const uint32_t tinted = sa == 255u ? param_premul : scale_premul_255(param_premul, sa);
                    if (tinted == 0) continue;
                    d[x] = (tinted >> 24) == 255u ? tinted : blend_src_over(tinted, d[x]);
                }
            }
            return;
    }
}

FL_EXPORT void fastlottie_blend_solid_v2(
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const int32_t *spans, int32_t count,
    uint32_t color, int32_t mode
) {
    if (!dst || dst_len <= 0 || stride <= 0 || !spans || count <= 0 || color == 0) return;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    if (mode == 1 || mode == 2) {
        const uint8_t indices[16] = {3,3,3,3, 7,7,7,7, 11,11,11,11, 15,15,15,15};
        const uint8x16_t alpha_indices = vld1q_u8(indices);
        const uint16x8_t bias = vdupq_n_u16(128);
        uint32_t prev_src = 0, prev_dst = 0, result = 0;
        for (int i = 0; i < count * 2; i += 2) {
            const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
            const uint32_t s = scale_premul(color, (run & 255) + 1);
            if (s == 0) continue;
            const int y = (int)(xy >> 16) - origin_y;
            const int x = (int)(xy & 65535) - origin_x;
            const int len = (int)(run >> 8);
            const int64_t row_off = (int64_t)y * stride + x;
            if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
            uint32_t *row = dst + row_off;
            int p = 0;
            if (len >= 4) {
                const uint8x16_t a = vreinterpretq_u8_u32(vdupq_n_u32(s));
                if (mode == 1) {
                    const uint8x16_t inv_sa = vdupq_n_u8((uint8_t)(255 - (s >> 24)));
                    const uint8x8_t al = vget_low_u8(a), ah = vget_high_u8(a);
                    const uint8x8_t inv_sal = vget_low_u8(inv_sa);
                    const uint8x8_t inv_sah = vget_high_u8(inv_sa);
                    for (; p <= len - 4; p += 4) {
                        const uint8x16_t b = vreinterpretq_u8_u32(vld1q_u32(row + p));
                        const uint8x16_t inv_da = vmvnq_u8(vqtbl1q_u8(b, alpha_indices));
                        const uint8x8_t bl = vget_low_u8(b), bh = vget_high_u8(b);
                        uint16x8_t lo = vmlal_u8(bias, al, bl);
                        uint16x8_t hi = vmlal_u8(bias, ah, bh);
                        lo = vmlal_u8(lo, al, vget_low_u8(inv_da));
                        hi = vmlal_u8(hi, ah, vget_high_u8(inv_da));
                        lo = vmlal_u8(lo, bl, inv_sal);
                        hi = vmlal_u8(hi, bh, inv_sah);
                        lo = vaddq_u16(lo, vshrq_n_u16(lo, 8));
                        hi = vaddq_u16(hi, vshrq_n_u16(hi, 8));
                        vst1q_u32(
                            row + p,
                            vreinterpretq_u32_u8(
                                vcombine_u8(vshrn_n_u16(lo, 8), vshrn_n_u16(hi, 8))
                            )
                        );
                    }
                } else {
                    for (; p <= len - 4; p += 4) {
                        const uint8x16_t b = vreinterpretq_u8_u32(vld1q_u32(row + p));
                        vst1q_u32(
                            row + p,
                            vreinterpretq_u32_u8(fl_neon_blend_screen_4(a, b, bias))
                        );
                    }
                }
            }
            for (; p < len; ++p) {
                const uint32_t d = row[p];
                if (s != prev_src || d != prev_dst) {
                    prev_src = s;
                    prev_dst = d;
                    result = blend_pixel(s, d, mode);
                }
                row[p] = result;
            }
        }
        return;
    }
#endif
    uint32_t prev_src = 0, prev_dst = 0, result = 0;
    for (int i = 0; i < count * 2; i += 2) {
        const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
        const uint32_t s = scale_premul(color, (run & 255) + 1);
        if (s == 0) continue;
        const int y = (int)(xy >> 16) - origin_y;
        const int x = (int)(xy & 65535) - origin_x;
        const int len = (int)(run >> 8);
        const int64_t row_off = (int64_t)y * stride + x;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
        uint32_t *row = dst + row_off;
        for (int p = 0; p < len; ++p) {
            const uint32_t d = row[p];
            if (s != prev_src || d != prev_dst) {
                prev_src = s;
                prev_dst = d;
                result = blend_pixel(s, d, mode);
            }
            row[p] = result;
        }
    }
}

/* Dart's radial loop uses float32 sqrt for groups of four, and double
 * precision for the tail. Preserve that rounding and the span phase here. */
static inline int gradient_index(double t) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    // Treat non-finite transform results safely before converting to an index.
    return !(t > 0.0) ? 0 : (t >= 1.0 ? 1023 : (int)(t * 1023.0 + 0.5));
}

static inline int gradient_index_f32(float t) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    return !(t < 1.0f) ? 1023 : (!(t > 0.0f) ? 0 : (int)((double)t * 1023.0 + 0.5));
}

static inline void gradient_sqrt4(
    double s0, double s1, double s2, double s3, float out[4]
) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    float in[4] = {(float)s0, (float)s1, (float)s2, (float)s3};
    vst1q_f32(out, vsqrtq_f32(vld1q_f32(in)));
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
    __m128 q4 = _mm_set_ps((float)s3, (float)s2, (float)s1, (float)s0);
    _mm_storeu_ps(out, _mm_sqrt_ps(q4));
#elif defined(__wasm_simd128__)
    v128_t q4 = wasm_f32x4_make((float)s0, (float)s1, (float)s2, (float)s3);
    wasm_v128_store(out, wasm_f32x4_sqrt(q4));
#else
    out[0] = sqrtf((float)s0);
    out[1] = sqrtf((float)s1);
    out[2] = sqrtf((float)s2);
    out[3] = sqrtf((float)s3);
#endif
}

static inline void fill_solid_run(uint32_t* row, int len, uint32_t effSrc) {
    if (effSrc == 0) return;
    const uint32_t sa = effSrc >> 24;
    if (sa == 255) {
        int p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
        if (len >= 4) {
            uint32x4_t val4 = vdupq_n_u32(effSrc);
            for (; p <= len - 16; p += 16) {
                vst1q_u32(row + p + 0, val4);
                vst1q_u32(row + p + 4, val4);
                vst1q_u32(row + p + 8, val4);
                vst1q_u32(row + p + 12, val4);
            }
            for (; p <= len - 4; p += 4) vst1q_u32(row + p, val4);
            vst1q_u32(row + len - 4, val4);
            return;
        }
#elif defined(__SSE2__) || defined(_M_X64)
        __m128i val4 = _mm_set1_epi32((int)effSrc);
        for (; p <= len - 4; p += 4) _mm_storeu_si128((__m128i*)(row + p), val4);
#elif defined(__wasm_simd128__)
        v128_t val4 = wasm_i32x4_splat((int32_t)effSrc);
        for (; p <= len - 4; p += 4) wasm_v128_store(row + p, val4);
#endif
        for (; p < len; ++p) row[p] = effSrc;
    } else {
        const uint32_t ia = 255 - sa;
        int p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
        if (len >= 4) {
            uint8x16_t s16 = vreinterpretq_u8_u32(vdupq_n_u32(effSrc));
            uint8x8_t ia8 = vdup_n_u8((uint8_t)ia);
            uint16x8_t c128 = vdupq_n_u16(128);
            for (; p <= len - 8; p += 8) {
                uint8x16_t d0 = vld1q_u8((const uint8_t*)(row + p));
                uint8x16_t d1 = vld1q_u8((const uint8_t*)(row + p + 4));
                uint16x8_t p0lo = vmlal_u8(c128, vget_low_u8(d0), ia8);
                uint16x8_t p0hi = vmlal_u8(c128, vget_high_u8(d0), ia8);
                uint16x8_t p1lo = vmlal_u8(c128, vget_low_u8(d1), ia8);
                uint16x8_t p1hi = vmlal_u8(c128, vget_high_u8(d1), ia8);
                uint8x8_t r0lo = vshrn_n_u16(vaddq_u16(p0lo, vshrq_n_u16(p0lo, 8)), 8);
                uint8x8_t r0hi = vshrn_n_u16(vaddq_u16(p0hi, vshrq_n_u16(p0hi, 8)), 8);
                uint8x8_t r1lo = vshrn_n_u16(vaddq_u16(p1lo, vshrq_n_u16(p1lo, 8)), 8);
                uint8x8_t r1hi = vshrn_n_u16(vaddq_u16(p1hi, vshrq_n_u16(p1hi, 8)), 8);
                vst1q_u8((uint8_t*)(row + p), vaddq_u8(s16, vcombine_u8(r0lo, r0hi)));
                vst1q_u8((uint8_t*)(row + p + 4), vaddq_u8(s16, vcombine_u8(r1lo, r1hi)));
            }
            for (; p <= len - 4; p += 4) {
                uint8x16_t d16 = vld1q_u8((const uint8_t*)(row + p));
                uint16x8_t prod_lo = vmlal_u8(c128, vget_low_u8(d16), ia8);
                uint16x8_t prod_hi = vmlal_u8(c128, vget_high_u8(d16), ia8);
                uint16x8_t term_lo = vaddq_u16(prod_lo, vshrq_n_u16(prod_lo, 8));
                uint16x8_t term_hi = vaddq_u16(prod_hi, vshrq_n_u16(prod_hi, 8));
                uint8x16_t out16 = vaddq_u8(
                    s16, vcombine_u8(vshrn_n_u16(term_lo, 8), vshrn_n_u16(term_hi, 8))
                );
                vst1q_u8((uint8_t*)(row + p), out16);
            }
        }
#elif defined(__SSE2__) || defined(_M_X64)
        if (len >= 4) {
            __m128i s16 = _mm_set1_epi32((int)effSrc);
            __m128i ia16 = _mm_set1_epi16((short)ia);
            __m128i c128 = _mm_set1_epi16(128);
            __m128i zero = _mm_setzero_si128();
            for (; p <= len - 4; p += 4) {
                __m128i d16 = _mm_loadu_si128((const __m128i*)(row + p));
                __m128i d_lo = fl_sse2_scale255_16(_mm_unpacklo_epi8(d16, zero), ia16, c128);
                __m128i d_hi = fl_sse2_scale255_16(_mm_unpackhi_epi8(d16, zero), ia16, c128);
                _mm_storeu_si128((__m128i*)(row + p), _mm_add_epi8(s16, _mm_packus_epi16(d_lo, d_hi)));
            }
        }
#elif defined(__wasm_simd128__)
        if (len >= 4) {
            v128_t s16 = wasm_i32x4_splat((int32_t)effSrc);
            v128_t ia16 = wasm_i8x16_splat((int8_t)ia);
            v128_t c128 = wasm_i16x8_splat(128);
            for (; p <= len - 4; p += 4) {
                v128_t d16 = wasm_v128_load(row + p);
                v128_t scaled = fl_wasm_scale255_u8x16(d16, ia16, c128);
                wasm_v128_store(row + p, wasm_i8x16_add(s16, scaled));
            }
        }
#endif
        for (; p < len; ++p) {
            const uint32_t d = row[p];
            row[p] = (d == 0) ? effSrc : src_over_ia(effSrc, d, ia);
        }
    }
}

// Clipped, integer-aligned rectangles have constant coverage throughout.
// Skip the cell plane, edge traversal and span packing entirely.
FL_EXPORT void fastvector_fill_rect(
    uint32_t* dst, int32_t stride, int32_t width, int32_t height, uint32_t color
) {
    if (!dst || width <= 0 || height <= 0 || stride < width ||
        (int64_t)stride * height > INT32_MAX) return;
    if (width == stride) {
        fill_solid_run(dst, width * height, color);
        return;
    }
    for (int32_t y = 0; y < height; y++) {
        fill_solid_run(dst + (size_t)y * stride, width, color);
    }
}

static FL_ALWAYS_INLINE void gradient_store4_src_over_unscaled(
    uint32_t* dst, uint32_t c0, uint32_t c1, uint32_t c2, uint32_t c3
) {
    if ((c0 & c1 & c2 & c3) >= 0xFF000000U) {
        dst[0] = c0;
        dst[1] = c1;
        dst[2] = c2;
        dst[3] = c3;
        return;
    }
    if ((c0 | c1 | c2 | c3) == 0) return;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint32_t arr[4] = {c0, c1, c2, c3};
    fl_neon_src_over_u8x16(
        dst, vreinterpretq_u8_u32(vld1q_u32(arr)),
        fl_neon_alpha_indices(), vdupq_n_u16(128)
    );
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
    fl_sse2_src_over_u32x4(dst, _mm_set_epi32((int)c3, (int)c2, (int)c1, (int)c0));
#elif defined(__wasm_simd128__)
    fl_wasm_src_over_u8x16(
        dst, wasm_i32x4_make((int32_t)c0, (int32_t)c1, (int32_t)c2, (int32_t)c3),
        fl_wasm_alpha_indices(), wasm_i16x8_splat(128)
    );
#else
    store_src_over(dst + 0, c0);
    store_src_over(dst + 1, c1);
    store_src_over(dst + 2, c2);
    store_src_over(dst + 3, c3);
#endif
}

static FL_ALWAYS_INLINE void gradient_store4_src_over_scaled(
    uint32_t* dst,
    uint32_t c0, uint32_t c1, uint32_t c2, uint32_t c3,
    uint32_t opacity, uint32_t cov,
    int has_opacity, int has_cov
) {
    if ((c0 | c1 | c2 | c3) == 0) return;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint32_t arr[4] = {c0, c1, c2, c3};
    const uint16x8_t c128 = vdupq_n_u16(128);
    uint8x16_t s16 = vreinterpretq_u8_u32(vld1q_u32(arr));
    if (has_opacity) {
        s16 = fl_neon_scale255_u8x16(s16, vdupq_n_u8((uint8_t)opacity), c128);
    }
    if (has_cov) {
        s16 = fl_neon_scale256_u8x16(s16, vdup_n_u8((uint8_t)cov), c128);
    }
    fl_neon_src_over_u8x16(dst, s16, fl_neon_alpha_indices(), c128);
#elif defined(__SSE2__) || defined(_M_X64) || (defined(_M_IX86_FP) && _M_IX86_FP >= 2)
    const __m128i zero = _mm_setzero_si128();
    const __m128i c128 = _mm_set1_epi16(128);
    __m128i s16 = _mm_set_epi32((int)c3, (int)c2, (int)c1, (int)c0);
    __m128i s_lo = _mm_unpacklo_epi8(s16, zero);
    __m128i s_hi = _mm_unpackhi_epi8(s16, zero);
    if (has_opacity) {
        const __m128i op16 = _mm_set1_epi16((short)opacity);
        s_lo = fl_sse2_scale255_16(s_lo, op16, c128);
        s_hi = fl_sse2_scale255_16(s_hi, op16, c128);
    }
    if (has_cov) {
        const __m128i cov16 = _mm_set1_epi16((short)cov);
        s_lo = _mm_srli_epi16(_mm_add_epi16(_mm_mullo_epi16(s_lo, cov16), c128), 8);
        s_hi = _mm_srli_epi16(_mm_add_epi16(_mm_mullo_epi16(s_hi, cov16), c128), 8);
    }
    fl_sse2_src_over_u32x4(dst, _mm_packus_epi16(s_lo, s_hi));
#elif defined(__wasm_simd128__)
    const v128_t c128 = wasm_i16x8_splat(128);
    v128_t s16 = wasm_i32x4_make((int32_t)c0, (int32_t)c1, (int32_t)c2, (int32_t)c3);
    if (has_opacity) {
        s16 = fl_wasm_scale255_u8x16(s16, wasm_i8x16_splat((int8_t)opacity), c128);
    }
    if (has_cov) {
        s16 = fl_wasm_scale256_u8x16(s16, wasm_i16x8_splat((int16_t)cov), c128);
    }
    fl_wasm_src_over_u8x16(dst, s16, fl_wasm_alpha_indices(), c128);
#else
    if (has_opacity) {
        c0 = scale_premul_255(c0, opacity);
        c1 = scale_premul_255(c1, opacity);
        c2 = scale_premul_255(c2, opacity);
        c3 = scale_premul_255(c3, opacity);
    }
    if (has_cov) {
        c0 = scale_premul(c0, cov);
        c1 = scale_premul(c1, cov);
        c2 = scale_premul(c2, cov);
        c3 = scale_premul(c3, cov);
    }
    store_src_over(dst + 0, c0);
    store_src_over(dst + 1, c1);
    store_src_over(dst + 2, c2);
    store_src_over(dst + 3, c3);
#endif
}

static inline int fl_lut_is_opaque(const uint32_t* lut) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    uint32x4_t acc0 = vdupq_n_u32(0xFF000000U);
    uint32x4_t acc1 = acc0;
    for (int i = 0; i < 1024; i += 8) {
        acc0 = vandq_u32(acc0, vld1q_u32(lut + i));
        acc1 = vandq_u32(acc1, vld1q_u32(lut + i + 4));
    }
    return vminvq_u32(vandq_u32(acc0, acc1)) >= 0xFF000000U;
#else
    uint32_t acc = 0xFF000000U;
    for (int i = 0; i < 1024; ++i) acc &= lut[i];
    return acc >= 0xFF000000U;
#endif
}

static inline void fl_prescale_lut(
    const uint32_t* src, uint32_t* dst, uint32_t opacity
) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint8x16_t vop = vdupq_n_u8((uint8_t)opacity);
    const uint16x8_t c128 = vdupq_n_u16(128);
    for (int i = 0; i < 1024; i += 4) {
        uint8x16_t s = vreinterpretq_u8_u32(vld1q_u32(src + i));
        vst1q_u32(dst + i, vreinterpretq_u32_u8(fl_neon_scale255_u8x16(s, vop, c128)));
    }
#else
    for (int i = 0; i < 1024; ++i) dst[i] = scale_premul_255(src[i], opacity);
#endif
}

static inline void fl_copy_reverse_u32(
    uint32_t* dst, const uint32_t* src, int n
) {
    int k = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    for (; k <= n - 4; k += 4) {
        const uint32x4_t v = vld1q_u32(src + n - 4 - k);
        const uint32x4_t rev64 = vrev64q_u32(v);
        const uint32x4_t rev = vextq_u32(rev64, rev64, 2);
        vst1q_u32(dst + k, rev);
    }
#endif
    for (; k < n; ++k) {
        dst[k] = src[n - 1 - k];
    }
}

static inline void fl_blend_forward_u32(
    uint32_t* dst, const uint32_t* src, int n
) {
    int k = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint8x16_t aidx = fl_neon_alpha_indices();
    const uint16x8_t c128 = vdupq_n_u16(128);
    for (; k <= n - 4; k += 4) {
        const uint32x4_t sv = vld1q_u32(src + k);
        if (vmaxvq_u32(sv) == 0) continue;
        if (vminvq_u32(sv) >= 0xFF000000U) {
            vst1q_u32(dst + k, sv);
            continue;
        }
        fl_neon_src_over_u8x16(dst + k, vreinterpretq_u8_u32(sv), aidx, c128);
    }
#endif
    for (; k < n; ++k) {
        store_src_over(dst + k, src[k]);
    }
}

static inline void fl_blend_reverse_u32(
    uint32_t* dst, const uint32_t* src, int n
) {
    int k = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const uint8x16_t aidx = fl_neon_alpha_indices();
    const uint16x8_t c128 = vdupq_n_u16(128);
    for (; k <= n - 4; k += 4) {
        const uint32x4_t v = vld1q_u32(src + n - 4 - k);
        if (vmaxvq_u32(v) == 0) continue;
        const uint32x4_t rev64 = vrev64q_u32(v);
        const uint32x4_t rev = vextq_u32(rev64, rev64, 2);
        if (vminvq_u32(rev) >= 0xFF000000U) {
            vst1q_u32(dst + k, rev);
            continue;
        }
        fl_neon_src_over_u8x16(dst + k, vreinterpretq_u8_u32(rev), aidx, c128);
    }
#endif
    for (; k < n; ++k) {
        store_src_over(dst + k, src[n - 1 - k]);
    }
}

static inline int fl_simd_bit_test64(const uint64_t* row, int32_t tx) {
    return (int)((row[tx >> 6] >> (tx & 63)) & 1u);
}

static inline void fl_simd_copy_dirty_span(
    uint32_t* dst_row, const uint32_t* tmp,
    int32_t sp_x, int32_t sp_y, int32_t sp_len,
    const uint64_t* dirty_bits, int32_t dirty_words
) {
    const uint64_t* act_row = dirty_bits + (size_t)(sp_y >> 3) * dirty_words;
    const int32_t sp_x1 = sp_x + sp_len;
    int32_t t = sp_x >> 3;
    const int32_t t1 = (sp_x1 - 1) >> 3;
    while (t <= t1) {
        if (!fl_simd_bit_test64(act_row, t)) { t++; continue; }
        int32_t te = t + 1;
        while (te <= t1 && fl_simd_bit_test64(act_row, te)) te++;
        const int32_t px0 = (t << 3) > sp_x ? (t << 3) : sp_x;
        const int32_t px1 = (te << 3) < sp_x1 ? (te << 3) : sp_x1;
        if (px0 < px1) {
            memcpy(dst_row + (px0 - sp_x), tmp + (px0 - sp_x),
                   (size_t)(px1 - px0) * sizeof(uint32_t));
        }
        t = te;
    }
}

static FL_ALWAYS_INLINE void gradient_linear_src_over_impl(
    uint32_t* dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t* spans, int32_t count, const uint32_t* lut,
    uint32_t opacity,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    int masked, int32_t opaque_hint,
    const uint64_t* dirty_bits, int32_t dirty_words
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    uint32_t tmp_stack[4096];
    const double gx = ex - sx, gy = ey - sy;
    const double len_sq = gx * gx + gy * gy;
    if (!(len_sq > 1e-12)) {
        const uint32_t c = (opacity == 255) ? lut[0] : scale_premul_255(lut[0], opacity);
        if (!masked) {
            fastlottie_fill_solid_spans_v2(dst, dst_len, ox, oy, stride, spans, count, c);
            return;
        }
        for (int i = 0; i < count * 2; i += 2) {
            const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
            const int x = xy & 65535, y = xy >> 16;
            const int len = run >> 8;
            const uint32_t cov = (run & 255) + 1;
            const int64_t row_off = (int64_t)(y - oy) * stride + x - ox;
            if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
            uint32_t* dst_row = dst + row_off;
            uint32_t* heap_tmp = NULL;
            uint32_t* row = tmp_stack;
            if (len > 4096) {
                heap_tmp = (uint32_t*)malloc((size_t)len * sizeof(uint32_t));
                if (!heap_tmp) continue;
                row = heap_tmp;
            }
            const uint32_t eff = (cov == 256) ? c : scale_premul(c, cov);
            if ((eff >> 24) < 255) memcpy(row, dst_row, (size_t)len * sizeof(uint32_t));
            fill_solid_run(row, len, eff);
            fl_simd_copy_dirty_span(dst_row, row, x, y, len, dirty_bits, dirty_words);
            if (heap_tmp) free(heap_tmp);
        }
        return;
    }
    const double inv_len_sq = 1.0 / len_sq;
    const double dtx = (ia * gx + ib * gy) * inv_len_sq;
    uint32_t scaled_lut[1024];
    int full_opacity = (opacity == 255);
    const int opaque_lut = full_opacity && (opaque_hint >= 0 ? opaque_hint : fl_lut_is_opaque(lut));
    if (!full_opacity && count >= 16) {
        fl_prescale_lut(lut, scaled_lut, opacity);
        lut = scaled_lut;
        opacity = 255;
        full_opacity = 1;
    }
    const uint32_t c_lo_base = full_opacity ? lut[0] : scale_premul_255(lut[0], opacity);
    const uint32_t c_hi_base = full_opacity ? lut[1023] : scale_premul_255(lut[1023], opacity);
    double previous_t = 0.0;
    int previous_len = 0;
    uint32_t* previous_row = NULL;
    double previous_tail = 0.0;
    int previous_tail_valid = 0;

    for (int i = 0; i < count * 2; i += 2) {
        const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
        const int x = xy & 65535, y = xy >> 16;
        const int len = run >> 8;
        const uint32_t cov = (run & 255) + 1;
        const int64_t row_off = (int64_t)(y - oy) * stride + x - ox;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
        uint32_t* dst_row = dst + row_off;
        uint32_t* row = dst_row;
        uint32_t* heap_tmp = NULL;
        if (masked) {
            if (len <= 4096) {
                row = tmp_stack;
            } else {
                heap_tmp = (uint32_t*)malloc((size_t)len * sizeof(uint32_t));
                if (!heap_tmp) continue;
                row = heap_tmp;
            }
            if (!(opaque_lut && cov == 256)) {
                memcpy(row, dst_row, (size_t)len * sizeof(uint32_t));
            }
        }
        const double px = x + 0.5, py = y + 0.5;
        const double lx = ia * px + ic * py + itx;
        const double ly = ib * px + id * py + ity;
        double t = ((lx - sx) * gx + (ly - sy) * gy) * inv_len_sq;

        // Equal starting t and step produce identical samples. Only reuse
        // an immediately preceding, fully written, destination-independent run.
        if (!masked && opaque_lut && dtx != 0.0) {
            if (cov == 256 && len >= 16) {
                if (len == previous_len && t == previous_t) {
                    memmove(row, previous_row, (size_t)len * sizeof(uint32_t));
                    previous_row = row;
                    continue;
                }
                // When this row starts at the previous row's second sample,
                // the exact same sequence follows. Copy the shared prefix and
                // evaluate just the one new sample, preserving repeated
                // additions (including floating-point rounding) at the tail.
                if (previous_tail_valid && len == previous_len &&
                    row >= previous_row + previous_len &&
                    t == previous_t + dtx) {
                    memmove(row, previous_row + 1, (size_t)(len - 1) * sizeof(uint32_t));
                    row[len - 1] = lut[gradient_index(previous_tail)];
                    previous_tail += dtx;
                    previous_t = t;
                    previous_row = row;
                    continue;
                }
                previous_t = t;
                previous_len = len;
                previous_row = row;
                previous_tail_valid = 0;
            } else {
                previous_len = 0;
                previous_tail_valid = 0;
            }
        }

        // Vertical/constant linear gradient: entire span shares exact same t!
        if (dtx == 0.0) {
            uint32_t eff = lut[gradient_index(t)];
            if (!full_opacity) eff = scale_premul_255(eff, opacity);
            if (cov != 256) eff = scale_premul(eff, cov);
            fill_solid_run(row, len, eff);
        } else if (t <= 0.0 && dtx < 0.0) {
            // Entire span stays clamped at an endpoint: fill as a solid run.
            const uint32_t eff = (cov == 256) ? c_lo_base : scale_premul(c_lo_base, cov);
            fill_solid_run(row, len, eff);
        } else if (t >= 1.0 && dtx > 0.0) {
            const uint32_t eff = (cov == 256) ? c_hi_base : scale_premul(c_hi_base, cov);
            fill_solid_run(row, len, eff);
        } else {
            int j = 0;
            if (opaque_lut && cov == 256) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const float64x2_t v1023 = vdupq_n_f64(1023.0);
                const float64x2_t vhalf = vdupq_n_f64(0.5);
#endif
                for (; j <= len - 4; j += 4) {
                    const double t0 = t;
                    const double t1 = t0 + dtx;
                    const double t2 = t1 + dtx;
                    const double t3 = t2 + dtx;
                    t = t3 + dtx;
                    if (t0 > 0.0 && t0 < 1.0 && t3 > 0.0 && t3 < 1.0) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                        const float64x2_t vt01 = {t0, t1};
                        const float64x2_t vt23 = {t2, t3};
                        const int64x2_t vi01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt01, v1023), vhalf));
                        const int64x2_t vi23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt23, v1023), vhalf));
                        row[j + 0] = lut[(int)vgetq_lane_s64(vi01, 0)];
                        row[j + 1] = lut[(int)vgetq_lane_s64(vi01, 1)];
                        row[j + 2] = lut[(int)vgetq_lane_s64(vi23, 0)];
                        row[j + 3] = lut[(int)vgetq_lane_s64(vi23, 1)];
#else
                        row[j + 0] = lut[(int)(t0 * 1023.0 + 0.5)];
                        row[j + 1] = lut[(int)(t1 * 1023.0 + 0.5)];
                        row[j + 2] = lut[(int)(t2 * 1023.0 + 0.5)];
                        row[j + 3] = lut[(int)(t3 * 1023.0 + 0.5)];
#endif
                    } else {
                        row[j + 0] = lut[gradient_index(t0)];
                        row[j + 1] = lut[gradient_index(t1)];
                        row[j + 2] = lut[gradient_index(t2)];
                        row[j + 3] = lut[gradient_index(t3)];
                    }
                }
                for (; j < len; ++j) {
                    row[j] = lut[gradient_index(t)];
                    t += dtx;
                }
                if (!masked && previous_len == len && isfinite(t)) {
                    previous_tail = t;
                    previous_tail_valid = 1;
                }
            } else if (full_opacity && cov == 256) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const float64x2_t v1023 = vdupq_n_f64(1023.0);
                const float64x2_t vhalf = vdupq_n_f64(0.5);
#endif
                for (; j <= len - 4; j += 4) {
                    const double t0 = t;
                    const double t1 = t0 + dtx;
                    const double t2 = t1 + dtx;
                    const double t3 = t2 + dtx;
                    t = t3 + dtx;
                    int i0, i1, i2, i3;
                    if (t0 > 0.0 && t0 < 1.0 && t3 > 0.0 && t3 < 1.0) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                        const float64x2_t vt01 = {t0, t1};
                        const float64x2_t vt23 = {t2, t3};
                        const int64x2_t vi01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt01, v1023), vhalf));
                        const int64x2_t vi23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt23, v1023), vhalf));
                        i0 = (int)vgetq_lane_s64(vi01, 0);
                        i1 = (int)vgetq_lane_s64(vi01, 1);
                        i2 = (int)vgetq_lane_s64(vi23, 0);
                        i3 = (int)vgetq_lane_s64(vi23, 1);
#else
                        i0 = (int)(t0 * 1023.0 + 0.5);
                        i1 = (int)(t1 * 1023.0 + 0.5);
                        i2 = (int)(t2 * 1023.0 + 0.5);
                        i3 = (int)(t3 * 1023.0 + 0.5);
#endif
                    } else {
                        i0 = gradient_index(t0);
                        i1 = gradient_index(t1);
                        i2 = gradient_index(t2);
                        i3 = gradient_index(t3);
                    }
                    gradient_store4_src_over_unscaled(
                        row + j, lut[i0], lut[i1], lut[i2], lut[i3]
                    );
                }
                for (; j < len; ++j) {
                    store_src_over(row + j, lut[gradient_index(t)]);
                    t += dtx;
                }
            } else if (full_opacity) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                const float64x2_t v1023 = vdupq_n_f64(1023.0);
                const float64x2_t vhalf = vdupq_n_f64(0.5);
#endif
                for (; j <= len - 4; j += 4) {
                    const double t0 = t;
                    const double t1 = t0 + dtx;
                    const double t2 = t1 + dtx;
                    const double t3 = t2 + dtx;
                    t = t3 + dtx;
                    int i0, i1, i2, i3;
                    if (t0 > 0.0 && t0 < 1.0 && t3 > 0.0 && t3 < 1.0) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                        const float64x2_t vt01 = {t0, t1};
                        const float64x2_t vt23 = {t2, t3};
                        const int64x2_t vi01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt01, v1023), vhalf));
                        const int64x2_t vi23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(vt23, v1023), vhalf));
                        i0 = (int)vgetq_lane_s64(vi01, 0);
                        i1 = (int)vgetq_lane_s64(vi01, 1);
                        i2 = (int)vgetq_lane_s64(vi23, 0);
                        i3 = (int)vgetq_lane_s64(vi23, 1);
#else
                        i0 = (int)(t0 * 1023.0 + 0.5);
                        i1 = (int)(t1 * 1023.0 + 0.5);
                        i2 = (int)(t2 * 1023.0 + 0.5);
                        i3 = (int)(t3 * 1023.0 + 0.5);
#endif
                    } else {
                        i0 = gradient_index(t0);
                        i1 = gradient_index(t1);
                        i2 = gradient_index(t2);
                        i3 = gradient_index(t3);
                    }
                    gradient_store4_src_over_scaled(
                        row + j,
                        lut[i0], lut[i1], lut[i2], lut[i3],
                        255, cov, 0, 1
                    );
                }
                for (; j < len; ++j) {
                    store_src_over(row + j, scale_premul(lut[gradient_index(t)], cov));
                    t += dtx;
                }
            } else if (cov == 256) {
                for (; j <= len - 4; j += 4) {
                    const double t0 = t;
                    const double t1 = t0 + dtx;
                    const double t2 = t1 + dtx;
                    const double t3 = t2 + dtx;
                    t = t3 + dtx;
                    gradient_store4_src_over_scaled(
                        row + j,
                        lut[gradient_index(t0)], lut[gradient_index(t1)],
                        lut[gradient_index(t2)], lut[gradient_index(t3)],
                        opacity, 256, 1, 0
                    );
                }
                for (; j < len; ++j) {
                    store_src_over(row + j, scale_premul_255(lut[gradient_index(t)], opacity));
                    t += dtx;
                }
            } else {
                for (; j <= len - 4; j += 4) {
                    const double t0 = t;
                    const double t1 = t0 + dtx;
                    const double t2 = t1 + dtx;
                    const double t3 = t2 + dtx;
                    t = t3 + dtx;
                    gradient_store4_src_over_scaled(
                        row + j,
                        lut[gradient_index(t0)], lut[gradient_index(t1)],
                        lut[gradient_index(t2)], lut[gradient_index(t3)],
                        opacity, cov, 1, 1
                    );
                }
                for (; j < len; ++j) {
                    uint32_t c = scale_premul_255(lut[gradient_index(t)], opacity);
                    store_src_over(row + j, scale_premul(c, cov));
                    t += dtx;
                }
            }
        }
        if (masked) {
            fl_simd_copy_dirty_span(dst_row, row, x, y, len, dirty_bits, dirty_words);
            if (heap_tmp) free(heap_tmp);
        }
    }
}

static void gradient_linear_src_over(
    uint32_t* dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t* spans, int32_t count, const uint32_t* lut,
    uint32_t opacity,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey
) {
    gradient_linear_src_over_impl(
        dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
        ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 0, -1, NULL, 0
    );
}

static FL_ALWAYS_INLINE void gradient_radial_src_over_impl(
    uint32_t* dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t* spans, int32_t count, const uint32_t* lut,
    uint32_t opacity,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    int masked, int32_t opaque_hint,
    const uint64_t* dirty_bits, int32_t dirty_words
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    uint32_t tmp_stack[4096];
    uint32_t half_colors[2048];
    uint32_t scaled_lut[1024];
    const double gx = ex - sx, gy = ey - sy;
    const double radius = sqrt(gx * gx + gy * gy);
    const double inv = 1.0 / (radius > .001 ? radius : .001);
    const double nia = ia * inv;
    const double nib = ib * inv;
    const double nic = ic * inv;
    const double nid = id * inv;
    const double nitx = (itx - sx) * inv;
    const double nity = (ity - sy) * inv;
    int full_opacity = (opacity == 255);
    const int opaque_lut = full_opacity && (opaque_hint >= 0 ? opaque_hint : fl_lut_is_opaque(lut));
    if (!full_opacity && count >= 16) {
        fl_prescale_lut(lut, scaled_lut, opacity);
        lut = scaled_lut;
        opacity = 255;
        full_opacity = 1;
    }
    const uint32_t c_end_raw = lut[1023];
    const uint32_t c_end_op = full_opacity ? c_end_raw : scale_premul_255(c_end_raw, opacity);
    const int axis_x = (nib == 0.0);

    // Centered radial rows can reuse reflected rows (vertical) and mirrored
    // halves (horizontal) whenever normalized coordinates match IEEE-754 exact.
    int limit = count * 2;
    const int can_reflect = !masked && axis_x && nic == 0.0;
    for (int i = 0; i < limit; i += 2) {
        const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
        const int x = xy & 65535, y = xy >> 16;
        const int len = run >> 8;
        const uint32_t cov = (run & 255) + 1;
        const int64_t row_off = (int64_t)(y - oy) * stride + x - ox;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
        uint32_t* dst_row = dst + row_off;
        uint32_t* row = dst_row;
        uint32_t* heap_tmp = NULL;
        if (masked) {
            if (len <= 4096) {
                row = tmp_stack;
            } else {
                heap_tmp = (uint32_t*)malloc((size_t)len * sizeof(uint32_t));
                if (!heap_tmp) continue;
                row = heap_tmp;
            }
            if (!(opaque_lut && cov == 256)) {
                memcpy(row, dst_row, (size_t)len * sizeof(uint32_t));
            }
        }
        const double px = x + 0.5, py = y + 0.5;
        double dx = nia * px + nic * py + nitx;
        double dy = nib * px + nid * py + nity;
        const uint32_t eff_end = cov == 256 ? c_end_op : scale_premul(c_end_op, cov);

        // Fast-path: axis-aligned radial (nib == 0) with analytic circle bounds
        // and exact horizontal + vertical 4-quadrant source-color reuse.
        if (axis_x && nia != 0.0) {
            const double dy2 = dy * dy;
            if (!(dy2 < 1.0)) {
                fill_solid_run(row, len, eff_end);
                if (can_reflect && cov == 256 && i + 2 < limit &&
                    x >= ox && x - ox + len <= stride &&
                    (i == 0 || ((uint32_t)spans[i - 2] >> 16) < (uint32_t)y) &&
                    ((uint32_t)spans[i + 2] >> 16) > (uint32_t)y) {
                    const uint32_t other = (uint32_t)spans[limit - 2];
                    const int other_y = other >> 16;
                    if (other_y > y && (other & 65535) == (uint32_t)x &&
                        spans[limit - 1] == (int32_t)run &&
                        (limit - 2 == i + 2 ||
                         ((uint32_t)spans[limit - 4] >> 16) < (uint32_t)other_y)) {
                        const double other_dy = nid * (other_y + 0.5) + nity;
                        const int64_t other_off = (int64_t)(other_y - oy) * stride + x - ox;
                        if ((other_dy == dy || other_dy == -dy) &&
                            other_off >= row_off + len && other_off + len <= dst_len) {
                            fill_solid_run(dst + other_off, len, eff_end);
                            limit -= 2;
                        }
                    }
                }
                if (masked) {
                    fl_simd_copy_dirty_span(dst_row, row, x, y, len, dirty_bits, dirty_words);
                    if (heap_tmp) free(heap_tmp);
                }
                continue;
            }
            const double hx = sqrt(1.0 - dy2);
            const double t_a = (-hx - dx) / nia;
            const double t_b = (hx - dx) / nia;
            const double t_lo = t_a < t_b ? t_a : t_b;
            const double t_hi = t_a > t_b ? t_a : t_b;
            int j_left = 0;
            int j_right = len;
            if (t_lo > 2.0) {
                j_left = (int)floor(t_lo) - 2;
                if (j_left > len) j_left = len;
            }
            if (t_hi < (double)len - 2.0) {
                j_right = (int)ceil(t_hi) + 2;
                if (j_right < j_left) j_right = j_left;
                if (j_right > len) j_right = len;
            }
            // Check exact horizontal symmetry: dx(j_sum - j) == -dx(j).
            int has_hmirror = 0;
            int j_sum = 0;
            int mid = 0;
            int m_end = 0;
            if (len >= 16 && j_left < j_right) {
                const double sum_d = (-2.0 * dx) / nia;
                if (fabs(sum_d) < 1e9) {
                    const int js = (int)llround(sum_d);
                    const int m = (js + 1) / 2;
                    const int me = (js + 2) / 2;
                    // Verify exact negation at span endpoints and ensure full mirror fits.
                    if (js >= 0 && m > j_left && me <= j_right &&
                        (js - j_left) < len && (js - j_left) >= j_right - 1 &&
                        (dx + (double)js * nia) == -dx &&
                        (dx + (double)(js - 1) * nia) == -(dx + nia)) {
                        // Align j_right symmetrically to j_sum - j_left + 1.
                        j_right = js - j_left + 1;
                        j_sum = js;
                        mid = m;
                        m_end = me;
                        has_hmirror = 1;
                    }
                }
            }
            // Verify j_left is strictly outside the unit circle (preserving exactness).
            if (j_left > 0) {
                // Only skip prefix when dx + j_left * nia matches or is strictly outside.
                while (j_left > 0) {
                    const double dchk = dx + (double)(j_left - 1) * nia;
                    if (dchk * dchk + dy2 >= 1.0) break;
                    j_left--;
                    if (has_hmirror) {
                        if (j_sum - j_left < len) {
                            j_right = j_sum - j_left + 1;
                        } else {
                            has_hmirror = 0;
                        }
                    }
                }
            }
            if (j_left > 0) fill_solid_run(row, j_left, eff_end);
            if (j_right < len) fill_solid_run(row + j_right, len - j_right, eff_end);

            // Check if this span pairs with a vertically reflected bottom row.
            int reflect_matched = 0;
            int64_t other_off = 0;
            if (can_reflect && cov == 256 && i + 2 < limit &&
                x >= ox && x - ox + len <= stride &&
                (i == 0 || ((uint32_t)spans[i - 2] >> 16) < (uint32_t)y) &&
                ((uint32_t)spans[i + 2] >> 16) > (uint32_t)y) {
                const uint32_t other = (uint32_t)spans[limit - 2];
                const int other_y = other >> 16;
                if (other_y > y && (other & 65535) == (uint32_t)x &&
                    spans[limit - 1] == (int32_t)run &&
                    (limit - 2 == i + 2 ||
                     ((uint32_t)spans[limit - 4] >> 16) < (uint32_t)other_y)) {
                    const double other_dy = nid * (other_y + 0.5) + nity;
                    const int64_t ooff = (int64_t)(other_y - oy) * stride + x - ox;
                    if ((other_dy == dy || other_dy == -dy) &&
                        ooff >= row_off + len && ooff + len <= dst_len) {
                        reflect_matched = 1;
                        other_off = ooff;
                    }
                }
            }

            if (j_left < j_right) {
                double dx_cur = dx + (double)j_left * nia;
                const int eval_end = has_hmirror ? m_end : j_right;
                const int eval_count = eval_end - j_left;
                if (opaque_lut && cov == 256) {
                    uint32_t* out = row + j_left;
                    int k = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                    const float32x4_t v1f = vdupq_n_f32(1.0f);
                    const float64x2_t v1023 = vdupq_n_f64(1023.0);
                    const float64x2_t vhalf = vdupq_n_f64(0.5);
                    const float64x2_t vdy2 = vdupq_n_f64(dy2);
                    const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
                    float64x2_t vdx01 = {dx_cur, dx_cur + nia};
                    float64x2_t vdx23 = {dx_cur + 2.0 * nia, dx_cur + 3.0 * nia};
                    const int vec_end = eval_count & ~3;
                    for (; k < vec_end; k += 4) {
                        const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vdy2);
                        const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vdy2);
                        vdx01 = vaddq_f64(vdx01, v4nia);
                        vdx23 = vaddq_f64(vdx23, v4nia);
                        const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                        const float32x4_t t4 = vsqrtq_f32(q4);
                        const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                        const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                        const float64x2_t d23 = vcvt_high_f64_f32(tc);
                        const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                        const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                        out[k + 0] = lut[(int)vgetq_lane_s64(i01, 0)];
                        out[k + 1] = lut[(int)vgetq_lane_s64(i01, 1)];
                        out[k + 2] = lut[(int)vgetq_lane_s64(i23, 0)];
                        out[k + 3] = lut[(int)vgetq_lane_s64(i23, 1)];
                    }
                    dx_cur = vgetq_lane_f64(vdx01, 0);
#else
                    const int vec_end = eval_count & ~3;
                    for (; k < vec_end; k += 4) {
                        const double s0 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s1 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s2 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s3 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        float t4[4];
                        gradient_sqrt4(s0, s1, s2, s3, t4);
                        out[k + 0] = lut[gradient_index_f32(t4[0])];
                        out[k + 1] = lut[gradient_index_f32(t4[1])];
                        out[k + 2] = lut[gradient_index_f32(t4[2])];
                        out[k + 3] = lut[gradient_index_f32(t4[3])];
                    }
#endif
                    for (; k < eval_count; ++k) {
                        const double q = dx_cur * dx_cur + dy2;
                        out[k] = lut[!(q < 1.0) ? 1023 : gradient_index(sqrt(q))];
                        dx_cur += nia;
                    }
                    if (has_hmirror) {
                        const int mir_len = mid - j_left;
                        fl_copy_reverse_u32(row + (j_sum - mid + 1), row + j_left, mir_len);
                    }
                    if (reflect_matched) {
                        memcpy(dst + other_off, row, (size_t)len * sizeof(uint32_t));
                        limit -= 2;
                    }
                } else if (full_opacity && cov == 256 && (has_hmirror || reflect_matched) && eval_count <= 2048) {
                    // Compute source colors once into L1-resident half_colors,
                    // then blend into all 2 or 4 symmetric quadrants!
                    int k = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                    const float32x4_t v1f = vdupq_n_f32(1.0f);
                    const float64x2_t v1023 = vdupq_n_f64(1023.0);
                    const float64x2_t vhalf = vdupq_n_f64(0.5);
                    const float64x2_t vdy2 = vdupq_n_f64(dy2);
                    const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
                    float64x2_t vdx01 = {dx_cur, dx_cur + nia};
                    float64x2_t vdx23 = {dx_cur + 2.0 * nia, dx_cur + 3.0 * nia};
                    const int vec_end = eval_count & ~3;
                    for (; k < vec_end; k += 4) {
                        const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vdy2);
                        const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vdy2);
                        vdx01 = vaddq_f64(vdx01, v4nia);
                        vdx23 = vaddq_f64(vdx23, v4nia);
                        const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                        const float32x4_t t4 = vsqrtq_f32(q4);
                        const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                        const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                        const float64x2_t d23 = vcvt_high_f64_f32(tc);
                        const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                        const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                        half_colors[k + 0] = lut[(int)vgetq_lane_s64(i01, 0)];
                        half_colors[k + 1] = lut[(int)vgetq_lane_s64(i01, 1)];
                        half_colors[k + 2] = lut[(int)vgetq_lane_s64(i23, 0)];
                        half_colors[k + 3] = lut[(int)vgetq_lane_s64(i23, 1)];
                    }
                    dx_cur = vgetq_lane_f64(vdx01, 0);
#else
                    const int vec_end = eval_count & ~3;
                    for (; k < vec_end; k += 4) {
                        const double s0 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s1 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s2 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s3 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        float t4[4];
                        gradient_sqrt4(s0, s1, s2, s3, t4);
                        half_colors[k + 0] = lut[gradient_index_f32(t4[0])];
                        half_colors[k + 1] = lut[gradient_index_f32(t4[1])];
                        half_colors[k + 2] = lut[gradient_index_f32(t4[2])];
                        half_colors[k + 3] = lut[gradient_index_f32(t4[3])];
                    }
#endif
                    for (; k < eval_count; ++k) {
                        const double q = dx_cur * dx_cur + dy2;
                        half_colors[k] = lut[!(q < 1.0) ? 1023 : gradient_index(sqrt(q))];
                        dx_cur += nia;
                    }
                    fl_blend_forward_u32(row + j_left, half_colors, eval_count);
                    const int mir_len = has_hmirror ? (mid - j_left) : 0;
                    const int mir_dst = j_sum - mid + 1;
                    if (has_hmirror) {
                        fl_blend_reverse_u32(row + mir_dst, half_colors, mir_len);
                    }
                    if (reflect_matched) {
                        uint32_t* orow = dst + other_off;
                        if (j_left > 0) fill_solid_run(orow, j_left, eff_end);
                        if (j_right < len) fill_solid_run(orow + j_right, len - j_right, eff_end);
                        fl_blend_forward_u32(orow + j_left, half_colors, eval_count);
                        if (has_hmirror) {
                            fl_blend_reverse_u32(orow + mir_dst, half_colors, mir_len);
                        }
                        limit -= 2;
                    }
                } else {
                    const int has_op = !full_opacity;
                    const int has_cov = (cov != 256);
                    int j = j_left;
                    const int vec_end = j_left + ((j_right - j_left) & ~3);
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
                    const float32x4_t v1f = vdupq_n_f32(1.0f);
                    const float64x2_t v1023 = vdupq_n_f64(1023.0);
                    const float64x2_t vhalf = vdupq_n_f64(0.5);
                    const float64x2_t vdy2 = vdupq_n_f64(dy2);
                    const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
                    float64x2_t vdx01 = {dx_cur, dx_cur + nia};
                    float64x2_t vdx23 = {dx_cur + 2.0 * nia, dx_cur + 3.0 * nia};
                    for (; j < vec_end; j += 4) {
                        const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vdy2);
                        const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vdy2);
                        vdx01 = vaddq_f64(vdx01, v4nia);
                        vdx23 = vaddq_f64(vdx23, v4nia);
                        const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                        const float32x4_t t4 = vsqrtq_f32(q4);
                        const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                        const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                        const float64x2_t d23 = vcvt_high_f64_f32(tc);
                        const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                        const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                        const uint32_t c0 = lut[(int)vgetq_lane_s64(i01, 0)];
                        const uint32_t c1 = lut[(int)vgetq_lane_s64(i01, 1)];
                        const uint32_t c2 = lut[(int)vgetq_lane_s64(i23, 0)];
                        const uint32_t c3 = lut[(int)vgetq_lane_s64(i23, 1)];
                        if (!has_op && !has_cov) {
                            gradient_store4_src_over_unscaled(row + j, c0, c1, c2, c3);
                        } else {
                            gradient_store4_src_over_scaled(row + j, c0, c1, c2, c3, opacity, cov, has_op, has_cov);
                        }
                    }
                    dx_cur = vgetq_lane_f64(vdx01, 0);
#else
                    for (; j < vec_end; j += 4) {
                        const double s0 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s1 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s2 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        const double s3 = dx_cur * dx_cur + dy2; dx_cur += nia;
                        float t4[4];
                        gradient_sqrt4(s0, s1, s2, s3, t4);
                        const uint32_t c0 = lut[gradient_index_f32(t4[0])];
                        const uint32_t c1 = lut[gradient_index_f32(t4[1])];
                        const uint32_t c2 = lut[gradient_index_f32(t4[2])];
                        const uint32_t c3 = lut[gradient_index_f32(t4[3])];
                        if (!has_op && !has_cov) {
                            gradient_store4_src_over_unscaled(row + j, c0, c1, c2, c3);
                        } else {
                            gradient_store4_src_over_scaled(row + j, c0, c1, c2, c3, opacity, cov, has_op, has_cov);
                        }
                    }
#endif
                    for (; j < j_right; ++j) {
                        const double q = dx_cur * dx_cur + dy2;
                        uint32_t c = lut[!(q < 1.0) ? 1023 : gradient_index(sqrt(q))];
                        if (has_op) c = scale_premul_255(c, opacity);
                        if (has_cov) c = scale_premul(c, cov);
                        store_src_over(row + j, c);
                        dx_cur += nia;
                    }
                }
            }
            if (masked) {
                fl_simd_copy_dirty_span(dst_row, row, x, y, len, dirty_bits, dirty_words);
                if (heap_tmp) free(heap_tmp);
            }
            continue;
        }

        const int vector_end = len & ~3;
        int j = 0;

        if (len >= 8 && ((fabs(dy) >= 1.0 && dy * nib >= 0.0) ||
                         (fabs(dx) >= 1.0 && dx * nia >= 0.0))) {
            // At least one component stays outside the unit circle.
            fill_solid_run(row, len, eff_end);
        } else if (opaque_lut && cov == 256) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            const float32x4_t v1f = vdupq_n_f32(1.0f);
            const float64x2_t v1023 = vdupq_n_f64(1023.0);
            const float64x2_t vhalf = vdupq_n_f64(0.5);
            const uint32x4_t vend4 = vdupq_n_u32(c_end_raw);
            const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
            const float64x2_t v4nib = vdupq_n_f64(4.0 * nib);
            float64x2_t vdx01 = {dx, dx + nia};
            float64x2_t vdx23 = {dx + 2.0 * nia, dx + 3.0 * nia};
            float64x2_t vdy01 = {dy, dy + nib};
            float64x2_t vdy23 = {dy + 2.0 * nib, dy + 3.0 * nib};
            for (; j < vector_end; j += 4) {
                const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vmulq_f64(vdy01, vdy01));
                const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vmulq_f64(vdy23, vdy23));
                vdx01 = vaddq_f64(vdx01, v4nia);
                vdx23 = vaddq_f64(vdx23, v4nia);
                vdy01 = vaddq_f64(vdy01, v4nib);
                vdy23 = vaddq_f64(vdy23, v4nib);
                if (vgetq_lane_f64(vs01, 0) >= 1.0 && vgetq_lane_f64(vs01, 1) >= 1.0 &&
                    vgetq_lane_f64(vs23, 0) >= 1.0 && vgetq_lane_f64(vs23, 1) >= 1.0) {
                    vst1q_u32(row + j, vend4);
                } else {
                    const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                    const float32x4_t t4 = vsqrtq_f32(q4);
                    const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                    const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                    const float64x2_t d23 = vcvt_high_f64_f32(tc);
                    const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                    const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                    row[j + 0] = lut[(int)vgetq_lane_s64(i01, 0)];
                    row[j + 1] = lut[(int)vgetq_lane_s64(i01, 1)];
                    row[j + 2] = lut[(int)vgetq_lane_s64(i23, 0)];
                    row[j + 3] = lut[(int)vgetq_lane_s64(i23, 1)];
                }
            }
            dx = vgetq_lane_f64(vdx01, 0);
            dy = vgetq_lane_f64(vdy01, 0);
#else
            for (; j < vector_end; j += 4) {
                const double s0 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s1 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s2 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s3 = dx * dx + dy * dy; dx += nia; dy += nib;
                if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
                    row[j + 0] = c_end_raw; row[j + 1] = c_end_raw;
                    row[j + 2] = c_end_raw; row[j + 3] = c_end_raw;
                } else {
                    float t4[4];
                    gradient_sqrt4(s0, s1, s2, s3, t4);
                    row[j + 0] = lut[gradient_index_f32(t4[0])];
                    row[j + 1] = lut[gradient_index_f32(t4[1])];
                    row[j + 2] = lut[gradient_index_f32(t4[2])];
                    row[j + 3] = lut[gradient_index_f32(t4[3])];
                }
            }
#endif
            for (; j < len; ++j) {
                const double q = dx * dx + dy * dy;
                row[j] = lut[!(q < 1.0) ? 1023 : gradient_index(sqrt(q))];
                dx += nia;
                dy += nib;
            }
        } else if (full_opacity && cov == 256) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            const float32x4_t v1f = vdupq_n_f32(1.0f);
            const float64x2_t v1023 = vdupq_n_f64(1023.0);
            const float64x2_t vhalf = vdupq_n_f64(0.5);
            const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
            const float64x2_t v4nib = vdupq_n_f64(4.0 * nib);
            float64x2_t vdx01 = {dx, dx + nia};
            float64x2_t vdx23 = {dx + 2.0 * nia, dx + 3.0 * nia};
            float64x2_t vdy01 = {dy, dy + nib};
            float64x2_t vdy23 = {dy + 2.0 * nib, dy + 3.0 * nib};
            for (; j < vector_end; j += 4) {
                const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vmulq_f64(vdy01, vdy01));
                const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vmulq_f64(vdy23, vdy23));
                vdx01 = vaddq_f64(vdx01, v4nia);
                vdx23 = vaddq_f64(vdx23, v4nia);
                vdy01 = vaddq_f64(vdy01, v4nib);
                vdy23 = vaddq_f64(vdy23, v4nib);
                if (vgetq_lane_f64(vs01, 0) >= 1.0 && vgetq_lane_f64(vs01, 1) >= 1.0 &&
                    vgetq_lane_f64(vs23, 0) >= 1.0 && vgetq_lane_f64(vs23, 1) >= 1.0) {
                    gradient_store4_src_over_unscaled(
                        row + j, c_end_raw, c_end_raw, c_end_raw, c_end_raw
                    );
                } else {
                    const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                    const float32x4_t t4 = vsqrtq_f32(q4);
                    const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                    const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                    const float64x2_t d23 = vcvt_high_f64_f32(tc);
                    const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                    const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                    gradient_store4_src_over_unscaled(
                        row + j,
                        lut[(int)vgetq_lane_s64(i01, 0)],
                        lut[(int)vgetq_lane_s64(i01, 1)],
                        lut[(int)vgetq_lane_s64(i23, 0)],
                        lut[(int)vgetq_lane_s64(i23, 1)]
                    );
                }
            }
            dx = vgetq_lane_f64(vdx01, 0);
            dy = vgetq_lane_f64(vdy01, 0);
#else
            for (; j < vector_end; j += 4) {
                const double s0 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s1 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s2 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s3 = dx * dx + dy * dy; dx += nia; dy += nib;
                if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
                    gradient_store4_src_over_unscaled(
                        row + j, c_end_raw, c_end_raw, c_end_raw, c_end_raw
                    );
                } else {
                    float t4[4];
                    gradient_sqrt4(s0, s1, s2, s3, t4);
                    gradient_store4_src_over_unscaled(
                        row + j,
                        lut[gradient_index_f32(t4[0])],
                        lut[gradient_index_f32(t4[1])],
                        lut[gradient_index_f32(t4[2])],
                        lut[gradient_index_f32(t4[3])]
                    );
                }
            }
#endif
            for (; j < len; ++j) {
                const double q = dx * dx + dy * dy;
                const int idx = !(q < 1.0) ? 1023 : gradient_index(sqrt(q));
                store_src_over(row + j, lut[idx]);
                dx += nia;
                dy += nib;
            }
        } else {
            const int has_op = !full_opacity;
            const int has_cov = (cov != 256);
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            const float32x4_t v1f = vdupq_n_f32(1.0f);
            const float64x2_t v1023 = vdupq_n_f64(1023.0);
            const float64x2_t vhalf = vdupq_n_f64(0.5);
            const float64x2_t v4nia = vdupq_n_f64(4.0 * nia);
            const float64x2_t v4nib = vdupq_n_f64(4.0 * nib);
            float64x2_t vdx01 = {dx, dx + nia};
            float64x2_t vdx23 = {dx + 2.0 * nia, dx + 3.0 * nia};
            float64x2_t vdy01 = {dy, dy + nib};
            float64x2_t vdy23 = {dy + 2.0 * nib, dy + 3.0 * nib};
            for (; j < vector_end; j += 4) {
                const float64x2_t vs01 = vaddq_f64(vmulq_f64(vdx01, vdx01), vmulq_f64(vdy01, vdy01));
                const float64x2_t vs23 = vaddq_f64(vmulq_f64(vdx23, vdx23), vmulq_f64(vdy23, vdy23));
                vdx01 = vaddq_f64(vdx01, v4nia);
                vdx23 = vaddq_f64(vdx23, v4nia);
                vdy01 = vaddq_f64(vdy01, v4nib);
                vdy23 = vaddq_f64(vdy23, v4nib);
                uint32_t c0, c1, c2, c3;
                if (vgetq_lane_f64(vs01, 0) >= 1.0 && vgetq_lane_f64(vs01, 1) >= 1.0 &&
                    vgetq_lane_f64(vs23, 0) >= 1.0 && vgetq_lane_f64(vs23, 1) >= 1.0) {
                    c0 = c1 = c2 = c3 = c_end_raw;
                } else {
                    const float32x4_t q4 = vcvt_high_f32_f64(vcvt_f32_f64(vs01), vs23);
                    const float32x4_t t4 = vsqrtq_f32(q4);
                    const float32x4_t tc = vbslq_f32(vcltq_f32(t4, v1f), t4, v1f);
                    const float64x2_t d01 = vcvt_f64_f32(vget_low_f32(tc));
                    const float64x2_t d23 = vcvt_high_f64_f32(tc);
                    const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d01, v1023), vhalf));
                    const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(d23, v1023), vhalf));
                    c0 = lut[(int)vgetq_lane_s64(i01, 0)];
                    c1 = lut[(int)vgetq_lane_s64(i01, 1)];
                    c2 = lut[(int)vgetq_lane_s64(i23, 0)];
                    c3 = lut[(int)vgetq_lane_s64(i23, 1)];
                }
                gradient_store4_src_over_scaled(
                    row + j, c0, c1, c2, c3, opacity, cov, has_op, has_cov
                );
            }
            dx = vgetq_lane_f64(vdx01, 0);
            dy = vgetq_lane_f64(vdy01, 0);
#else
            for (; j < vector_end; j += 4) {
                const double s0 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s1 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s2 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s3 = dx * dx + dy * dy; dx += nia; dy += nib;
                uint32_t c0, c1, c2, c3;
                if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
                    c0 = c1 = c2 = c3 = c_end_raw;
                } else {
                    float t4[4];
                    gradient_sqrt4(s0, s1, s2, s3, t4);
                    c0 = lut[gradient_index_f32(t4[0])];
                    c1 = lut[gradient_index_f32(t4[1])];
                    c2 = lut[gradient_index_f32(t4[2])];
                    c3 = lut[gradient_index_f32(t4[3])];
                }
                gradient_store4_src_over_scaled(
                    row + j, c0, c1, c2, c3, opacity, cov, has_op, has_cov
                );
            }
#endif
            for (; j < len; ++j) {
                const double q = dx * dx + dy * dy;
                const int idx = !(q < 1.0) ? 1023 : gradient_index(sqrt(q));
                uint32_t c = lut[idx];
                if (has_op) c = scale_premul_255(c, opacity);
                if (has_cov) c = scale_premul(c, cov);
                store_src_over(row + j, c);
                dx += nia;
                dy += nib;
            }
        }
        if (masked) {
            fl_simd_copy_dirty_span(dst_row, row, x, y, len, dirty_bits, dirty_words);
            if (heap_tmp) free(heap_tmp);
        }
    }
}

FL_EXPORT void fastlottie_focal_gradient_spans(
    uint32_t *dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t *spans, int32_t count, const uint32_t *lut,
    uint32_t opacity, int32_t opaque_hint,
    double ia, double ib, double ic, double id, double itx, double ity,
    double cx, double cy, double radius, double focal_x, double focal_y
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    if (!dst || dst_len <= 0 || stride <= 0 || !spans || !lut || count <= 0 || opacity == 0) return;
    if (!(radius > 0.0) || !isfinite(radius)) return;
    const double fx = (focal_x - cx) / radius;
    const double fy = (focal_y - cy) / radius;
    const double k = 1.0 - fx * fx - fy * fy;
    if (!(k > 1e-12)) return;
    if (opacity > 255) opacity = 255;

    uint32_t scaled_lut[1024];
    int full_opacity = (opacity == 255);
    const int opaque_lut = full_opacity && (opaque_hint >= 0 ? opaque_hint : fl_lut_is_opaque(lut));
    if (!full_opacity && count >= 16) {
        fl_prescale_lut(lut, scaled_lut, opacity);
        lut = scaled_lut;
        opacity = 255;
        full_opacity = 1;
    }
    const double inv_r = 1.0 / radius;
    const double step_u = ia * inv_r;
    const double step_v = ib * inv_r;
    const double inv_k = 1.0 / k;

    for (int i = 0; i < count * 2; i += 2) {
        const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
        const int x = xy & 65535, y = xy >> 16;
        const int len = run >> 8;
        const uint32_t cov = (run & 255) + 1;
        const int64_t row_off = (int64_t)(y - oy) * stride + x - ox;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
        uint32_t* row = dst + row_off;
        const double px = x + 0.5, py = y + 0.5;
        const double lx0 = ia * px + ic * py + itx;
        const double ly0 = ib * px + id * py + ity;
        double u = (lx0 - focal_x) * inv_r;
        double v = (ly0 - focal_y) * inv_r;
        int j = 0;
        const int vec_end = len & ~3;
        const int has_op = !full_opacity;
        const int has_cov = (cov != 256);

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        const float64x2_t vfx = vdupq_n_f64(fx);
        const float64x2_t vfy = vdupq_n_f64(fy);
        const float64x2_t vk = vdupq_n_f64(k);
        const float64x2_t vinvk = vdupq_n_f64(inv_k);
        const float64x2_t vzero = vdupq_n_f64(0.0);
        const float64x2_t vone = vdupq_n_f64(1.0);
        const float64x2_t v1023 = vdupq_n_f64(1023.0);
        const float64x2_t vhalf = vdupq_n_f64(0.5);
        const float64x2_t v4su = vdupq_n_f64(4.0 * step_u);
        const float64x2_t v4sv = vdupq_n_f64(4.0 * step_v);
        float64x2_t vu01 = {u, u + step_u};
        float64x2_t vu23 = {u + 2.0 * step_u, u + 3.0 * step_u};
        float64x2_t vv01 = {v, v + step_v};
        float64x2_t vv23 = {v + 2.0 * step_v, v + 3.0 * step_v};

        for (; j < vec_end; j += 4) {
            const float64x2_t dot01 = vaddq_f64(vmulq_f64(vu01, vfx), vmulq_f64(vv01, vfy));
            const float64x2_t dot23 = vaddq_f64(vmulq_f64(vu23, vfx), vmulq_f64(vv23, vfy));
            const float64x2_t dist01 = vaddq_f64(vmulq_f64(vu01, vu01), vmulq_f64(vv01, vv01));
            const float64x2_t dist23 = vaddq_f64(vmulq_f64(vu23, vu23), vmulq_f64(vv23, vv23));
            vu01 = vaddq_f64(vu01, v4su);
            vu23 = vaddq_f64(vu23, v4su);
            vv01 = vaddq_f64(vv01, v4sv);
            vv23 = vaddq_f64(vv23, v4sv);
            const float64x2_t disc01 = vmaxq_f64(vaddq_f64(vmulq_f64(dot01, dot01), vmulq_f64(vk, dist01)), vzero);
            const float64x2_t disc23 = vmaxq_f64(vaddq_f64(vmulq_f64(dot23, dot23), vmulq_f64(vk, dist23)), vzero);
            const float64x2_t root01 = vsqrtq_f64(disc01);
            const float64x2_t root23 = vsqrtq_f64(disc23);
            const float64x2_t tpos01 = vmulq_f64(vaddq_f64(dot01, root01), vinvk);
            const float64x2_t tpos23 = vmulq_f64(vaddq_f64(dot23, root23), vinvk);
            const float64x2_t tneg01 = vdivq_f64(dist01, vsubq_f64(root01, dot01));
            const float64x2_t tneg23 = vdivq_f64(dist23, vsubq_f64(root23, dot23));
            float64x2_t t01 = vbslq_f64(vcgeq_f64(dot01, vzero), tpos01, tneg01);
            float64x2_t t23 = vbslq_f64(vcgeq_f64(dot23, vzero), tpos23, tneg23);
            t01 = vbslq_f64(vceqq_f64(dist01, vzero), vzero, t01);
            t23 = vbslq_f64(vceqq_f64(dist23, vzero), vzero, t23);
            t01 = vminq_f64(vmaxq_f64(t01, vzero), vone);
            t23 = vminq_f64(vmaxq_f64(t23, vzero), vone);
            const int64x2_t i01 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(t01, v1023), vhalf));
            const int64x2_t i23 = vcvtq_s64_f64(vaddq_f64(vmulq_f64(t23, v1023), vhalf));
            const uint32_t c0 = lut[(int)vgetq_lane_s64(i01, 0)];
            const uint32_t c1 = lut[(int)vgetq_lane_s64(i01, 1)];
            const uint32_t c2 = lut[(int)vgetq_lane_s64(i23, 0)];
            const uint32_t c3 = lut[(int)vgetq_lane_s64(i23, 1)];
            if (opaque_lut && !has_cov) {
                row[j + 0] = c0;
                row[j + 1] = c1;
                row[j + 2] = c2;
                row[j + 3] = c3;
            } else if (!has_op && !has_cov) {
                gradient_store4_src_over_unscaled(row + j, c0, c1, c2, c3);
            } else {
                gradient_store4_src_over_scaled(row + j, c0, c1, c2, c3, opacity, cov, has_op, has_cov);
            }
        }
        u = vgetq_lane_f64(vu01, 0);
        v = vgetq_lane_f64(vv01, 0);
#endif
        for (; j < len; ++j) {
            const double dot = u * fx + v * fy;
            const double dist = u * u + v * v;
            const double disc = dot * dot + k * dist;
            double t = 0.0;
            if (dist != 0.0 && disc >= 0.0) {
                const double root = sqrt(disc);
                t = dot >= 0.0 ? (dot + root) * inv_k : dist / (root - dot);
            }
            uint32_t c = lut[gradient_index(t)];
            if (has_op) c = scale_premul_255(c, opacity);
            if (has_cov) c = scale_premul(c, cov);
            if (opaque_lut && !has_cov) {
                row[j] = c;
            } else {
                store_src_over(row + j, c);
            }
            u += step_u;
            v += step_v;
        }
    }
}

static void gradient_radial_src_over(
    uint32_t* dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t* spans, int32_t count, const uint32_t* lut,
    uint32_t opacity,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey
) {
    gradient_radial_src_over_impl(
        dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
        ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 0, -1, NULL, 0
    );
}

static inline uint32_t gradient_sample(
    const uint32_t *lut, double t, uint32_t opacity, uint32_t coverage
) {
    uint32_t src = lut[gradient_index(t)];
    if (opacity != 255) src = scale_premul_255(src, opacity);
    if (coverage != 256) src = scale_premul(src, coverage);
    return src;
}

static inline uint32_t gradient_multiply(uint32_t s, uint32_t d) {
    if (s == 0) return d;
    if (d == 0) return s;
    const uint32_t sa = s >> 24, da = d >> 24;
    const uint32_t a = sa + da - blend_div255(sa * da);
    return (a << 24) |
        (blend_channel((s >> 16) & 255, (d >> 16) & 255, sa, da, 1) << 16) |
        (blend_channel((s >> 8) & 255, (d >> 8) & 255, sa, da, 1) << 8) |
        blend_channel(s & 255, d & 255, sa, da, 1);
}

static FL_ALWAYS_INLINE void gradient_store_blend(
    uint32_t *dst, uint32_t src, int mode, int specialize_multiply
) {
    *dst = specialize_multiply ? gradient_multiply(src, *dst) : blend_pixel(src, *dst, mode);
}

static FL_ALWAYS_INLINE void gradient_spans_blend_impl(
    uint32_t *dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t *spans, int32_t count, const uint32_t *lut,
    uint32_t opacity, int32_t mode, int32_t radial, int specialize_multiply,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey
) {
#if defined(__clang__)
#pragma clang fp contract(off)
#endif
    const double gx = ex - sx, gy = ey - sy;
    const double len_sq = gx * gx + gy * gy;
    const double inv_len_sq = !radial && len_sq > 1e-12 ? 1.0 / len_sq : 0;
    const double dtx = (ia * gx + ib * gy) * inv_len_sq;
    double nia = 0, nib = 0, nic = 0, nid = 0, nitx = 0, nity = 0;
    if (radial) {
        const double radius = sqrt(len_sq);
        const double inv = 1.0 / (radius > .001 ? radius : .001);
        nia = ia * inv;
        nib = ib * inv;
        nic = ic * inv;
        nid = id * inv;
        nitx = (itx - sx) * inv;
        nity = (ity - sy) * inv;
    }
    const int full_opacity = (opacity == 255);

    for (int i = 0; i < count * 2; i += 2) {
        const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
        const int x = xy & 65535, y = xy >> 16;
        const int len = run >> 8;
        const uint32_t cov = (run & 255) + 1;
        const int64_t row_off = (int64_t)(y - oy) * stride + x - ox;
        if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
        uint32_t *row = dst + row_off;
        const double px = x + .5, py = y + .5;
        if (!radial) {
            double t = 0;
            if (inv_len_sq != 0) {
                const double lx = ia * px + ic * py + itx;
                const double ly = ib * px + id * py + ity;
                t = ((lx - sx) * gx + (ly - sy) * gy) * inv_len_sq;
            }
            if (full_opacity && cov == 256) {
                for (int j = 0; j < len; ++j) {
                    gradient_store_blend(row + j, lut[gradient_index(t)], mode, specialize_multiply);
                    t += dtx;
                }
            } else {
                for (int j = 0; j < len; ++j) {
                    gradient_store_blend(row + j, gradient_sample(lut, t, opacity, cov), mode, specialize_multiply);
                    t += dtx;
                }
            }
        } else {
            double dx = nia * px + nic * py + nitx;
            double dy = nib * px + nid * py + nity;
            const int vector_end = len & ~3;
            const int unscaled = full_opacity && cov == 256;
            int j = 0;
            for (; j < vector_end; j += 4) {
                const double s0 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s1 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s2 = dx * dx + dy * dy; dx += nia; dy += nib;
                const double s3 = dx * dx + dy * dy; dx += nia; dy += nib;
                int idx[4];
                if (s0 >= 1.0 && s1 >= 1.0 && s2 >= 1.0 && s3 >= 1.0) {
                    idx[0] = idx[1] = idx[2] = idx[3] = 1023;
                } else {
                    float t4[4];
                    gradient_sqrt4(s0, s1, s2, s3, t4);
                    idx[0] = gradient_index_f32(t4[0]);
                    idx[1] = gradient_index_f32(t4[1]);
                    idx[2] = gradient_index_f32(t4[2]);
                    idx[3] = gradient_index_f32(t4[3]);
                }
                if (unscaled) {
                    for (int k = 0; k < 4; ++k) {
                        gradient_store_blend(row + j + k, lut[idx[k]], mode, specialize_multiply);
                    }
                } else {
                    for (int k = 0; k < 4; ++k) {
                        uint32_t c = lut[idx[k]];
                        if (!full_opacity) c = scale_premul_255(c, opacity);
                        if (cov != 256) c = scale_premul(c, cov);
                        gradient_store_blend(row + j + k, c, mode, specialize_multiply);
                    }
                }
            }
            for (; j < len; ++j) {
                const double q = dx * dx + dy * dy;
                const double t = !(q < 1.0) ? 1.0 : sqrt(q);
                const uint32_t c = unscaled ? lut[gradient_index(t)] : gradient_sample(lut, t, opacity, cov);
                gradient_store_blend(row + j, c, mode, specialize_multiply);
                dx += nia;
                dy += nib;
            }
        }
    }
}

FL_EXPORT void fastlottie_gradient_spans_v2(
    uint32_t *dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t *spans, int32_t count, const uint32_t *lut,
    uint32_t opacity, int32_t mode, int32_t radial,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey
) {
    if (!dst || dst_len <= 0 || stride <= 0 || !spans || !lut || count <= 0 || opacity == 0) return;
    if (opacity > 255) opacity = 255;
    if (mode == 0) {
        if (!radial) {
            gradient_linear_src_over(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey
            );
        } else {
            gradient_radial_src_over(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey
            );
        }
    } else if (mode == 1) {
        gradient_spans_blend_impl(
            dst, dst_len, ox, oy, stride, spans, count, lut, opacity, 1, radial, 1,
            ia, ib, ic, id, itx, ity, sx, sy, ex, ey
        );
    } else {
        gradient_spans_blend_impl(
            dst, dst_len, ox, oy, stride, spans, count, lut, opacity, mode, radial, 0,
            ia, ib, ic, id, itx, ity, sx, sy, ex, ey
        );
    }
}
FL_EXPORT void fastlottie_gradient_spans_tile_v2(
    uint32_t *dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t *spans, int32_t count, const uint32_t *lut,
    uint32_t opacity, int32_t radial, int32_t opaque_hint,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    const uint64_t *dirty_bits, int32_t dirty_words
) {
    if (!dst || dst_len <= 0 || stride <= 0 || !spans || !lut || count <= 0 || opacity == 0) return;
    if (opacity > 255) opacity = 255;
    if (!dirty_bits) {
        if (!radial) {
            gradient_linear_src_over_impl(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 0, opaque_hint, NULL, 0
            );
        } else {
            gradient_radial_src_over_impl(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 0, opaque_hint, NULL, 0
            );
        }
    } else {
        if (!radial) {
            gradient_linear_src_over_impl(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 1, opaque_hint, dirty_bits, dirty_words
            );
        } else {
            gradient_radial_src_over_impl(
                dst, dst_len, ox, oy, stride, spans, count, lut, opacity,
                ia, ib, ic, id, itx, ity, sx, sy, ex, ey, 1, opaque_hint, dirty_bits, dirty_words
            );
        }
    }
}

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
static inline uint8x16_t fl_blur_neon_pack4(
    uint32x4_t acc0, uint32x4_t acc1, uint32x4_t acc2, uint32x4_t acc3
) {
    uint16x4_t s0 = vshrn_n_u32(acc0, 16);
    uint16x4_t s1 = vshrn_n_u32(acc1, 16);
    uint16x4_t s2 = vshrn_n_u32(acc2, 16);
    uint16x4_t s3 = vshrn_n_u32(acc3, 16);
    uint16x8_t lo16 = vcombine_u16(s0, s1);
    uint16x8_t hi16 = vcombine_u16(s2, s3);
    return vcombine_u8(vqmovn_u16(lo16), vqmovn_u16(hi16));
}

static inline void fl_blur_neon_accum4(
    const uint32_t* ptr,
    uint16x4_t wv,
    uint32x4_t* acc0,
    uint32x4_t* acc1,
    uint32x4_t* acc2,
    uint32x4_t* acc3
) {
    uint8x16_t raw = vld1q_u8((const uint8_t*)ptr);
    uint16x8_t lo16 = vmovl_u8(vget_low_u8(raw));
    uint16x8_t hi16 = vmovl_u8(vget_high_u8(raw));
    *acc0 = vmlal_u16(*acc0, vget_low_u16(lo16), wv);
    *acc1 = vmlal_u16(*acc1, vget_high_u16(lo16), wv);
    *acc2 = vmlal_u16(*acc2, vget_low_u16(hi16), wv);
    *acc3 = vmlal_u16(*acc3, vget_high_u16(hi16), wv);
}

static inline void fl_blur_neon_accum4_pair(
    const uint32_t* ptr_a,
    const uint32_t* ptr_b,
    uint16x4_t wv,
    uint32x4_t* acc0,
    uint32x4_t* acc1,
    uint32x4_t* acc2,
    uint32x4_t* acc3
) {
    uint8x16_t ra = vld1q_u8((const uint8_t*)ptr_a);
    uint8x16_t rb = vld1q_u8((const uint8_t*)ptr_b);
    uint16x8_t lo16 = vaddl_u8(vget_low_u8(ra), vget_low_u8(rb));
    uint16x8_t hi16 = vaddl_u8(vget_high_u8(ra), vget_high_u8(rb));
    *acc0 = vmlal_u16(*acc0, vget_low_u16(lo16), wv);
    *acc1 = vmlal_u16(*acc1, vget_high_u16(lo16), wv);
    *acc2 = vmlal_u16(*acc2, vget_low_u16(hi16), wv);
    *acc3 = vmlal_u16(*acc3, vget_high_u16(hi16), wv);
}
#endif

static inline void blur_pass_swar(
    const uint32_t* src,
    uint32_t* dst,
    int32_t src_stride,
    int32_t dst_stride,
    int32_t start_x,
    int32_t end_x,
    int32_t start_y,
    int32_t end_y,
    int32_t active_left,
    int32_t active_right,
    int32_t active_top,
    int32_t active_bottom,
    int32_t x0,
    int32_t radius,
    const uint32_t* w_q,
    int32_t horizontal
) {
    if (horizontal) {
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        int32_t use_neon = (w_q[0] <= 65535u);
        int32_t neon_start = active_left + radius;
        if (neon_start < start_x) neon_start = start_x;
        int32_t neon_end = active_right - radius;
        if (neon_end > end_x) neon_end = end_x;
        const uint32x4_t bias = vdupq_n_u32(32768u);
#endif
        for (int32_t y = active_top; y < active_bottom; y++) {
            const uint32_t* srow = src + (size_t)y * (size_t)src_stride;
            uint32_t* drow = dst + (size_t)(y - active_top) * (size_t)dst_stride;
            int32_t x = start_x;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            int32_t left_limit = (use_neon && neon_start < end_x) ? neon_start : end_x;
#else
            int32_t left_limit = end_x;
#endif
            for (; x < left_limit; x++) {
                int32_t lo = active_left - x;
                if (lo < -radius) lo = -radius;
                int32_t hi = active_right - x - 1;
                if (hi > radius) hi = radius;
                uint64_t rb = 0x0000800000008000ULL;
                uint64_t ag = 0x0000800000008000ULL;
                if (lo <= 0 && hi >= 0) {
                    uint32_t p0 = srow[x];
                    if (p0 != 0) {
                        uint64_t w0 = w_q[0];
                        rb += ((((uint64_t)((p0 >> 16) & 255u) << 32) | (p0 & 255u))) * w0;
                        ag += ((((uint64_t)(p0 >> 24) << 32) | ((p0 >> 8) & 255u))) * w0;
                    }
                    int32_t sym = (-lo < hi) ? -lo : hi;
                    for (int32_t k = 1; k <= sym; k++) {
                        uint32_t pl = srow[x - k];
                        uint32_t pr = srow[x + k];
                        if ((pl | pr) == 0) continue;
                        uint64_t wk = w_q[k];
                        uint64_t rb_sum =
                            ((((uint64_t)((pl >> 16) & 255u) + ((pr >> 16) & 255u)) << 32) |
                             ((pl & 255u) + (pr & 255u)));
                        uint64_t ag_sum =
                            ((((uint64_t)(pl >> 24) + (pr >> 24)) << 32) |
                             (((pl >> 8) & 255u) + ((pr >> 8) & 255u)));
                        rb += rb_sum * wk;
                        ag += ag_sum * wk;
                    }
                    for (int32_t o = lo; o < -sym; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[-o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                    for (int32_t o = sym + 1; o <= hi; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                } else {
                    for (int32_t o = lo; o <= hi; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[o < 0 ? -o : o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                }
                uint32_t a = (uint32_t)(ag >> 48);
                uint32_t r = (uint32_t)(rb >> 48);
                uint32_t g = (uint32_t)((ag >> 16) & 0xFFFFu);
                uint32_t b = (uint32_t)((rb >> 16) & 0xFFFFu);
                if (a > 255u) a = 255u;
                if (r > 255u) r = 255u;
                if (g > 255u) g = 255u;
                if (b > 255u) b = 255u;
                drow[x - x0] = (a << 24) | (r << 16) | (g << 8) | b;
            }
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            if (use_neon) {
                const uint16x4_t w0v = vdup_n_u16((uint16_t)w_q[0]);
                for (; x <= neon_end - 4; x += 4) {
                    uint32x4_t acc0 = bias, acc1 = bias, acc2 = bias, acc3 = bias;
                    fl_blur_neon_accum4(srow + x, w0v, &acc0, &acc1, &acc2, &acc3);
                    for (int32_t k = 1; k <= radius; k++) {
                        uint16x4_t wkv = vdup_n_u16((uint16_t)w_q[k]);
                        fl_blur_neon_accum4_pair(
                            srow + x - k, srow + x + k, wkv, &acc0, &acc1, &acc2, &acc3
                        );
                    }
                    vst1q_u8(
                        (uint8_t*)(drow + (x - x0)),
                        fl_blur_neon_pack4(acc0, acc1, acc2, acc3)
                    );
                }
            }
            for (; x < end_x; x++) {
                int32_t lo = active_left - x;
                if (lo < -radius) lo = -radius;
                int32_t hi = active_right - x - 1;
                if (hi > radius) hi = radius;
                uint64_t rb = 0x0000800000008000ULL;
                uint64_t ag = 0x0000800000008000ULL;
                if (lo <= 0 && hi >= 0) {
                    uint32_t p0 = srow[x];
                    if (p0 != 0) {
                        uint64_t w0 = w_q[0];
                        rb += ((((uint64_t)((p0 >> 16) & 255u) << 32) | (p0 & 255u))) * w0;
                        ag += ((((uint64_t)(p0 >> 24) << 32) | ((p0 >> 8) & 255u))) * w0;
                    }
                    int32_t sym = (-lo < hi) ? -lo : hi;
                    for (int32_t k = 1; k <= sym; k++) {
                        uint32_t pl = srow[x - k];
                        uint32_t pr = srow[x + k];
                        if ((pl | pr) == 0) continue;
                        uint64_t wk = w_q[k];
                        uint64_t rb_sum =
                            ((((uint64_t)((pl >> 16) & 255u) + ((pr >> 16) & 255u)) << 32) |
                             ((pl & 255u) + (pr & 255u)));
                        uint64_t ag_sum =
                            ((((uint64_t)(pl >> 24) + (pr >> 24)) << 32) |
                             (((pl >> 8) & 255u) + ((pr >> 8) & 255u)));
                        rb += rb_sum * wk;
                        ag += ag_sum * wk;
                    }
                    for (int32_t o = lo; o < -sym; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[-o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                    for (int32_t o = sym + 1; o <= hi; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                } else {
                    for (int32_t o = lo; o <= hi; o++) {
                        uint32_t p = srow[x + o];
                        if (p == 0) continue;
                        uint64_t w = w_q[o < 0 ? -o : o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                }
                uint32_t a = (uint32_t)(ag >> 48);
                uint32_t r = (uint32_t)(rb >> 48);
                uint32_t g = (uint32_t)((ag >> 16) & 0xFFFFu);
                uint32_t b = (uint32_t)((rb >> 16) & 0xFFFFu);
                if (a > 255u) a = 255u;
                if (r > 255u) r = 255u;
                if (g > 255u) g = 255u;
                if (b > 255u) b = 255u;
                drow[x - x0] = (a << 24) | (r << 16) | (g << 8) | b;
            }
#endif
        }
    } else {
        const int32_t sw = src_stride;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        int32_t use_neon = (w_q[0] <= 65535u);
        const uint32x4_t bias = vdupq_n_u32(32768u);
#endif
        for (int32_t y = start_y; y < end_y; y++) {
            int32_t lo = active_top - y;
            if (lo < -radius) lo = -radius;
            int32_t hi = active_bottom - y - 1;
            if (hi > radius) hi = radius;
            int32_t has_zero = (lo <= 0 && hi >= 0);
            int32_t sym = has_zero ? ((-lo < hi) ? -lo : hi) : 0;
            uint32_t* drow = dst + (size_t)y * (size_t)dst_stride + x0;
            int32_t col = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
            if (use_neon) {
                if (has_zero) {
                    const uint32_t* row0 = src + (size_t)(y - active_top) * (size_t)sw;
                    const uint16x4_t w0v = vdup_n_u16((uint16_t)w_q[0]);
                    for (; col <= sw - 4; col += 4) {
                        uint32x4_t acc0 = bias, acc1 = bias, acc2 = bias, acc3 = bias;
                        fl_blur_neon_accum4(row0 + col, w0v, &acc0, &acc1, &acc2, &acc3);
                        for (int32_t k = 1; k <= sym; k++) {
                            uint16x4_t wkv = vdup_n_u16((uint16_t)w_q[k]);
                            fl_blur_neon_accum4_pair(
                                src + (size_t)(y - k - active_top) * (size_t)sw + col,
                                src + (size_t)(y + k - active_top) * (size_t)sw + col,
                                wkv, &acc0, &acc1, &acc2, &acc3
                            );
                        }
                        for (int32_t o = lo; o < -sym; o++) {
                            uint16x4_t wv = vdup_n_u16((uint16_t)w_q[-o]);
                            fl_blur_neon_accum4(
                                src + (size_t)(y + o - active_top) * (size_t)sw + col,
                                wv, &acc0, &acc1, &acc2, &acc3
                            );
                        }
                        for (int32_t o = sym + 1; o <= hi; o++) {
                            uint16x4_t wv = vdup_n_u16((uint16_t)w_q[o]);
                            fl_blur_neon_accum4(
                                src + (size_t)(y + o - active_top) * (size_t)sw + col,
                                wv, &acc0, &acc1, &acc2, &acc3
                            );
                        }
                        vst1q_u8(
                            (uint8_t*)(drow + col),
                            fl_blur_neon_pack4(acc0, acc1, acc2, acc3)
                        );
                    }
                } else {
                    for (; col <= sw - 4; col += 4) {
                        uint32x4_t acc0 = bias, acc1 = bias, acc2 = bias, acc3 = bias;
                        for (int32_t o = lo; o <= hi; o++) {
                            uint16x4_t wv = vdup_n_u16((uint16_t)w_q[o < 0 ? -o : o]);
                            fl_blur_neon_accum4(
                                src + (size_t)(y + o - active_top) * (size_t)sw + col,
                                wv, &acc0, &acc1, &acc2, &acc3
                            );
                        }
                        vst1q_u8(
                            (uint8_t*)(drow + col),
                            fl_blur_neon_pack4(acc0, acc1, acc2, acc3)
                        );
                    }
                }
            }
#endif
            for (; col < sw; col++) {
                uint64_t rb = 0x0000800000008000ULL;
                uint64_t ag = 0x0000800000008000ULL;
                if (has_zero) {
                    uint32_t p0 = src[(size_t)(y - active_top) * (size_t)sw + col];
                    if (p0 != 0) {
                        uint64_t w0 = w_q[0];
                        rb += ((((uint64_t)((p0 >> 16) & 255u) << 32) | (p0 & 255u))) * w0;
                        ag += ((((uint64_t)(p0 >> 24) << 32) | ((p0 >> 8) & 255u))) * w0;
                    }
                    for (int32_t k = 1; k <= sym; k++) {
                        uint32_t pu = src[(size_t)(y - k - active_top) * (size_t)sw + col];
                        uint32_t pd = src[(size_t)(y + k - active_top) * (size_t)sw + col];
                        if ((pu | pd) == 0) continue;
                        uint64_t wk = w_q[k];
                        uint64_t rb_sum =
                            ((((uint64_t)((pu >> 16) & 255u) + ((pd >> 16) & 255u)) << 32) |
                             ((pu & 255u) + (pd & 255u)));
                        uint64_t ag_sum =
                            ((((uint64_t)(pu >> 24) + (pd >> 24)) << 32) |
                             (((pu >> 8) & 255u) + ((pd >> 8) & 255u)));
                        rb += rb_sum * wk;
                        ag += ag_sum * wk;
                    }
                    for (int32_t o = lo; o < -sym; o++) {
                        uint32_t p = src[(size_t)(y + o - active_top) * (size_t)sw + col];
                        if (p == 0) continue;
                        uint64_t w = w_q[-o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                    for (int32_t o = sym + 1; o <= hi; o++) {
                        uint32_t p = src[(size_t)(y + o - active_top) * (size_t)sw + col];
                        if (p == 0) continue;
                        uint64_t w = w_q[o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                } else {
                    for (int32_t o = lo; o <= hi; o++) {
                        uint32_t p = src[(size_t)(y + o - active_top) * (size_t)sw + col];
                        if (p == 0) continue;
                        uint64_t w = w_q[o < 0 ? -o : o];
                        rb += ((((uint64_t)((p >> 16) & 255u) << 32) | (p & 255u))) * w;
                        ag += ((((uint64_t)(p >> 24) << 32) | ((p >> 8) & 255u))) * w;
                    }
                }
                uint32_t a = (uint32_t)(ag >> 48);
                uint32_t r = (uint32_t)(rb >> 48);
                uint32_t g = (uint32_t)((ag >> 16) & 0xFFFFu);
                uint32_t b = (uint32_t)((rb >> 16) & 0xFFFFu);
                if (a > 255u) a = 255u;
                if (r > 255u) r = 255u;
                if (g > 255u) g = 255u;
                if (b > 255u) b = 255u;
                drow[col] = (a << 24) | (r << 16) | (g << 8) | b;
            }
        }
    }
}

// Skip transparent blocks without reading across the logical row boundary.
// Fixed-size reductions vectorize even when rows are not aligned.
static inline uint32_t fl_or16(const uint32_t* row) {
    uint32_t bits = 0;
    for (int i = 0; i < 16; i++) bits |= row[i];
    return bits;
}

static inline void fl_svg_box_params(double sigma, int32_t lo[3], int32_t hi[3], int32_t w[3]) {
    if (!isfinite(sigma) || sigma <= 0.0) {
        lo[0] = lo[1] = lo[2] = 0;
        hi[0] = hi[1] = hi[2] = 0;
        w[0] = w[1] = w[2] = 1;
        return;
    }
    double scaled = sigma * 1.8799712059732503 + 0.5;
    if (scaled > 16384.0) scaled = 16384.0;
    int32_t d = (int32_t)floor(scaled);
    if (d <= 1) {
        lo[0] = lo[1] = lo[2] = 0;
        hi[0] = hi[1] = hi[2] = 0;
        w[0] = w[1] = w[2] = 1;
        return;
    }
    int32_t half = d >> 1;
    if ((d & 1) != 0) {
        lo[0] = lo[1] = lo[2] = -half;
        hi[0] = hi[1] = hi[2] = half;
        w[0] = w[1] = w[2] = d;
    } else {
        lo[0] = -half;     hi[0] = half - 1; w[0] = d;
        lo[1] = -half + 1; hi[1] = half;     w[1] = d;
        lo[2] = -half;     hi[2] = half;     w[2] = d + 1;
    }
}

// O(W*H) 1-channel alpha horizontal box pass (zero-padded decal edges).
static void fl_box_h_alpha(
    const uint8_t* src, uint8_t* dst, int32_t sw, int32_t rows,
    int32_t lo, int32_t hi, int32_t bw
) {
    if (bw <= 1) {
        memcpy(dst, src, (size_t)sw * (size_t)rows);
        return;
    }
    const uint64_t mul = (1ULL << 24) / (uint64_t)bw;
    const int32_t mid_start = (-lo < sw) ? -lo : sw;
    const int32_t mid_end = (sw - hi - 1 > mid_start) ? (sw - hi - 1) : mid_start;
    for (int32_t y = 0; y < rows; y++) {
        const uint8_t* srow = src + (size_t)y * (size_t)sw;
        uint8_t* drow = dst + (size_t)y * (size_t)sw;
        uint32_t sum = 0;
        int32_t k0 = lo < 0 ? 0 : lo;
        int32_t k1 = hi >= sw ? sw - 1 : hi;
        for (int32_t k = k0; k <= k1; k++) sum += srow[k];
        int32_t x = 0;
        for (; x < mid_start; x++) {
            drow[x] = (uint8_t)(((uint64_t)sum * mul + (1ULL << 23)) >> 24);
            int32_t ai = x + hi + 1;
            int32_t si = x + lo;
            if (ai >= 0 && ai < sw) sum += srow[ai];
            if (si >= 0 && si < sw) sum -= srow[si];
        }
        for (; x < mid_end; x++) {
            drow[x] = (uint8_t)(((uint64_t)sum * mul + (1ULL << 23)) >> 24);
            sum += (uint32_t)srow[x + hi + 1] - (uint32_t)srow[x + lo];
        }
        for (; x < sw; x++) {
            drow[x] = (uint8_t)(((uint64_t)sum * mul + (1ULL << 23)) >> 24);
            int32_t ai = x + hi + 1;
            int32_t si = x + lo;
            if (ai >= 0 && ai < sw) sum += srow[ai];
            if (si >= 0 && si < sw) sum -= srow[si];
        }
    }
}

// O(W*H) 1-channel alpha vertical box pass (sequential row-major with L1 accumulator).
static void fl_box_v_alpha(
    const uint8_t* src, uint8_t* dst_u8, uint32_t* dst_px, int32_t dst_stride, int32_t x0, int32_t y0,
    int32_t sw, int32_t in_h, int32_t out_h, int32_t base,
    int32_t lo, int32_t hi, int32_t bw, uint32_t* acc
) {
    const uint64_t mul = (1ULL << 24) / (uint64_t)bw;
    memset(acc, 0, (size_t)sw * sizeof(uint32_t));
    int32_t r0 = base + lo; if (r0 < 0) r0 = 0;
    int32_t r1 = base + hi; if (r1 >= in_h) r1 = in_h - 1;
    for (int32_t r = r0; r <= r1; r++) {
        const uint8_t* srow = src + (size_t)r * (size_t)sw;
        for (int32_t x = 0; x < sw; x++) acc[x] += srow[x];
    }
    for (int32_t y = 0; y < out_h; y++) {
        int32_t add_r = y + base + hi + 1;
        int32_t sub_r = y + base + lo;
        const uint8_t* arow = (add_r >= 0 && add_r < in_h) ? (src + (size_t)add_r * (size_t)sw) : NULL;
        const uint8_t* srow = (sub_r >= 0 && sub_r < in_h) ? (src + (size_t)sub_r * (size_t)sw) : NULL;
        if (dst_px) {
            uint32_t* drow = dst_px + (size_t)(y0 + y) * (size_t)dst_stride + x0;
            if (arow && srow) {
                for (int32_t x = 0; x < sw; x++) {
                    uint32_t a = (uint32_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    drow[x] = a << 24;
                    acc[x] += (uint32_t)arow[x] - (uint32_t)srow[x];
                }
            } else if (arow) {
                for (int32_t x = 0; x < sw; x++) {
                    uint32_t a = (uint32_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    drow[x] = a << 24;
                    acc[x] += (uint32_t)arow[x];
                }
            } else if (srow) {
                for (int32_t x = 0; x < sw; x++) {
                    uint32_t a = (uint32_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    drow[x] = a << 24;
                    acc[x] -= (uint32_t)srow[x];
                }
            } else {
                for (int32_t x = 0; x < sw; x++) {
                    uint32_t a = (uint32_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    drow[x] = a << 24;
                }
            }
        } else {
            uint8_t* drow = dst_u8 + (size_t)y * (size_t)sw;
            if (arow && srow) {
                for (int32_t x = 0; x < sw; x++) {
                    drow[x] = (uint8_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    acc[x] += (uint32_t)arow[x] - (uint32_t)srow[x];
                }
            } else if (arow) {
                for (int32_t x = 0; x < sw; x++) {
                    drow[x] = (uint8_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    acc[x] += (uint32_t)arow[x];
                }
            } else if (srow) {
                for (int32_t x = 0; x < sw; x++) {
                    drow[x] = (uint8_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                    acc[x] -= (uint32_t)srow[x];
                }
            } else {
                for (int32_t x = 0; x < sw; x++) {
                    drow[x] = (uint8_t)(((uint64_t)acc[x] * mul + (1ULL << 23)) >> 24);
                }
            }
        }
    }
}

// O(W*H) 4-channel RGBA horizontal box pass (zero-branch interior).
static void fl_box_h_rgba(
    const uint32_t* src, uint32_t* dst, int32_t sw, int32_t rows,
    int32_t lo, int32_t hi, int32_t bw
) {
    if (bw <= 1) {
        memcpy(dst, src, (size_t)sw * (size_t)rows * sizeof(uint32_t));
        return;
    }
    const uint64_t mul = (1ULL << 24) / (uint64_t)bw;
    const int32_t mid_start = (-lo < sw) ? -lo : sw;
    const int32_t mid_end = (sw - hi - 1 > mid_start) ? (sw - hi - 1) : mid_start;
    for (int32_t y = 0; y < rows; y++) {
        const uint32_t* srow = src + (size_t)y * (size_t)sw;
        uint32_t* drow = dst + (size_t)y * (size_t)sw;
        uint32_t sa = 0, sr = 0, sg = 0, sb = 0;
        int32_t k0 = lo < 0 ? 0 : lo;
        int32_t k1 = hi >= sw ? sw - 1 : hi;
        for (int32_t k = k0; k <= k1; k++) {
            uint32_t p = srow[k];
            sa += p >> 24;
            sr += (p >> 16) & 255u;
            sg += (p >> 8) & 255u;
            sb += p & 255u;
        }
        int32_t x = 0;
        for (; x < mid_start; x++) {
            uint32_t a = (uint32_t)(((uint64_t)sa * mul + (1ULL << 23)) >> 24);
            uint32_t r = (uint32_t)(((uint64_t)sr * mul + (1ULL << 23)) >> 24);
            uint32_t g = (uint32_t)(((uint64_t)sg * mul + (1ULL << 23)) >> 24);
            uint32_t b = (uint32_t)(((uint64_t)sb * mul + (1ULL << 23)) >> 24);
            drow[x] = (a << 24) | (r << 16) | (g << 8) | b;
            int32_t ai = x + hi + 1;
            int32_t si = x + lo;
            if (ai >= 0 && ai < sw) {
                uint32_t p = srow[ai];
                sa += p >> 24; sr += (p >> 16) & 255u; sg += (p >> 8) & 255u; sb += p & 255u;
            }
            if (si >= 0 && si < sw) {
                uint32_t p = srow[si];
                sa -= p >> 24; sr -= (p >> 16) & 255u; sg -= (p >> 8) & 255u; sb -= p & 255u;
            }
        }
        for (; x < mid_end; x++) {
            uint32_t a = (uint32_t)(((uint64_t)sa * mul + (1ULL << 23)) >> 24);
            uint32_t r = (uint32_t)(((uint64_t)sr * mul + (1ULL << 23)) >> 24);
            uint32_t g = (uint32_t)(((uint64_t)sg * mul + (1ULL << 23)) >> 24);
            uint32_t b = (uint32_t)(((uint64_t)sb * mul + (1ULL << 23)) >> 24);
            drow[x] = (a << 24) | (r << 16) | (g << 8) | b;
            uint32_t pa = srow[x + hi + 1];
            uint32_t ps = srow[x + lo];
            sa += (pa >> 24) - (ps >> 24);
            sr += ((pa >> 16) & 255u) - ((ps >> 16) & 255u);
            sg += ((pa >> 8) & 255u) - ((ps >> 8) & 255u);
            sb += (pa & 255u) - (ps & 255u);
        }
        for (; x < sw; x++) {
            uint32_t a = (uint32_t)(((uint64_t)sa * mul + (1ULL << 23)) >> 24);
            uint32_t r = (uint32_t)(((uint64_t)sr * mul + (1ULL << 23)) >> 24);
            uint32_t g = (uint32_t)(((uint64_t)sg * mul + (1ULL << 23)) >> 24);
            uint32_t b = (uint32_t)(((uint64_t)sb * mul + (1ULL << 23)) >> 24);
            drow[x] = (a << 24) | (r << 16) | (g << 8) | b;
            int32_t ai = x + hi + 1;
            int32_t si = x + lo;
            if (ai >= 0 && ai < sw) {
                uint32_t p = srow[ai];
                sa += p >> 24; sr += (p >> 16) & 255u; sg += (p >> 8) & 255u; sb += p & 255u;
            }
            if (si >= 0 && si < sw) {
                uint32_t p = srow[si];
                sa -= p >> 24; sr -= (p >> 16) & 255u; sg -= (p >> 8) & 255u; sb -= p & 255u;
            }
        }
    }
}

// O(W*H) 4-channel RGBA vertical box pass (sequential L1 row accumulator + ARM64 NEON).
static void fl_box_v_rgba(
    const uint32_t* src, uint32_t* dst, int32_t dst_stride, int32_t dst_x0, int32_t dst_y0,
    int32_t sw, int32_t in_h, int32_t out_h, int32_t base,
    int32_t lo, int32_t hi, int32_t bw, uint32_t* acc
) {
    const uint64_t mul = (1ULL << 24) / (uint64_t)bw;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
    const float32x4_t vinv = vdupq_n_f32(1.0f / (float)bw);
#endif
    memset(acc, 0, (size_t)sw * 4u * sizeof(uint32_t));
    int32_t r0 = base + lo; if (r0 < 0) r0 = 0;
    int32_t r1 = base + hi; if (r1 >= in_h) r1 = in_h - 1;
    for (int32_t r = r0; r <= r1; r++) {
        const uint8_t* sb = (const uint8_t*)(src + (size_t)r * (size_t)sw);
        int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        for (; x <= sw - 4; x += 4) {
            uint8x16_t raw = vld1q_u8(sb + (size_t)x * 4u);
            uint16x8_t lo16 = vmovl_u8(vget_low_u8(raw));
            uint16x8_t hi16 = vmovl_u8(vget_high_u8(raw));
            uint32_t* ap = acc + (size_t)x * 4u;
            vst1q_u32(ap + 0,  vaddw_u16(vld1q_u32(ap + 0),  vget_low_u16(lo16)));
            vst1q_u32(ap + 4,  vaddw_u16(vld1q_u32(ap + 4),  vget_high_u16(lo16)));
            vst1q_u32(ap + 8,  vaddw_u16(vld1q_u32(ap + 8),  vget_low_u16(hi16)));
            vst1q_u32(ap + 12, vaddw_u16(vld1q_u32(ap + 12), vget_high_u16(hi16)));
        }
#endif
        for (; x < sw; x++) {
            uint32_t* ap = acc + (size_t)x * 4u;
            const uint8_t* p = sb + (size_t)x * 4u;
            ap[0] += p[0]; ap[1] += p[1]; ap[2] += p[2]; ap[3] += p[3];
        }
    }
    for (int32_t y = 0; y < out_h; y++) {
        uint8_t* drow = (uint8_t*)(dst + (size_t)(dst_y0 + y) * (size_t)dst_stride + dst_x0);
        int32_t add_r = y + base + hi + 1;
        int32_t sub_r = y + base + lo;
        const uint8_t* arow = (add_r >= 0 && add_r < in_h) ? (const uint8_t*)(src + (size_t)add_r * (size_t)sw) : NULL;
        const uint8_t* srow = (sub_r >= 0 && sub_r < in_h) ? (const uint8_t*)(src + (size_t)sub_r * (size_t)sw) : NULL;
        int32_t x = 0;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
        if (arow && srow) {
            for (; x <= sw - 4; x += 4) {
                uint32_t* ap = acc + (size_t)x * 4u;
                uint32x4_t a0 = vld1q_u32(ap + 0);
                uint32x4_t a1 = vld1q_u32(ap + 4);
                uint32x4_t a2 = vld1q_u32(ap + 8);
                uint32x4_t a3 = vld1q_u32(ap + 12);
                uint32x4_t o0 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a0), vinv));
                uint32x4_t o1 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a1), vinv));
                uint32x4_t o2 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a2), vinv));
                uint32x4_t o3 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a3), vinv));
                uint16x8_t lo16 = vcombine_u16(vmovn_u32(o0), vmovn_u32(o1));
                uint16x8_t hi16 = vcombine_u16(vmovn_u32(o2), vmovn_u32(o3));
                vst1q_u8(drow + (size_t)x * 4u, vcombine_u8(vqmovn_u16(lo16), vqmovn_u16(hi16)));

                uint8x16_t ar = vld1q_u8(arow + (size_t)x * 4u);
                uint8x16_t sr = vld1q_u8(srow + (size_t)x * 4u);
                uint16x8_t al = vmovl_u8(vget_low_u8(ar)), ah = vmovl_u8(vget_high_u8(ar));
                uint16x8_t sl = vmovl_u8(vget_low_u8(sr)), sh = vmovl_u8(vget_high_u8(sr));
                vst1q_u32(ap + 0,  vsubw_u16(vaddw_u16(a0, vget_low_u16(al)),  vget_low_u16(sl)));
                vst1q_u32(ap + 4,  vsubw_u16(vaddw_u16(a1, vget_high_u16(al)), vget_high_u16(sl)));
                vst1q_u32(ap + 8,  vsubw_u16(vaddw_u16(a2, vget_low_u16(ah)),  vget_low_u16(sh)));
                vst1q_u32(ap + 12, vsubw_u16(vaddw_u16(a3, vget_high_u16(ah)), vget_high_u16(sh)));
            }
        } else {
            for (; x <= sw - 4; x += 4) {
                uint32_t* ap = acc + (size_t)x * 4u;
                uint32x4_t a0 = vld1q_u32(ap + 0);
                uint32x4_t a1 = vld1q_u32(ap + 4);
                uint32x4_t a2 = vld1q_u32(ap + 8);
                uint32x4_t a3 = vld1q_u32(ap + 12);
                uint32x4_t o0 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a0), vinv));
                uint32x4_t o1 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a1), vinv));
                uint32x4_t o2 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a2), vinv));
                uint32x4_t o3 = vcvtnq_u32_f32(vmulq_f32(vcvtq_f32_u32(a3), vinv));
                uint16x8_t lo16 = vcombine_u16(vmovn_u32(o0), vmovn_u32(o1));
                uint16x8_t hi16 = vcombine_u16(vmovn_u32(o2), vmovn_u32(o3));
                vst1q_u8(drow + (size_t)x * 4u, vcombine_u8(vqmovn_u16(lo16), vqmovn_u16(hi16)));
                if (arow) {
                    uint8x16_t ar = vld1q_u8(arow + (size_t)x * 4u);
                    uint16x8_t al = vmovl_u8(vget_low_u8(ar)), ah = vmovl_u8(vget_high_u8(ar));
                    vst1q_u32(ap + 0,  vaddw_u16(a0, vget_low_u16(al)));
                    vst1q_u32(ap + 4,  vaddw_u16(a1, vget_high_u16(al)));
                    vst1q_u32(ap + 8,  vaddw_u16(a2, vget_low_u16(ah)));
                    vst1q_u32(ap + 12, vaddw_u16(a3, vget_high_u16(ah)));
                } else if (srow) {
                    uint8x16_t sr = vld1q_u8(srow + (size_t)x * 4u);
                    uint16x8_t sl = vmovl_u8(vget_low_u8(sr)), sh = vmovl_u8(vget_high_u8(sr));
                    vst1q_u32(ap + 0,  vsubw_u16(a0, vget_low_u16(sl)));
                    vst1q_u32(ap + 4,  vsubw_u16(a1, vget_high_u16(sl)));
                    vst1q_u32(ap + 8,  vsubw_u16(a2, vget_low_u16(sh)));
                    vst1q_u32(ap + 12, vsubw_u16(a3, vget_high_u16(sh)));
                }
            }
        }
#endif
        for (; x < sw; x++) {
            uint32_t* ap = acc + (size_t)x * 4u;
            uint8_t* dp = drow + (size_t)x * 4u;
            dp[0] = (uint8_t)(((uint64_t)ap[0] * mul + (1ULL << 23)) >> 24);
            dp[1] = (uint8_t)(((uint64_t)ap[1] * mul + (1ULL << 23)) >> 24);
            dp[2] = (uint8_t)(((uint64_t)ap[2] * mul + (1ULL << 23)) >> 24);
            dp[3] = (uint8_t)(((uint64_t)ap[3] * mul + (1ULL << 23)) >> 24);
            if (arow) {
                const uint8_t* p = arow + (size_t)x * 4u;
                ap[0] += p[0]; ap[1] += p[1]; ap[2] += p[2]; ap[3] += p[3];
            }
            if (srow) {
                const uint8_t* p = srow + (size_t)x * 4u;
                ap[0] -= p[0]; ap[1] -= p[1]; ap[2] -= p[2]; ap[3] -= p[3];
            }
        }
    }
}

FL_EXPORT int32_t fastlottie_blur_surface(
    uint32_t* pixels,
    int32_t width,
    int32_t height,
    int32_t stride,
    double sigma_x,
    double sigma_y,
    int32_t root_width,
    int32_t root_height,
    int32_t* out_rect
) {
    if (!pixels || !out_rect || width <= 0 || height <= 0 || stride < width) return -1;
    if (root_width <= 0 || root_height <= 0 ||
        root_width > 65535 || root_height > 65535 || width > 65535 || height > 65535 ||
        !isfinite(sigma_x) || !isfinite(sigma_y) || sigma_x < 0.0 || sigma_y < 0.0 ||
        (size_t)stride > SIZE_MAX / sizeof(uint32_t) / (size_t)height) return -1;
    if (sigma_x == 0.0 && sigma_y == 0.0) {
        out_rect[0] = 0; out_rect[1] = 0; out_rect[2] = width; out_rect[3] = height;
        return 1;
    }

    // Locate tight non-transparent pixel support and detect alpha-only buffers
    // (e.g. SourceAlpha shadows/glows where RGB == 0 everywhere).
    int32_t left = width, right = 0, top = height, bottom = 0;
    uint32_t rgb_or = 0;
    for (int32_t y = 0; y < height; y++) {
        const uint32_t* row = pixels + (size_t)y * (size_t)stride;
        int32_t x = 0;
        while (x <= width - 16 && !fl_or16(row + x)) x += 16;
        while (x < width && row[x] == 0) x++;
        if (x == width) continue;
        if (x < left) left = x;
        if (y < top) top = y;
        bottom = y + 1;
        int32_t end = width;
        while (end - right >= 16 && !fl_or16(row + end - 16)) end -= 16;
        while (end > right && row[end - 1] == 0) end--;
        if (end > right) right = end;
        if (!rgb_or && (sigma_x >= 2.0 || sigma_y >= 2.0)) {
            int32_t k = x;
            while (k <= end - 16 && !(fl_or16(row + k) & 0x00ffffffu)) k += 16;
            for (; k < end && !rgb_or; k++) rgb_or |= row[k] & 0x00ffffffu;
        }
    }
    if (right == 0) return 0;

    if (sigma_x > (double)root_width) sigma_x = (double)root_width;
    if (sigma_y > (double)root_height) sigma_y = (double)root_height;

    double sx_r = sigma_x * 3.0;
    if (sx_r < 0.0) sx_r = 0.0;
    if (sx_r > (double)root_width) sx_r = (double)root_width;
    int32_t rx = (int32_t)ceil(sx_r);

    double sy_r = sigma_y * 3.0;
    if (sy_r < 0.0) sy_r = 0.0;
    if (sy_r > (double)root_height) sy_r = (double)root_height;
    int32_t ry = (int32_t)ceil(sy_r);

    int32_t x0 = left - rx; if (x0 < 0) x0 = 0;
    int32_t x1 = rx > width - right ? width : right + rx;
    int32_t y0 = top - ry; if (y0 < 0) y0 = 0;
    int32_t y1 = ry > height - bottom ? height : bottom + ry;
    int32_t sw = x1 - x0;
    int32_t active_h = bottom - top;
    int32_t out_h = y1 - y0;
    if (sw <= 0 || active_h <= 0 || out_h <= 0) return 0;

    const size_t need_px = (size_t)sw * (size_t)out_h;
    // W3C SVG 2 §15.17 3-pass sliding-window box blur: O(W*H) independent of
    // sigma! Used for sigma >= 2.0 on non-trivial regions (> 2500 px) where FIR
    // becomes O(W*H*sigma) bottleneck; exact FIR NEON is retained for tiny
    // sigmas (< 2.0) and small impulse regions (<= 2500 px).
    const int allow_box = (need_px > 2500u);
    const int use_box_x = allow_box && (sigma_x >= 2.0);
    const int use_box_y = allow_box && (sigma_y >= 2.0);

    const int box_only = (use_box_x || sigma_x == 0.0) && (use_box_y || sigma_y == 0.0);
    const int alpha_only = box_only && !rgb_or;

    // FIR needs only the active rows. A vertical box pass expands both
    // planes into the halo and also needs a row of channel sums. Keep all
    // scratch in one call-scoped allocation so retiring workers leave none.
    const size_t plane_px = use_box_y ? need_px : (size_t)sw * active_h;
    const size_t plane_words = alpha_only ? (plane_px + 3) / 4 : plane_px;
    const size_t planes = (use_box_x || use_box_y) ? 2 : 1;
    const size_t channels = alpha_only ? 1 : 4;
    const size_t max_words = SIZE_MAX / sizeof(uint32_t);
    if (use_box_y && (size_t)sw > max_words / channels) return -1;
    const size_t acc_words = use_box_y ? (size_t)sw * channels : 0;
    if (plane_words > (max_words - acc_words) / planes) return -1;
    const size_t total_words = plane_words * planes + acc_words;
    uint32_t stack_buf[2048];
    uint32_t* buf_a = total_words <= 2048
        ? stack_buf
        : (uint32_t*)malloc(total_words * sizeof(uint32_t));
    if (!buf_a) return -1;
    uint32_t* buf_b = buf_a + plane_words;
    uint32_t* acc = buf_a + plane_words * planes;

    if (box_only) {
        if (alpha_only) {
            // 1-channel alpha-only fast path (4x less memory bandwidth).
            uint8_t* a0 = (uint8_t*)buf_a;
            uint8_t* a1 = (uint8_t*)buf_b;
            for (int32_t y = 0; y < active_h; y++) {
                const uint32_t* srow = pixels + (size_t)(top + y) * (size_t)stride + x0;
                uint8_t* drow = a0 + (size_t)y * (size_t)sw;
                for (int32_t x = 0; x < sw; x++) drow[x] = (uint8_t)(srow[x] >> 24);
            }
            uint8_t* cur = a0;
            uint8_t* alt = a1;
            if (sigma_x > 0.0) {
                int32_t lo[3], hi[3], bw[3];
                fl_svg_box_params(sigma_x, lo, hi, bw);
                fl_box_h_alpha(cur, alt, sw, active_h, lo[0], hi[0], bw[0]);
                fl_box_h_alpha(alt, cur, sw, active_h, lo[1], hi[1], bw[1]);
                fl_box_h_alpha(cur, alt, sw, active_h, lo[2], hi[2], bw[2]);
                uint8_t* tmp = cur; cur = alt; alt = tmp;
            }
            if (sigma_y > 0.0) {
                int32_t lo[3], hi[3], bw[3];
                fl_svg_box_params(sigma_y, lo, hi, bw);
                fl_box_v_alpha(cur, alt, NULL, 0, 0, 0, sw, active_h, out_h, y0 - top, lo[0], hi[0], bw[0], acc);
                fl_box_v_alpha(alt, cur, NULL, 0, 0, 0, sw, out_h, out_h, 0, lo[1], hi[1], bw[1], acc);
                fl_box_v_alpha(cur, NULL, pixels, stride, x0, y0, sw, out_h, out_h, 0, lo[2], hi[2], bw[2], acc);
            } else {
                for (int32_t y = 0; y < active_h; y++) {
                    const uint8_t* srow = cur + (size_t)y * (size_t)sw;
                    uint32_t* drow = pixels + (size_t)(top + y) * (size_t)stride + x0;
                    for (int32_t x = 0; x < sw; x++) drow[x] = ((uint32_t)srow[x]) << 24;
                }
            }
        } else {
            // 4-channel RGBA 3-pass sliding box blur with NEON vertical pass.
            for (int32_t y = 0; y < active_h; y++) {
                memcpy(
                    buf_a + (size_t)y * (size_t)sw,
                    pixels + (size_t)(top + y) * (size_t)stride + x0,
                    (size_t)sw * sizeof(uint32_t)
                );
            }
            uint32_t* cur = buf_a;
            uint32_t* alt = buf_b;
            if (sigma_x > 0.0) {
                int32_t lo[3], hi[3], bw[3];
                fl_svg_box_params(sigma_x, lo, hi, bw);
                fl_box_h_rgba(cur, alt, sw, active_h, lo[0], hi[0], bw[0]);
                fl_box_h_rgba(alt, cur, sw, active_h, lo[1], hi[1], bw[1]);
                fl_box_h_rgba(cur, alt, sw, active_h, lo[2], hi[2], bw[2]);
                uint32_t* tmp = cur; cur = alt; alt = tmp;
            }
            if (sigma_y > 0.0) {
                int32_t lo[3], hi[3], bw[3];
                fl_svg_box_params(sigma_y, lo, hi, bw);
                fl_box_v_rgba(cur, alt, sw, 0, 0, sw, active_h, out_h, y0 - top, lo[0], hi[0], bw[0], acc);
                fl_box_v_rgba(alt, cur, sw, 0, 0, sw, out_h, out_h, 0, lo[1], hi[1], bw[1], acc);
                fl_box_v_rgba(cur, pixels, stride, x0, y0, sw, out_h, out_h, 0, lo[2], hi[2], bw[2], acc);
            } else {
                for (int32_t y = 0; y < active_h; y++) {
                    memcpy(
                        pixels + (size_t)(top + y) * (size_t)stride + x0,
                        cur + (size_t)y * (size_t)sw,
                        (size_t)sw * sizeof(uint32_t)
                    );
                }
            }
        }
        if (buf_a != stack_buf) free(buf_a);
        out_rect[0] = x0; out_rect[1] = y0; out_rect[2] = x1; out_rect[3] = y1;
        return 1;
    }

    // Small-sigma exact FIR path.
    const int32_t fir_x = use_box_x ? 0 : rx;
    const int32_t fir_y = use_box_y ? 0 : ry;
    const int32_t max_r = fir_x > fir_y ? fir_x : fir_y;
    uint32_t stack_w[256];
    uint32_t* w_q = (max_r < 256)
        ? stack_w
        : (uint32_t*)malloc(((size_t)max_r + 1) * sizeof(uint32_t));
    if (!w_q) {
        if (buf_a != stack_buf) free(buf_a);
        return -1;
    }

    // Horizontal pass: pixels -> buf_a.
    if (sigma_x == 0.0) {
        for (int32_t y = top; y < bottom; y++) {
            memcpy(
                buf_a + (size_t)(y - top) * (size_t)sw,
                pixels + (size_t)y * (size_t)stride + x0,
                (size_t)sw * sizeof(uint32_t)
            );
        }
    } else if (use_box_x) {
        for (int32_t y = 0; y < active_h; y++) {
            memcpy(
                buf_b + (size_t)y * (size_t)sw,
                pixels + (size_t)(top + y) * (size_t)stride + x0,
                (size_t)sw * sizeof(uint32_t)
            );
        }
        int32_t lo[3], hi[3], bw[3];
        fl_svg_box_params(sigma_x, lo, hi, bw);
        fl_box_h_rgba(buf_b, buf_a, sw, active_h, lo[0], hi[0], bw[0]);
        fl_box_h_rgba(buf_a, buf_b, sw, active_h, lo[1], hi[1], bw[1]);
        fl_box_h_rgba(buf_b, buf_a, sw, active_h, lo[2], hi[2], bw[2]);
    } else {
        double sum = 1.0;
        for (int32_t i = 1; i <= rx; i++) {
            double v = (double)i / sigma_x;
            sum += 2.0 * exp(-0.5 * v * v);
        }
        double inv_sum = 65536.0 / sum;
        w_q[0] = (uint32_t)llround(inv_sum);
        for (int32_t i = 1; i <= rx; i++) {
            double v = (double)i / sigma_x;
            w_q[i] = (uint32_t)llround(exp(-0.5 * v * v) * inv_sum);
        }
        blur_pass_swar(
            pixels, buf_a, stride, sw,
            x0, x1, top, bottom,
            left, right, top, bottom, x0, rx, w_q, 1
        );
    }

    // Vertical pass: buf_a -> pixels.
    if (sigma_y == 0.0) {
        for (int32_t y = top; y < bottom; y++) {
            memcpy(
                pixels + (size_t)y * (size_t)stride + x0,
                buf_a + (size_t)(y - top) * (size_t)sw,
                (size_t)sw * sizeof(uint32_t)
            );
        }
    } else if (use_box_y) {
        int32_t lo[3], hi[3], bw[3];
        fl_svg_box_params(sigma_y, lo, hi, bw);
        fl_box_v_rgba(buf_a, buf_b, sw, 0, 0, sw, active_h, out_h, y0 - top, lo[0], hi[0], bw[0], acc);
        fl_box_v_rgba(buf_b, buf_a, sw, 0, 0, sw, out_h, out_h, 0, lo[1], hi[1], bw[1], acc);
        fl_box_v_rgba(buf_a, pixels, stride, x0, y0, sw, out_h, out_h, 0, lo[2], hi[2], bw[2], acc);
    } else {
        double sum = 1.0;
        for (int32_t i = 1; i <= ry; i++) {
            double v = (double)i / sigma_y;
            sum += 2.0 * exp(-0.5 * v * v);
        }
        double inv_sum = 65536.0 / sum;
        w_q[0] = (uint32_t)llround(inv_sum);
        for (int32_t i = 1; i <= ry; i++) {
            double v = (double)i / sigma_y;
            w_q[i] = (uint32_t)llround(exp(-0.5 * v * v) * inv_sum);
        }
        blur_pass_swar(
            buf_a, pixels, sw, stride,
            x0, x1, y0, y1,
            left, right, top, bottom, x0, ry, w_q, 0
        );
    }

    if (w_q != stack_w) free(w_q);
    if (buf_a != stack_buf) free(buf_a);
    out_rect[0] = x0;
    out_rect[1] = y0;
    out_rect[2] = x1;
    out_rect[3] = y1;
    return 1;
}

#undef FL_ALWAYS_INLINE
