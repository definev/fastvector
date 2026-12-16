// Process-wide native shared compressed frame cache (outside Dart GC heap) and
// thread-safe Android ANativeWindow direct-write hardware surface bridge.
//
// Design goals:
// - Store all compressed FLQ/RLE32/RAW frame payloads in native C memory so
//   multi-isolate workers share one unified budget with zero Dart GC headroom
//   and instant OS reclamation on eviction/clear.
// - Keep Android hardware surface presentation 100% write-only (NEON BGRA->RGBA)
//   directly from worker threads into ANativeWindow_Buffer.bits, eliminating
//   ui.decodeImageFromPixels, ImmutableBuffer copies, and Vulkan VMA churn.

#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

#if defined(__ARM_NEON) || defined(__aarch64__)
#include <arm_neon.h>
#endif

#if defined(_WIN32)
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#define FL_EXPORT __declspec(dllexport)
typedef CRITICAL_SECTION fl_mutex_t;
static inline void fl_mutex_init(fl_mutex_t *m) { InitializeCriticalSection(m); }
static inline void fl_mutex_destroy(fl_mutex_t *m) { DeleteCriticalSection(m); }
static inline void fl_mutex_lock(fl_mutex_t *m) { EnterCriticalSection(m); }
static inline void fl_mutex_unlock(fl_mutex_t *m) { LeaveCriticalSection(m); }
#else
#include <pthread.h>
#define FL_EXPORT __attribute__((visibility("default")))
typedef pthread_mutex_t fl_mutex_t;
static inline void fl_mutex_init(fl_mutex_t *m) { pthread_mutex_init(m, NULL); }
static inline void fl_mutex_destroy(fl_mutex_t *m) { pthread_mutex_destroy(m); }
static inline void fl_mutex_lock(fl_mutex_t *m) { pthread_mutex_lock(m); }
static inline void fl_mutex_unlock(fl_mutex_t *m) { pthread_mutex_unlock(m); }
#endif

#if defined(__ANDROID__)
#include <dlfcn.h>
#include <android/native_window.h>
#endif

// Existing codec symbols compiled into the same fastlottie_cache shared lib.
extern int32_t fastlottie_find_nonzero_bbox(
    const uint32_t *pixels, int32_t pixel_offset, int32_t width, int32_t height,
    int32_t *out_bounds4);
extern int32_t fastlottie_rle32_encode_cropped(
    const uint32_t *src, int32_t src_base_offset, int32_t src_stride,
    int32_t full_w, int32_t full_h,
    int32_t crop_x, int32_t crop_y, int32_t crop_w, int32_t crop_h,
    uint32_t *dst, int32_t dst_cap_words, int32_t compute_fp,
    uint32_t *out_meta3);
extern int32_t fastlottie_rle32_decode_strided(
    const uint32_t *src, int32_t src_words,
    uint32_t *dst, int32_t dst_base_offset, int32_t dst_stride,
    int32_t dst_x, int32_t dst_y, int32_t crop_w, int32_t crop_h);
extern int32_t fastlottie_flq_encode_cropped(
    const uint32_t *src, int32_t src_base_offset, int32_t src_stride,
    int32_t full_w, int32_t full_h,
    int32_t crop_x, int32_t crop_y, int32_t crop_w, int32_t crop_h,
    uint8_t *dst, int32_t dst_cap_bytes, int32_t compute_fp,
    uint32_t *out_meta3);
extern int32_t fastlottie_flq_decode_strided(
    const uint8_t *src, int32_t src_len,
    uint32_t *dst, int32_t dst_base_offset, int32_t dst_stride,
    int32_t dst_x, int32_t dst_y, int32_t crop_w, int32_t crop_h,
    int32_t skip_zero_runs);
extern void fastlottie_fingerprint_cropped_u32(
    const uint32_t *src, int32_t src_base_offset, int32_t src_stride,
    int32_t full_w, int32_t full_h,
    int32_t crop_x, int32_t crop_y, int32_t crop_w, int32_t crop_h,
    uint32_t *out_fp2);

// ============================================================================
// 1. Write-only BGRA8888 -> RGBA8888 SIMD row blit
// ============================================================================

static inline void fl_copy_bgra_to_rgba_row(uint32_t *dst, const uint32_t *src,
                                            int32_t count) {
    int32_t i = 0;
#if defined(__aarch64__)
    static const uint8_t kBgraToRgbaIdx[16] = {
        2, 1, 0, 3, 6, 5, 4, 7, 10, 9, 8, 11, 14, 13, 12, 15
    };
    const uint8x16_t tbl = vld1q_u8(kBgraToRgbaIdx);
    const uint8_t *sp = (const uint8_t *)src;
    uint8_t *dp = (uint8_t *)dst;
    for (; i + 16 <= count; i += 16) {
        uint8x16_t v0 = vqtbl1q_u8(vld1q_u8(sp), tbl);
        uint8x16_t v1 = vqtbl1q_u8(vld1q_u8(sp + 16), tbl);
        uint8x16_t v2 = vqtbl1q_u8(vld1q_u8(sp + 32), tbl);
        uint8x16_t v3 = vqtbl1q_u8(vld1q_u8(sp + 48), tbl);
        vst1q_u8(dp, v0);
        vst1q_u8(dp + 16, v1);
        vst1q_u8(dp + 32, v2);
        vst1q_u8(dp + 48, v3);
        sp += 64;
        dp += 64;
    }
    for (; i + 4 <= count; i += 4) {
        vst1q_u8(dp, vqtbl1q_u8(vld1q_u8(sp), tbl));
        sp += 16;
        dp += 16;
    }
#endif
    for (; i < count; ++i) {
        const uint32_t px = src[i];
        dst[i] = (px & 0xFF00FF00u) |
                 ((px & 0x00FF0000u) >> 16) |
                 ((px & 0x000000FFu) << 16);
    }
}

// ============================================================================
// 2. Thread-safe Android ANativeWindow opaque surface handle table
// ============================================================================

#define FL_MAX_SURFACES 512

typedef struct FlSurfaceSlot {
    fl_mutex_t op_lock;
    void *win;
    int32_t width;
    int32_t height;
    uint32_t gen;
    int32_t active;
    int32_t closed;
    int32_t refs;
} FlSurfaceSlot;

static fl_mutex_t g_surface_table_lock;
static int g_surface_table_init = 0;
static FlSurfaceSlot g_surfaces[FL_MAX_SURFACES];
static uint32_t g_surface_next_gen = 1;

#if defined(__ANDROID__)
typedef int32_t (*fn_ANativeWindow_lock)(ANativeWindow *, ANativeWindow_Buffer *, ARect *);
typedef int32_t (*fn_ANativeWindow_unlockAndPost)(ANativeWindow *);
typedef void (*fn_ANativeWindow_acquire)(ANativeWindow *);
typedef void (*fn_ANativeWindow_release)(ANativeWindow *);
typedef int32_t (*fn_ANativeWindow_setBuffersGeometry)(ANativeWindow *, int32_t, int32_t, int32_t);

static fn_ANativeWindow_lock p_win_lock = NULL;
static fn_ANativeWindow_unlockAndPost p_win_unlock = NULL;
static fn_ANativeWindow_acquire p_win_acquire = NULL;
static fn_ANativeWindow_release p_win_release = NULL;
static fn_ANativeWindow_setBuffersGeometry p_win_set_geom = NULL;
static int g_android_lib_loaded = 0;

static int fl_ensure_android_window_api(void) {
    if (g_android_lib_loaded) {
        return p_win_lock && p_win_unlock && p_win_acquire && p_win_release;
    }
    g_android_lib_loaded = 1;
    void *lib = dlopen("libandroid.so", RTLD_NOW | RTLD_LOCAL);
    if (!lib) return 0;
    p_win_lock = (fn_ANativeWindow_lock)dlsym(lib, "ANativeWindow_lock");
    p_win_unlock = (fn_ANativeWindow_unlockAndPost)dlsym(lib, "ANativeWindow_unlockAndPost");
    p_win_acquire = (fn_ANativeWindow_acquire)dlsym(lib, "ANativeWindow_acquire");
    p_win_release = (fn_ANativeWindow_release)dlsym(lib, "ANativeWindow_release");
    p_win_set_geom = (fn_ANativeWindow_setBuffersGeometry)dlsym(
        lib, "ANativeWindow_setBuffersGeometry");
    return p_win_lock && p_win_unlock && p_win_acquire && p_win_release;
}
#endif

// Pluggable host surface backend (used by iOS CVPixelBuffer/IOSurface plugin so
// fastlottie_core stays framework-free and immune to linker dead-code stripping).
typedef void (*fl_surface_retain_fn)(void *obj);
typedef void (*fl_surface_release_fn)(void *obj);
typedef int32_t (*fl_surface_lock_fn)(
    void *obj, uint32_t **out_bits,
    int32_t *out_w, int32_t *out_h, int32_t *out_stride_px);
typedef void (*fl_surface_unlock_present_fn)(void *obj);
typedef int32_t (*fl_surface_host_is_attached_fn)(void);
typedef int64_t (*fl_surface_host_create_fn)(
    int32_t width, int32_t height, int64_t *out_obj_ptr);
typedef void (*fl_surface_host_dispose_fn)(int64_t texture_id, int32_t immediate);
typedef void (*fl_surface_host_trim_pool_fn)(void);

typedef struct FlSurfaceHostOps {
    int32_t is_bgra;
    int32_t ring_slots;
    fl_surface_retain_fn retain;
    fl_surface_release_fn release;
    fl_surface_lock_fn lock;
    fl_surface_unlock_present_fn unlock_present;
    fl_surface_host_is_attached_fn is_attached;
    fl_surface_host_create_fn create_surface;
    fl_surface_host_dispose_fn dispose_surface;
    fl_surface_host_trim_pool_fn trim_pool;
} FlSurfaceHostOps;

static FlSurfaceHostOps g_host_ops;
static int32_t g_has_host_ops = 0;

FL_EXPORT void fastlottie_surface_set_host_ops(const FlSurfaceHostOps *ops) {
    if (!ops || !ops->retain || !ops->release || !ops->lock ||
        !ops->unlock_present || !ops->is_attached || !ops->create_surface ||
        !ops->dispose_surface || !ops->trim_pool) {
        g_has_host_ops = 0;
        memset(&g_host_ops, 0, sizeof(g_host_ops));
        return;
    }
    g_host_ops = *ops;
    g_has_host_ops = 1;
}

FL_EXPORT int32_t fastlottie_surface_host_is_attached(void) {
    return (g_has_host_ops && g_host_ops.is_attached) ? g_host_ops.is_attached() : 0;
}

FL_EXPORT int32_t fastlottie_surface_host_ring_slots(void) {
    return (g_has_host_ops && g_host_ops.ring_slots > 0) ? g_host_ops.ring_slots : 4;
}

FL_EXPORT int64_t fastlottie_surface_host_create(
    int32_t width, int32_t height, int64_t *out_obj_ptr) {
    if (out_obj_ptr) *out_obj_ptr = 0;
    if (!g_has_host_ops || !g_host_ops.create_surface) return -1;
    return g_host_ops.create_surface(width, height, out_obj_ptr);
}

FL_EXPORT void fastlottie_surface_host_dispose(
    int64_t texture_id, int32_t immediate) {
    if (g_has_host_ops && g_host_ops.dispose_surface) {
        g_host_ops.dispose_surface(texture_id, immediate);
    }
}

FL_EXPORT void fastlottie_surface_host_trim_pool(void) {
    if (g_has_host_ops && g_host_ops.trim_pool) {
        g_host_ops.trim_pool();
    }
}

static inline void fl_zero_rect_rows(uint32_t *dst, int32_t stride,
                                     int32_t bw, int32_t bh) {
    if (stride == bw) {
        memset(dst, 0, (size_t)bw * (size_t)bh * sizeof(uint32_t));
    } else {
        for (int32_t y = 0; y < bh; ++y) {
            memset(dst + (size_t)y * (size_t)stride, 0,
                   (size_t)bw * sizeof(uint32_t));
        }
    }
}

#if !defined(_WIN32)
static pthread_once_t g_surface_once = PTHREAD_ONCE_INIT;
static void fl_init_surface_table_once(void) {
    fl_mutex_init(&g_surface_table_lock);
    for (int i = 0; i < FL_MAX_SURFACES; ++i) {
        fl_mutex_init(&g_surfaces[i].op_lock);
    }
    g_surface_table_init = 1;
}
#endif

static void fl_ensure_surface_table(void) {
#if !defined(_WIN32)
    pthread_once(&g_surface_once, fl_init_surface_table_once);
#else
    if (g_surface_table_init) return;
    g_surface_table_init = 1;
    fl_mutex_init(&g_surface_table_lock);
    for (int i = 0; i < FL_MAX_SURFACES; ++i) {
        fl_mutex_init(&g_surfaces[i].op_lock);
    }
#endif
}

static FlSurfaceSlot *fl_surface_acquire(uint64_t handle) {
    if (handle == 0 || !g_surface_table_init) return NULL;
    const uint32_t idx = (uint32_t)(handle & 0xFFFFu);
    const uint32_t gen = (uint32_t)(handle >> 16);
    if (idx == 0 || idx > FL_MAX_SURFACES) return NULL;
    FlSurfaceSlot *slot = &g_surfaces[idx - 1];
    fl_mutex_lock(&g_surface_table_lock);
    if (!slot->active || slot->closed || slot->gen != gen || !slot->win) {
        fl_mutex_unlock(&g_surface_table_lock);
        return NULL;
    }
    slot->refs++;
    fl_mutex_unlock(&g_surface_table_lock);
    return slot;
}

static void fl_surface_release_ref(FlSurfaceSlot *slot) {
    if (!slot) return;
    void *win_to_release = NULL;
    fl_mutex_lock(&g_surface_table_lock);
    if (slot->refs > 0) slot->refs--;
    if (slot->closed && slot->refs == 0 && slot->win) {
        win_to_release = slot->win;
        slot->win = NULL;
        slot->active = 0;
        slot->closed = 0;
    }
    fl_mutex_unlock(&g_surface_table_lock);
    if (win_to_release) {
        if (g_has_host_ops && g_host_ops.release) {
            g_host_ops.release(win_to_release);
        }
#if defined(__ANDROID__)
        else if (p_win_release) {
            p_win_release((ANativeWindow *)win_to_release);
        }
#endif
    }
}

FL_EXPORT uint64_t fastlottie_surface_register(int64_t native_window_ptr,
                                               int32_t width, int32_t height) {
    if (native_window_ptr == 0 || width <= 0 || height <= 0) return 0;
    const int use_host = g_has_host_ops && g_host_ops.retain;
    if (!use_host) {
#if defined(__ANDROID__)
        if (!fl_ensure_android_window_api()) return 0;
#else
        return 0;
#endif
    }
    fl_ensure_surface_table();
    fl_mutex_lock(&g_surface_table_lock);
    int found = -1;
    for (int i = 0; i < FL_MAX_SURFACES; ++i) {
        if (!g_surfaces[i].active && g_surfaces[i].refs == 0) {
            found = i;
            break;
        }
    }
    if (found < 0) {
        fl_mutex_unlock(&g_surface_table_lock);
        return 0;
    }
    FlSurfaceSlot *slot = &g_surfaces[found];
    uint32_t gen = g_surface_next_gen++;
    if (gen == 0) gen = g_surface_next_gen++;
    void *win = (void *)(uintptr_t)native_window_ptr;
    if (use_host) {
        g_host_ops.retain(win);
    }
#if defined(__ANDROID__)
    else {
        p_win_acquire((ANativeWindow *)win);
    }
#endif
    slot->win = win;
    slot->width = width;
    slot->height = height;
    slot->gen = gen;
    slot->active = 1;
    slot->closed = 0;
    slot->refs = 0;
    fl_mutex_unlock(&g_surface_table_lock);
#if defined(__ANDROID__)
    if (!use_host && p_win_set_geom) {
        p_win_set_geom((ANativeWindow *)win, width, height, WINDOW_FORMAT_RGBA_8888);
    }
#endif
    return ((uint64_t)gen << 16) | (uint64_t)(found + 1);
}

// Marks the surface closed and synchronizes with any active op_lock holder so
// the caller can safely close the backing ImageReader right after this returns.
FL_EXPORT void fastlottie_surface_close(uint64_t handle) {
    if (handle == 0 || !g_surface_table_init) return;
    const uint32_t idx = (uint32_t)(handle & 0xFFFFu);
    const uint32_t gen = (uint32_t)(handle >> 16);
    if (idx == 0 || idx > FL_MAX_SURFACES) return;
    FlSurfaceSlot *slot = &g_surfaces[idx - 1];

    fl_mutex_lock(&g_surface_table_lock);
    if (!slot->active || slot->gen != gen) {
        fl_mutex_unlock(&g_surface_table_lock);
        return;
    }
    slot->closed = 1;
    fl_mutex_unlock(&g_surface_table_lock);

    // Wait for any in-flight ANativeWindow_lock/unlockAndPost to finish.
    fl_mutex_lock(&slot->op_lock);
    void *win_to_release = NULL;
    fl_mutex_lock(&g_surface_table_lock);
    if (slot->refs == 0 && slot->win) {
        win_to_release = slot->win;
        slot->win = NULL;
        slot->active = 0;
        slot->closed = 0;
    }
    fl_mutex_unlock(&g_surface_table_lock);
    fl_mutex_unlock(&slot->op_lock);

    if (win_to_release) {
        if (g_has_host_ops && g_host_ops.release) {
            g_host_ops.release(win_to_release);
        }
#if defined(__ANDROID__)
        else if (p_win_release) {
            p_win_release((ANativeWindow *)win_to_release);
        }
#endif
    }
}

FL_EXPORT int32_t fastlottie_surface_present_u32(
    uint64_t handle, const uint32_t *src_bgra, int32_t width, int32_t height) {
    if (!src_bgra || width <= 0 || height <= 0) return -1;
    if (g_has_host_ops && g_host_ops.lock && g_host_ops.unlock_present) {
        FlSurfaceSlot *slot = fl_surface_acquire(handle);
        if (!slot) return -1;
        int32_t ok = -1;
        fl_mutex_lock(&slot->op_lock);
        if (!slot->closed && slot->win) {
            uint32_t *dst = NULL;
            int32_t bw = 0, bh = 0, stride = 0;
            if (g_host_ops.lock(slot->win, &dst, &bw, &bh, &stride) > 0 && dst) {
                const int32_t copy_w = width < bw ? width : bw;
                const int32_t copy_h = height < bh ? height : bh;
                if (g_host_ops.is_bgra && stride == width && copy_w == width &&
                    copy_w == bw && copy_h == bh) {
                    memcpy(dst, src_bgra,
                           (size_t)copy_w * (size_t)copy_h * sizeof(uint32_t));
                } else {
                    for (int32_t y = 0; y < copy_h; ++y) {
                        uint32_t *drow = dst + (size_t)y * (size_t)stride;
                        const uint32_t *srow = src_bgra + (size_t)y * (size_t)width;
                        if (g_host_ops.is_bgra) {
                            memcpy(drow, srow, (size_t)copy_w * sizeof(uint32_t));
                        } else {
                            fl_copy_bgra_to_rgba_row(drow, srow, copy_w);
                        }
                        if (copy_w < bw) {
                            memset(drow + copy_w, 0,
                                   (size_t)(bw - copy_w) * sizeof(uint32_t));
                        }
                    }
                    for (int32_t y = copy_h; y < bh; ++y) {
                        memset(dst + (size_t)y * (size_t)stride, 0,
                               (size_t)bw * sizeof(uint32_t));
                    }
                }
                g_host_ops.unlock_present(slot->win);
                ok = 1;
            }
        }
        fl_mutex_unlock(&slot->op_lock);
        fl_surface_release_ref(slot);
        return ok;
    }
#if defined(__ANDROID__)
    if (!src_bgra || width <= 0 || height <= 0) return -1;
    FlSurfaceSlot *slot = fl_surface_acquire(handle);
    if (!slot) return -1;
    int32_t ok = -1;
    fl_mutex_lock(&slot->op_lock);
    if (!slot->closed && slot->win) {
        ANativeWindow_Buffer buf;
        memset(&buf, 0, sizeof(buf));
        if (p_win_lock((ANativeWindow *)slot->win, &buf, NULL) == 0 && buf.bits) {
            const int32_t copy_w = width < buf.width ? width : buf.width;
            const int32_t copy_h = height < buf.height ? height : buf.height;
            uint32_t *dst = (uint32_t *)buf.bits;
            for (int32_t y = 0; y < copy_h; ++y) {
                uint32_t *drow = dst + (size_t)y * (size_t)buf.stride;
                fl_copy_bgra_to_rgba_row(
                    drow, src_bgra + (size_t)y * (size_t)width, copy_w);
                if (copy_w < buf.width) {
                    memset(drow + copy_w, 0,
                           (size_t)(buf.width - copy_w) * sizeof(uint32_t));
                }
            }
            for (int32_t y = copy_h; y < buf.height; ++y) {
                memset(dst + (size_t)y * (size_t)buf.stride, 0,
                       (size_t)buf.width * sizeof(uint32_t));
            }
            p_win_unlock((ANativeWindow *)slot->win);
            ok = 1;
        }
    }
    fl_mutex_unlock(&slot->op_lock);
    fl_surface_release_ref(slot);
    return ok;
#else
    (void)handle;
    (void)src_bgra;
    (void)width;
    (void)height;
    return -1;
#endif
}

static int32_t fl_surface_present_cropped_u32(
    uint64_t handle, const uint32_t *crop_bgra,
    int32_t full_w, int32_t full_h,
    int32_t min_x, int32_t min_y, int32_t crop_w, int32_t crop_h) {
    if (g_has_host_ops && g_host_ops.lock && g_host_ops.unlock_present) {
        FlSurfaceSlot *slot = fl_surface_acquire(handle);
        if (!slot) return -1;
        int32_t ok = -1;
        fl_mutex_lock(&slot->op_lock);
        if (!slot->closed && slot->win) {
            uint32_t *dst = NULL;
            int32_t bw = 0, bh = 0, stride = 0;
            if (g_host_ops.lock(slot->win, &dst, &bw, &bh, &stride) > 0 && dst) {
                if (!crop_bgra || crop_w <= 0 || crop_h <= 0 ||
                    min_x >= bw || min_y >= bh) {
                    fl_zero_rect_rows(dst, stride, bw, bh);
                } else {
                    const int32_t y0 = min_y < 0 ? 0 : min_y;
                    const int32_t y1 = (min_y + crop_h) < bh ? (min_y + crop_h) : bh;
                    const int32_t x0 = min_x < 0 ? 0 : min_x;
                    const int32_t x1 = (min_x + crop_w) < bw ? (min_x + crop_w) : bw;
                    const int32_t copy_w = x1 - x0;
                    for (int32_t y = 0; y < y0; ++y) {
                        memset(dst + (size_t)y * (size_t)stride, 0,
                               (size_t)bw * sizeof(uint32_t));
                    }
                    for (int32_t y = y0; y < y1; ++y) {
                        uint32_t *drow = dst + (size_t)y * (size_t)stride;
                        if (x0 > 0) {
                            memset(drow, 0, (size_t)x0 * sizeof(uint32_t));
                        }
                        if (copy_w > 0) {
                            const uint32_t *srow =
                                crop_bgra + (size_t)(y - min_y) * (size_t)crop_w +
                                (size_t)(x0 - min_x);
                            if (g_host_ops.is_bgra) {
                                memcpy(drow + x0, srow,
                                       (size_t)copy_w * sizeof(uint32_t));
                            } else {
                                fl_copy_bgra_to_rgba_row(drow + x0, srow, copy_w);
                            }
                        }
                        if (x1 < bw) {
                            memset(drow + x1, 0,
                                   (size_t)(bw - x1) * sizeof(uint32_t));
                        }
                    }
                    for (int32_t y = y1; y < bh; ++y) {
                        memset(dst + (size_t)y * (size_t)stride, 0,
                               (size_t)bw * sizeof(uint32_t));
                    }
                }
                g_host_ops.unlock_present(slot->win);
                ok = 1;
            }
        }
        fl_mutex_unlock(&slot->op_lock);
        fl_surface_release_ref(slot);
        (void)full_w;
        (void)full_h;
        return ok;
    }
#if defined(__ANDROID__)
    FlSurfaceSlot *slot = fl_surface_acquire(handle);
    if (!slot) return -1;
    int32_t ok = -1;
    fl_mutex_lock(&slot->op_lock);
    if (!slot->closed && slot->win) {
        ANativeWindow_Buffer buf;
        memset(&buf, 0, sizeof(buf));
        if (p_win_lock((ANativeWindow *)slot->win, &buf, NULL) == 0 && buf.bits) {
            uint32_t *dst = (uint32_t *)buf.bits;
            const int32_t bw = buf.width;
            const int32_t bh = buf.height;
            const int32_t stride = buf.stride;
            if (!crop_bgra || crop_w <= 0 || crop_h <= 0 ||
                min_x >= bw || min_y >= bh) {
                for (int32_t y = 0; y < bh; ++y) {
                    memset(dst + (size_t)y * (size_t)stride, 0,
                           (size_t)bw * sizeof(uint32_t));
                }
            } else {
                const int32_t y0 = min_y < 0 ? 0 : min_y;
                const int32_t y1 = (min_y + crop_h) < bh ? (min_y + crop_h) : bh;
                const int32_t x0 = min_x < 0 ? 0 : min_x;
                const int32_t x1 = (min_x + crop_w) < bw ? (min_x + crop_w) : bw;
                const int32_t copy_w = x1 - x0;
                for (int32_t y = 0; y < y0; ++y) {
                    memset(dst + (size_t)y * (size_t)stride, 0,
                           (size_t)bw * sizeof(uint32_t));
                }
                for (int32_t y = y0; y < y1; ++y) {
                    uint32_t *drow = dst + (size_t)y * (size_t)stride;
                    if (x0 > 0) {
                        memset(drow, 0, (size_t)x0 * sizeof(uint32_t));
                    }
                    if (copy_w > 0) {
                        const uint32_t *srow =
                            crop_bgra + (size_t)(y - min_y) * (size_t)crop_w +
                            (size_t)(x0 - min_x);
                        fl_copy_bgra_to_rgba_row(drow + x0, srow, copy_w);
                    }
                    if (x1 < bw) {
                        memset(drow + x1, 0,
                               (size_t)(bw - x1) * sizeof(uint32_t));
                    }
                }
                for (int32_t y = y1; y < bh; ++y) {
                    memset(dst + (size_t)y * (size_t)stride, 0,
                           (size_t)bw * sizeof(uint32_t));
                }
            }
            p_win_unlock((ANativeWindow *)slot->win);
            ok = 1;
        }
    }
    fl_mutex_unlock(&slot->op_lock);
    fl_surface_release_ref(slot);
    (void)full_w;
    (void)full_h;
    return ok;
#else
    (void)handle;
    (void)crop_bgra;
    (void)full_w;
    (void)full_h;
    (void)min_x;
    (void)min_y;
    (void)crop_w;
    (void)crop_h;
    return -1;
#endif
}

// ============================================================================
// 3. Process-wide Shared Native Compressed Frame Cache (outside Dart GC heap)
// ============================================================================

#define FL_CODEC_EMPTY 0
#define FL_CODEC_FLQ   1
#define FL_CODEC_RLE32 2
#define FL_CODEC_RAW32 3

#define FL_MAX_CACHES 64
#define FL_ENTRY_BUCKETS 128

typedef struct FlFramePayload {
    int32_t refs;
    int32_t byte_len;
    int32_t min_x;
    int32_t min_y;
    int32_t max_x;
    int32_t max_y;
    uint32_t fp_hi;
    uint32_t fp_lo;
    uint8_t codec;
    uint8_t pad[3];
    // Followed immediately by payload bytes (aligned to 4 bytes).
} FlFramePayload;

typedef struct FlCacheEntry FlCacheEntry;

typedef struct FlCacheFrame {
    FlCacheEntry *entry;
    FlFramePayload *payload;
    int32_t frame_index;
    struct FlCacheFrame *lru_prev;
    struct FlCacheFrame *lru_next;
} FlCacheFrame;

struct FlCacheEntry {
    char *key;
    uint32_t hash;
    int32_t total_frames;
    int32_t slots_cap;
    int32_t cached_count;
    int32_t first_hint;
    int32_t oversized;
    int64_t ram_bytes;
    int64_t last_activity_clock;
    FlCacheFrame **slots;
    FlCacheEntry *bucket_next;
    FlCacheEntry *list_prev;
    FlCacheEntry *list_next;
};

typedef struct FlSharedCache {
    fl_mutex_t mu;
    uint32_t gen;
    int32_t active;
    int64_t max_ram_bytes;
    int64_t ram_bytes;
    int64_t ram_clock;
    int32_t entry_count;
    FlCacheEntry *buckets[FL_ENTRY_BUCKETS];
    FlCacheEntry *entries_head;
    FlCacheFrame *lru_head;
    FlCacheFrame *lru_tail;
} FlSharedCache;

static fl_mutex_t g_caches_lock;
static int g_caches_init = 0;
static FlSharedCache g_caches[FL_MAX_CACHES];
static uint32_t g_cache_next_gen = 1;

static uint32_t fl_str_hash(const char *s) {
    uint32_t h = 2166136261u;
    while (*s) {
        h ^= (uint8_t)*s++;
        h *= 16777619u;
    }
    return h;
}

#if !defined(_WIN32)
static pthread_once_t g_caches_once = PTHREAD_ONCE_INIT;
static void fl_init_caches_once(void) {
    fl_mutex_init(&g_caches_lock);
    for (int i = 0; i < FL_MAX_CACHES; ++i) {
        fl_mutex_init(&g_caches[i].mu);
    }
    g_caches_init = 1;
}
#endif

static void fl_ensure_caches(void) {
#if !defined(_WIN32)
    pthread_once(&g_caches_once, fl_init_caches_once);
#else
    if (g_caches_init) return;
    g_caches_init = 1;
    fl_mutex_init(&g_caches_lock);
    for (int i = 0; i < FL_MAX_CACHES; ++i) {
        fl_mutex_init(&g_caches[i].mu);
    }
#endif
}

static FlSharedCache *fl_cache_lookup_locked_slot(uint64_t id) {
    if (id == 0 || !g_caches_init) return NULL;
    const uint32_t idx = (uint32_t)(id & 0xFFFFu);
    const uint32_t gen = (uint32_t)(id >> 16);
    if (idx == 0 || idx > FL_MAX_CACHES) return NULL;
    FlSharedCache *c = &g_caches[idx - 1];
    fl_mutex_lock(&c->mu);
    if (!c->active || c->gen != gen) {
        fl_mutex_unlock(&c->mu);
        return NULL;
    }
    return c;
}

static void fl_payload_release(FlFramePayload *p) {
    if (!p) return;
#if defined(_WIN32)
    if (InterlockedDecrement((volatile LONG *)&p->refs) == 0) {
        free(p);
    }
#else
    if (__atomic_sub_fetch(&p->refs, 1, __ATOMIC_ACQ_REL) == 0) {
        free(p);
    }
#endif
}

static inline void fl_payload_retain(FlFramePayload *p) {
    if (!p) return;
#if defined(_WIN32)
    InterlockedIncrement((volatile LONG *)&p->refs);
#else
    __atomic_add_fetch(&p->refs, 1, __ATOMIC_RELAXED);
#endif
}

static inline uint8_t *fl_payload_bytes(FlFramePayload *p) {
    return (uint8_t *)(p + 1);
}

static void fl_lru_unlink(FlSharedCache *c, FlCacheFrame *f) {
    if (f->lru_prev) {
        f->lru_prev->lru_next = f->lru_next;
    } else if (c->lru_head == f) {
        c->lru_head = f->lru_next;
    }
    if (f->lru_next) {
        f->lru_next->lru_prev = f->lru_prev;
    } else if (c->lru_tail == f) {
        c->lru_tail = f->lru_prev;
    }
    f->lru_prev = NULL;
    f->lru_next = NULL;
}

static void fl_lru_link_tail(FlSharedCache *c, FlCacheFrame *f) {
    f->lru_prev = c->lru_tail;
    f->lru_next = NULL;
    if (c->lru_tail) {
        c->lru_tail->lru_next = f;
    } else {
        c->lru_head = f;
    }
    c->lru_tail = f;
}

static void fl_lru_touch(FlSharedCache *c, FlCacheFrame *f) {
    const int64_t now = ++c->ram_clock;
    f->entry->last_activity_clock = now;
    if (c->lru_tail == f) return;
    fl_lru_unlink(c, f);
    fl_lru_link_tail(c, f);
}

static FlCacheEntry *fl_find_entry(FlSharedCache *c, const char *key,
                                   uint32_t hash) {
    FlCacheEntry *e = c->buckets[hash & (FL_ENTRY_BUCKETS - 1)];
    while (e) {
        if (e->hash == hash && strcmp(e->key, key) == 0) return e;
        e = e->bucket_next;
    }
    return NULL;
}

static void fl_remove_entry(FlSharedCache *c, FlCacheEntry *e) {
    const uint32_t b = e->hash & (FL_ENTRY_BUCKETS - 1);
    FlCacheEntry **pp = &c->buckets[b];
    while (*pp) {
        if (*pp == e) {
            *pp = e->bucket_next;
            break;
        }
        pp = &(*pp)->bucket_next;
    }
    if (e->list_prev) {
        e->list_prev->list_next = e->list_next;
    } else {
        c->entries_head = e->list_next;
    }
    if (e->list_next) {
        e->list_next->list_prev = e->list_prev;
    }
    c->entry_count--;
    free(e->slots);
    free(e->key);
    free(e);
}

static int fl_would_exceed_ram(int64_t max_ram, int32_t total,
                               int32_t cached, int64_t entry_bytes) {
    if (total > 0 && cached >= 1 && cached < total) {
        const int64_t est = (entry_bytes * (int64_t)total) / (int64_t)cached;
        const int64_t thresh = cached == 1 ? (max_ram * 5) / 4 : max_ram;
        return est > thresh;
    }
    return 0;
}

static void fl_update_oversized(FlSharedCache *c, FlCacheEntry *e) {
    e->oversized = fl_would_exceed_ram(
        c->max_ram_bytes, e->total_frames, e->cached_count, e->ram_bytes);
}

static void fl_remove_frame(FlSharedCache *c, FlCacheFrame *f) {
    FlCacheEntry *e = f->entry;
    fl_lru_unlink(c, f);
    if (f->frame_index >= 0 && f->frame_index < e->slots_cap) {
        if (e->slots[f->frame_index] == f) {
            e->slots[f->frame_index] = NULL;
        }
    }
    const int64_t blen = (int64_t)f->payload->byte_len;
    c->ram_bytes -= blen;
    e->ram_bytes = e->ram_bytes > blen ? e->ram_bytes - blen : 0;
    e->cached_count--;
    fl_payload_release(f->payload);
    free(f);
    if (e->cached_count <= 0) {
        fl_remove_entry(c, e);
    } else {
        fl_update_oversized(c, e);
    }
}

static FlCacheFrame *fl_entry_take_first(FlCacheEntry *e) {
    for (int32_t i = e->first_hint; i < e->slots_cap; ++i) {
        if (e->slots[i]) {
            e->first_hint = i;
            return e->slots[i];
        }
    }
    for (int32_t i = 0; i < e->first_hint && i < e->slots_cap; ++i) {
        if (e->slots[i]) {
            e->first_hint = i;
            return e->slots[i];
        }
    }
    return NULL;
}

static int64_t fl_entry_est_loop(const FlCacheEntry *e) {
    if (e->total_frames > 0 && e->cached_count > 0) {
        return (e->ram_bytes * (int64_t)e->total_frames) / (int64_t)e->cached_count;
    }
    return e->ram_bytes;
}

static void fl_evict_oversized_for(FlSharedCache *c, int64_t added) {
    while (c->ram_bytes + added > c->max_ram_bytes) {
        FlCacheEntry *victim = NULL;
        for (FlCacheEntry *e = c->entries_head; e; e = e->list_next) {
            if (e->oversized && e->cached_count > 0) {
                victim = e;
                break;
            }
        }
        if (!victim) break;
        FlCacheFrame *f = fl_entry_take_first(victim);
        if (!f) break;
        fl_remove_frame(c, f);
    }
}

static int fl_make_ram_room(FlSharedCache *c, int64_t added,
                            const char *protected_key, int64_t incoming_est) {
    while (c->ram_bytes + added > c->max_ram_bytes) {
        // Tier 1: Evict oversized streaming loops first.
        FlCacheEntry *over_victim = NULL;
        for (FlCacheEntry *e = c->entries_head; e; e = e->list_next) {
            if (!e->oversized || e->cached_count <= 0) continue;
            if (!protected_key || strcmp(e->key, protected_key) != 0) {
                over_victim = e;
                break;
            }
            if (!over_victim) over_victim = e;
        }
        if (over_victim) {
            FlCacheFrame *f = fl_entry_take_first(over_victim);
            if (f) {
                fl_remove_frame(c, f);
                continue;
            }
        }

        const int64_t active_window =
            c->entry_count * 12 > 16 ? (int64_t)c->entry_count * 12 : 16;

        // Tier 2: Evict cold/stale entries first, or break concurrent multi-loop
        // warmup deadlock by sacrificing the largest incomplete loop.
        FlCacheEntry *cold_victim = NULL;
        FlCacheEntry *largest_active_inc = NULL;
        int64_t largest_inc_est = -1;
        for (FlCacheEntry *e = c->entries_head; e; e = e->list_next) {
            if (e->cached_count <= 0) continue;
            if (protected_key && strcmp(e->key, protected_key) == 0) continue;
            if (c->ram_clock - e->last_activity_clock > active_window) {
                if (!cold_victim ||
                    e->last_activity_clock < cold_victim->last_activity_clock) {
                    cold_victim = e;
                }
                continue;
            }
            const int complete = e->total_frames > 0 && e->cached_count >= e->total_frames;
            if (!complete) {
                const int64_t est = fl_entry_est_loop(e);
                if (!largest_active_inc || est > largest_inc_est ||
                    (est == largest_inc_est &&
                     strcmp(e->key, largest_active_inc->key) > 0)) {
                    largest_active_inc = e;
                    largest_inc_est = est;
                }
            }
        }
        if (cold_victim) {
            FlCacheFrame *f = fl_entry_take_first(cold_victim);
            if (f) {
                fl_remove_frame(c, f);
                continue;
            }
        }
        if (largest_active_inc) {
            if (protected_key && incoming_est > 0 &&
                (incoming_est > largest_inc_est ||
                 (incoming_est == largest_inc_est &&
                  strcmp(protected_key, largest_active_inc->key) > 0))) {
                return 0;
            }
            FlCacheFrame *f = fl_entry_take_first(largest_active_inc);
            if (f) {
                fl_remove_frame(c, f);
                continue;
            }
        }

        // Tier 3: Protect concurrently-active complete loops from equal/larger
        // streaming loops (prevents Belady LRU thrashing).
        FlCacheEntry *largest_hot_complete = NULL;
        int has_other = 0;
        int all_hot_complete = 1;
        for (FlCacheEntry *e = c->entries_head; e; e = e->list_next) {
            if (e->cached_count <= 0) continue;
            if (protected_key && strcmp(e->key, protected_key) == 0) continue;
            has_other = 1;
            const int hot_complete =
                e->total_frames > 0 && e->cached_count >= e->total_frames &&
                (c->ram_clock - e->last_activity_clock) <= active_window;
            if (hot_complete) {
                if (!largest_hot_complete ||
                    e->ram_bytes > largest_hot_complete->ram_bytes) {
                    largest_hot_complete = e;
                }
            } else {
                all_hot_complete = 0;
            }
        }
        if (protected_key && has_other && all_hot_complete && largest_hot_complete) {
            if (incoming_est > 0 &&
                incoming_est * 10 < largest_hot_complete->ram_bytes * 9) {
                FlCacheFrame *f = fl_entry_take_first(largest_hot_complete);
                if (f) {
                    fl_remove_frame(c, f);
                    continue;
                }
            }
            return 0;
        }

        if (!c->lru_head) break;
        fl_remove_frame(c, c->lru_head);
    }
    return c->ram_bytes + added <= c->max_ram_bytes;
}

static FlCacheEntry *fl_get_or_create_entry(FlSharedCache *c, const char *key,
                                            uint32_t hash, int32_t total_frames,
                                            int32_t frame_idx) {
    FlCacheEntry *e = fl_find_entry(c, key, hash);
    if (!e) {
        int32_t cap = total_frames > frame_idx + 1 ? total_frames : frame_idx + 1;
        if (cap < 1) cap = 1;
        e = (FlCacheEntry *)calloc(1, sizeof(FlCacheEntry));
        if (!e) return NULL;
        const size_t klen = strlen(key);
        e->key = (char *)malloc(klen + 1);
        e->slots = (FlCacheFrame **)calloc((size_t)cap, sizeof(FlCacheFrame *));
        if (!e->key || !e->slots) {
            free(e->key);
            free(e->slots);
            free(e);
            return NULL;
        }
        memcpy(e->key, key, klen + 1);
        e->hash = hash;
        e->total_frames = total_frames;
        e->slots_cap = cap;
        const uint32_t b = hash & (FL_ENTRY_BUCKETS - 1);
        e->bucket_next = c->buckets[b];
        c->buckets[b] = e;
        e->list_next = c->entries_head;
        if (c->entries_head) c->entries_head->list_prev = e;
        c->entries_head = e;
        c->entry_count++;
        return e;
    }
    if (total_frames > 0) e->total_frames = total_frames;
    if (frame_idx >= e->slots_cap) {
        int32_t next_cap = e->slots_cap * 2;
        if (next_cap <= frame_idx) next_cap = frame_idx + 1;
        FlCacheFrame **grown = (FlCacheFrame **)realloc(
            e->slots, (size_t)next_cap * sizeof(FlCacheFrame *));
        if (!grown) return NULL;
        memset(grown + e->slots_cap, 0,
               (size_t)(next_cap - e->slots_cap) * sizeof(FlCacheFrame *));
        e->slots = grown;
        e->slots_cap = next_cap;
    }
    return e;
}

FL_EXPORT uint64_t fastlottie_shared_cache_create(int64_t max_ram_bytes) {
    fl_ensure_caches();
    fl_mutex_lock(&g_caches_lock);
    int found = -1;
    for (int i = 0; i < FL_MAX_CACHES; ++i) {
        if (!g_caches[i].active) {
            found = i;
            break;
        }
    }
    if (found < 0) {
        fl_mutex_unlock(&g_caches_lock);
        return 0;
    }
    FlSharedCache *c = &g_caches[found];
    fl_mutex_lock(&c->mu);
    uint32_t gen = g_cache_next_gen++;
    if (gen == 0) gen = g_cache_next_gen++;
    c->gen = gen;
    c->active = 1;
    c->max_ram_bytes = max_ram_bytes > 0 ? max_ram_bytes : 0;
    c->ram_bytes = 0;
    c->ram_clock = 0;
    c->entry_count = 0;
    memset(c->buckets, 0, sizeof(c->buckets));
    c->entries_head = NULL;
    c->lru_head = NULL;
    c->lru_tail = NULL;
    fl_mutex_unlock(&c->mu);
    fl_mutex_unlock(&g_caches_lock);
    return ((uint64_t)gen << 16) | (uint64_t)(found + 1);
}

static void fl_cache_clear_locked(FlSharedCache *c) {
    while (c->entries_head) {
        FlCacheEntry *e = c->entries_head;
        for (int32_t i = 0; i < e->slots_cap; ++i) {
            FlCacheFrame *f = e->slots[i];
            if (f) {
                fl_payload_release(f->payload);
                free(f);
            }
        }
        c->entries_head = e->list_next;
        free(e->slots);
        free(e->key);
        free(e);
    }
    memset(c->buckets, 0, sizeof(c->buckets));
    c->lru_head = NULL;
    c->lru_tail = NULL;
    c->ram_bytes = 0;
    c->entry_count = 0;
}

FL_EXPORT void fastlottie_shared_cache_clear(uint64_t cache_id) {
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return;
    fl_cache_clear_locked(c);
    fl_mutex_unlock(&c->mu);
}

FL_EXPORT void fastlottie_shared_cache_destroy(uint64_t cache_id) {
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return;
    fl_cache_clear_locked(c);
    c->active = 0;
    fl_mutex_unlock(&c->mu);
}

FL_EXPORT void fastlottie_shared_cache_set_budget(uint64_t cache_id,
                                                  int64_t max_ram_bytes) {
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return;
    c->max_ram_bytes = max_ram_bytes > 0 ? max_ram_bytes : 0;
    for (FlCacheEntry *e = c->entries_head; e; e = e->list_next) {
        fl_update_oversized(c, e);
    }
    fl_make_ram_room(c, 0, NULL, 0);
    fl_mutex_unlock(&c->mu);
}

FL_EXPORT void fastlottie_shared_cache_evict_entry(uint64_t cache_id,
                                                   const char *entry_key) {
    if (!entry_key) return;
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return;
    const uint32_t hash = fl_str_hash(entry_key);
    FlCacheEntry *e = fl_find_entry(c, entry_key, hash);
    if (e) {
        for (int32_t i = 0; i < e->slots_cap; ++i) {
            FlCacheFrame *f = e->slots[i];
            if (f) {
                fl_lru_unlink(c, f);
                c->ram_bytes -= (int64_t)f->payload->byte_len;
                fl_payload_release(f->payload);
                free(f);
            }
        }
        fl_remove_entry(c, e);
    }
    fl_mutex_unlock(&c->mu);
}

FL_EXPORT int64_t fastlottie_shared_cache_ram_bytes(uint64_t cache_id) {
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return 0;
    const int64_t res = c->ram_bytes;
    fl_mutex_unlock(&c->mu);
    return res;
}

FL_EXPORT int32_t fastlottie_shared_cache_has_all_frames(
    uint64_t cache_id, const char *entry_key, int32_t total_frames) {
    if (!entry_key || total_frames <= 0) return 0;
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return 0;
    FlCacheEntry *e = fl_find_entry(c, entry_key, fl_str_hash(entry_key));
    const int32_t ok = (e && e->cached_count >= total_frames) ? 1 : 0;
    fl_mutex_unlock(&c->mu);
    return ok;
}

// Compresses src_bgra (width x height) into FLQ/RLE32/RAW/EMPTY directly in C
// and stores into the shared native cache. Writes [minX, minY, maxX, maxY,
// fpHi, fpLo] to out_meta6 if non-null. Returns 1 if stored, 0 if skipped.
FL_EXPORT int32_t fastlottie_shared_cache_store_from_u32(
    uint64_t cache_id, const char *entry_key,
    int32_t frame_idx, int32_t total_frames,
    const uint32_t *src_bgra, int32_t width, int32_t height,
    int32_t compute_fp, uint32_t *out_meta6) {
    if (!entry_key || !src_bgra || width <= 0 || height <= 0 || frame_idx < 0) {
        return 0;
    }

    int32_t bounds[4] = {0, 0, 0, 0};
    const int32_t has_px =
        fastlottie_find_nonzero_bbox(src_bgra, 0, width, height, bounds);

    FlFramePayload *payload = NULL;
    if (!has_px) {
        payload = (FlFramePayload *)malloc(sizeof(FlFramePayload));
        if (!payload) return 0;
        payload->refs = 1;
        payload->byte_len = 0;
        payload->min_x = 0;
        payload->min_y = 0;
        payload->max_x = -1;
        payload->max_y = -1;
        payload->fp_hi = 0;
        payload->fp_lo = 0;
        payload->codec = FL_CODEC_EMPTY;
    } else {
        const int32_t min_x = bounds[0];
        const int32_t min_y = bounds[1];
        const int32_t max_x = bounds[2];
        const int32_t max_y = bounds[3];
        const int32_t crop_w = max_x - min_x + 1;
        const int32_t crop_h = max_y - min_y + 1;
        const int32_t crop_px = crop_w * crop_h;
        const int32_t raw_bytes = crop_px * 4;

        uint8_t *tmp = (uint8_t *)malloc((size_t)raw_bytes);
        if (!tmp) return 0;
        uint32_t meta3[3] = {0, 0, 0};
        const int32_t flq_len = fastlottie_flq_encode_cropped(
            src_bgra, 0, width, width, height,
            min_x, min_y, crop_w, crop_h,
            tmp, raw_bytes, compute_fp, meta3);
        if (flq_len > 0 && flq_len < raw_bytes) {
            payload = (FlFramePayload *)malloc(
                sizeof(FlFramePayload) + (size_t)flq_len);
            if (payload) {
                payload->refs = 1;
                payload->byte_len = flq_len;
                payload->min_x = min_x;
                payload->min_y = min_y;
                payload->max_x = max_x;
                payload->max_y = max_y;
                payload->fp_hi = meta3[1];
                payload->fp_lo = meta3[2];
                payload->codec = FL_CODEC_FLQ;
                memcpy(fl_payload_bytes(payload), tmp, (size_t)flq_len);
            }
        } else {
            // Fallback to RLE32 or raw cropped u32.
            const int32_t rle_words = fastlottie_rle32_encode_cropped(
                src_bgra, 0, width, width, height,
                min_x, min_y, crop_w, crop_h,
                (uint32_t *)tmp, crop_px, compute_fp, meta3);
            if (rle_words > 0 && rle_words * 4 < raw_bytes) {
                const int32_t rle_bytes = rle_words * 4;
                payload = (FlFramePayload *)malloc(
                    sizeof(FlFramePayload) + (size_t)rle_bytes);
                if (payload) {
                    payload->refs = 1;
                    payload->byte_len = rle_bytes;
                    payload->min_x = min_x;
                    payload->min_y = min_y;
                    payload->max_x = max_x;
                    payload->max_y = max_y;
                    payload->fp_hi = meta3[1];
                    payload->fp_lo = meta3[2];
                    payload->codec = FL_CODEC_RLE32;
                    memcpy(fl_payload_bytes(payload), tmp, (size_t)rle_bytes);
                }
            } else {
                uint32_t fp2[2] = {0, 0};
                if (compute_fp) {
                    fastlottie_fingerprint_cropped_u32(
                        src_bgra, 0, width, width, height,
                        min_x, min_y, crop_w, crop_h, fp2);
                }
                payload = (FlFramePayload *)malloc(
                    sizeof(FlFramePayload) + (size_t)raw_bytes);
                if (payload) {
                    payload->refs = 1;
                    payload->byte_len = raw_bytes;
                    payload->min_x = min_x;
                    payload->min_y = min_y;
                    payload->max_x = max_x;
                    payload->max_y = max_y;
                    payload->fp_hi = fp2[0];
                    payload->fp_lo = fp2[1];
                    payload->codec = FL_CODEC_RAW32;
                    uint32_t *dst_raw = (uint32_t *)fl_payload_bytes(payload);
                    for (int32_t y = 0; y < crop_h; ++y) {
                        memcpy(dst_raw + (size_t)y * (size_t)crop_w,
                               src_bgra + (size_t)(min_y + y) * (size_t)width +
                                   (size_t)min_x,
                               (size_t)crop_w * sizeof(uint32_t));
                    }
                }
            }
        }
        free(tmp);
        if (!payload) return 0;
    }

    if (out_meta6) {
        out_meta6[0] = (uint32_t)payload->min_x;
        out_meta6[1] = (uint32_t)payload->min_y;
        out_meta6[2] = (uint32_t)payload->max_x;
        out_meta6[3] = (uint32_t)payload->max_y;
        out_meta6[4] = payload->fp_hi;
        out_meta6[5] = payload->fp_lo;
    }

    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) {
        fl_payload_release(payload);
        return 0;
    }
    const int64_t blen = (int64_t)payload->byte_len;
    if (c->max_ram_bytes <= 0 || blen > c->max_ram_bytes) {
        fl_mutex_unlock(&c->mu);
        fl_payload_release(payload);
        return 0;
    }

    const uint32_t hash = fl_str_hash(entry_key);
    FlCacheEntry *e = fl_find_entry(c, entry_key, hash);
    if (e && frame_idx < e->slots_cap && e->slots[frame_idx]) {
        fl_remove_frame(c, e->slots[frame_idx]);
        e = fl_find_entry(c, entry_key, hash);
    }
    const int32_t prev_count = e ? e->cached_count : 0;
    const int64_t prev_bytes = e ? e->ram_bytes : 0;
    const int32_t known_total = (e && e->total_frames > 0) ? e->total_frames : total_frames;
    const int64_t now = ++c->ram_clock;
    const int64_t incoming_est = known_total > 0
        ? ((prev_bytes + blen) * (int64_t)known_total) / (int64_t)(prev_count + 1)
        : (prev_bytes + blen);
    const int is_over = fl_would_exceed_ram(
        c->max_ram_bytes, known_total, prev_count + 1, prev_bytes + blen);

    int admitted = 0;
    if (is_over) {
        if (e) e->oversized = 1;
        fl_evict_oversized_for(c, blen);
        admitted = (c->ram_bytes + blen <= c->max_ram_bytes);
    } else {
        if (e) e->oversized = 0;
        admitted = fl_make_ram_room(c, blen, entry_key, incoming_est);
    }
    if (!admitted) {
        fl_mutex_unlock(&c->mu);
        fl_payload_release(payload);
        return 0;
    }

    e = fl_get_or_create_entry(c, entry_key, hash, total_frames, frame_idx);
    if (!e) {
        fl_mutex_unlock(&c->mu);
        fl_payload_release(payload);
        return 0;
    }
    FlCacheFrame *f = (FlCacheFrame *)calloc(1, sizeof(FlCacheFrame));
    if (!f) {
        fl_mutex_unlock(&c->mu);
        fl_payload_release(payload);
        return 0;
    }
    f->entry = e;
    f->payload = payload;
    f->frame_index = frame_idx;
    e->slots[frame_idx] = f;
    if (frame_idx < e->first_hint) e->first_hint = frame_idx;
    e->cached_count++;
    e->ram_bytes += blen;
    e->last_activity_clock = now;
    c->ram_bytes += blen;
    fl_lru_link_tail(c, f);
    fl_update_oversized(c, e);
    fl_mutex_unlock(&c->mu);
    return 1;
}

static FlFramePayload *fl_shared_cache_acquire_payload(
    uint64_t cache_id, const char *entry_key, int32_t frame_idx) {
    if (!entry_key || frame_idx < 0) return NULL;
    FlSharedCache *c = fl_cache_lookup_locked_slot(cache_id);
    if (!c) return NULL;
    FlCacheEntry *e = fl_find_entry(c, entry_key, fl_str_hash(entry_key));
    FlFramePayload *p = NULL;
    if (e && frame_idx < e->slots_cap) {
        FlCacheFrame *f = e->slots[frame_idx];
        if (f) {
            fl_lru_touch(c, f);
            p = f->payload;
            fl_payload_retain(p);
        }
    }
    fl_mutex_unlock(&c->mu);
    return p;
}

static int32_t fl_decode_payload_to_u32(
    FlFramePayload *p, uint32_t *dst_u32, int32_t dst_base_offset,
    int32_t dst_stride, int32_t dst_x, int32_t dst_y, int32_t skip_zero_runs) {
    if (p->codec == FL_CODEC_EMPTY) return 1;
    const int32_t crop_w = p->max_x - p->min_x + 1;
    const int32_t crop_h = p->max_y - p->min_y + 1;
    if (crop_w <= 0 || crop_h <= 0) return 1;
    if (p->codec == FL_CODEC_FLQ) {
        return fastlottie_flq_decode_strided(
            fl_payload_bytes(p), p->byte_len,
            dst_u32, dst_base_offset, dst_stride,
            dst_x, dst_y, crop_w, crop_h, skip_zero_runs);
    } else if (p->codec == FL_CODEC_RLE32) {
        return fastlottie_rle32_decode_strided(
            (const uint32_t *)fl_payload_bytes(p), p->byte_len / 4,
            dst_u32, dst_base_offset, dst_stride,
            dst_x, dst_y, crop_w, crop_h);
    } else if (p->codec == FL_CODEC_RAW32) {
        const uint32_t *src = (const uint32_t *)fl_payload_bytes(p);
        uint32_t *dp = dst_u32 + (size_t)dst_base_offset +
                       (size_t)dst_y * (size_t)dst_stride + (size_t)dst_x;
        for (int32_t y = 0; y < crop_h; ++y) {
            memcpy(dp + (size_t)y * (size_t)dst_stride,
                   src + (size_t)y * (size_t)crop_w,
                   (size_t)crop_w * sizeof(uint32_t));
        }
        return 1;
    }
    return 0;
}

FL_EXPORT int32_t fastlottie_shared_cache_peek_meta(
    uint64_t cache_id, const char *entry_key, int32_t frame_idx,
    int32_t *out_meta7) {
    FlFramePayload *p = fl_shared_cache_acquire_payload(cache_id, entry_key, frame_idx);
    if (!p) return 0;
    if (out_meta7) {
        out_meta7[0] = (int32_t)p->codec;
        out_meta7[1] = p->min_x;
        out_meta7[2] = p->min_y;
        out_meta7[3] = p->max_x;
        out_meta7[4] = p->max_y;
        out_meta7[5] = (int32_t)p->fp_hi;
        out_meta7[6] = (int32_t)p->fp_lo;
    }
    fl_payload_release(p);
    return 1;
}

FL_EXPORT int32_t fastlottie_shared_cache_decode_to_u32(
    uint64_t cache_id, const char *entry_key, int32_t frame_idx,
    uint32_t *dst_u32, int32_t dst_base_offset, int32_t dst_stride,
    int32_t offset_x, int32_t offset_y, int32_t skip_zero_runs) {
    FlFramePayload *p = fl_shared_cache_acquire_payload(cache_id, entry_key, frame_idx);
    if (!p) return 0;
    const int32_t ok = fl_decode_payload_to_u32(
        p, dst_u32, dst_base_offset, dst_stride,
        p->min_x - offset_x, p->min_y - offset_y, skip_zero_runs);
    fl_payload_release(p);
    return ok;
}

// 1-call hot path: looks up (entry_key, frame_idx) in the shared C cache; on
// HIT, decodes into L2-hot scratch_u32 and blits write-only NEON RGBA straight
// to ANativeWindow. Returns 1 on HIT+PRESENT, 0 on cache MISS, -1 on error.
FL_EXPORT int32_t fastlottie_shared_cache_present_surface(
    uint64_t cache_id, const char *entry_key, int32_t frame_idx,
    uint64_t surface_handle, int32_t width, int32_t height,
    uint32_t *scratch_u32, int32_t scratch_cap_px) {
    FlFramePayload *p = fl_shared_cache_acquire_payload(cache_id, entry_key, frame_idx);
    if (!p) return 0;

    // Fast path for native-BGRA8888 CPU-cached unified-memory surfaces (iOS
    // CVPixelBuffer/IOSurface): decode compressed payload directly into the
    // locked surface with zero scratch buffer copy and zero channel swizzle.
    if (g_has_host_ops && g_host_ops.is_bgra &&
        g_host_ops.lock && g_host_ops.unlock_present) {
        const int32_t cw = p->codec == FL_CODEC_EMPTY ? 0 : (p->max_x - p->min_x + 1);
        const int32_t ch = p->codec == FL_CODEC_EMPTY ? 0 : (p->max_y - p->min_y + 1);
        if (p->codec == FL_CODEC_EMPTY ||
            (cw > 0 && ch > 0 && p->min_x >= 0 && p->min_y >= 0)) {
            FlSurfaceSlot *slot = fl_surface_acquire(surface_handle);
            if (!slot) {
                fl_payload_release(p);
                return -1;
            }
            int32_t handled = 0;
            int32_t ok = -1;
            fl_mutex_lock(&slot->op_lock);
            if (!slot->closed && slot->win) {
                uint32_t *dst = NULL;
                int32_t bw = 0, bh = 0, stride = 0;
                if (p->codec == FL_CODEC_EMPTY ||
                    (p->min_x + cw <= slot->width && p->min_y + ch <= slot->height)) {
                    if (g_host_ops.lock(slot->win, &dst, &bw, &bh, &stride) > 0 && dst) {
                        if (p->codec == FL_CODEC_EMPTY) {
                            fl_zero_rect_rows(dst, stride, bw, bh);
                            g_host_ops.unlock_present(slot->win);
                            handled = 1;
                            ok = 1;
                        } else if (p->min_x + cw <= bw && p->min_y + ch <= bh) {
                            if (p->codec == FL_CODEC_FLQ) {
                                fl_zero_rect_rows(dst, stride, bw, bh);
                                ok = fastlottie_flq_decode_strided(
                                    fl_payload_bytes(p), p->byte_len,
                                    dst, 0, stride, p->min_x, p->min_y, cw, ch, 1) > 0 ? 1 : -1;
                            } else {
                                const int32_t x0 = p->min_x;
                                const int32_t x1 = p->min_x + cw;
                                const int32_t y0 = p->min_y;
                                const int32_t y1 = p->min_y + ch;
                                for (int32_t y = 0; y < y0; ++y) {
                                    memset(dst + (size_t)y * (size_t)stride, 0,
                                           (size_t)bw * sizeof(uint32_t));
                                }
                                for (int32_t y = y0; y < y1; ++y) {
                                    uint32_t *drow = dst + (size_t)y * (size_t)stride;
                                    if (x0 > 0) {
                                        memset(drow, 0, (size_t)x0 * sizeof(uint32_t));
                                    }
                                    if (x1 < bw) {
                                        memset(drow + x1, 0,
                                               (size_t)(bw - x1) * sizeof(uint32_t));
                                    }
                                }
                                for (int32_t y = y1; y < bh; ++y) {
                                    memset(dst + (size_t)y * (size_t)stride, 0,
                                           (size_t)bw * sizeof(uint32_t));
                                }
                                ok = fl_decode_payload_to_u32(
                                    p, dst, 0, stride, p->min_x, p->min_y, 0) > 0 ? 1 : -1;
                            }
                            g_host_ops.unlock_present(slot->win);
                            handled = 1;
                        } else {
                            // Dimension mismatch; unlock without presenting dirty data.
                            fl_zero_rect_rows(dst, stride, bw, bh);
                            g_host_ops.unlock_present(slot->win);
                        }
                    } else {
                        handled = 1;
                        ok = -1;
                    }
                }
            }
            fl_mutex_unlock(&slot->op_lock);
            fl_surface_release_ref(slot);
            if (handled) {
                fl_payload_release(p);
                return ok;
            }
        }
    }

    if (p->codec == FL_CODEC_EMPTY) {
        const int32_t res = fl_surface_present_cropped_u32(
            surface_handle, NULL, width, height, 0, 0, 0, 0);
        fl_payload_release(p);
        return res > 0 ? 1 : -1;
    }
    const int32_t crop_w = p->max_x - p->min_x + 1;
    const int32_t crop_h = p->max_y - p->min_y + 1;
    const int32_t crop_px = crop_w * crop_h;
    uint32_t *buf = scratch_u32;
    uint32_t *heap_buf = NULL;
    if (!buf || scratch_cap_px < crop_px) {
        heap_buf = (uint32_t *)malloc((size_t)crop_px * sizeof(uint32_t));
        if (!heap_buf) {
            fl_payload_release(p);
            return -1;
        }
        buf = heap_buf;
    }
    int32_t ok = 0;
    if (p->codec == FL_CODEC_RAW32) {
        ok = fl_surface_present_cropped_u32(
            surface_handle, (const uint32_t *)fl_payload_bytes(p),
            width, height, p->min_x, p->min_y, crop_w, crop_h);
    } else {
        // Pre-zero only when FLQ skips zero runs.
        if (p->codec == FL_CODEC_FLQ) {
            memset(buf, 0, (size_t)crop_px * sizeof(uint32_t));
        }
        if (fl_decode_payload_to_u32(p, buf, 0, crop_w, 0, 0,
                                     p->codec == FL_CODEC_FLQ ? 1 : 0)) {
            ok = fl_surface_present_cropped_u32(
                surface_handle, buf, width, height,
                p->min_x, p->min_y, crop_w, crop_h);
        }
    }
    if (heap_buf) free(heap_buf);
    fl_payload_release(p);
    return ok > 0 ? 1 : -1;
}
