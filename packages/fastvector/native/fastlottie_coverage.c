// Fixed-point coverage using directly indexed cells and sparse row bitsets.
#if defined(__clang__)
#pragma STDC FP_CONTRACT OFF
#elif defined(__GNUC__)
#pragma GCC optimize ("fp-contract=off")
#elif defined(_MSC_VER)
#pragma fp_contract(off)
#endif
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#if !defined(__wasm__) && !defined(_WIN32)
#include <time.h>
#endif

#if defined(__GNUC__) || defined(__clang__)
#define FL_UNLIKELY(x) __builtin_expect(!!(x), 0)
#define FL_LIKELY(x) __builtin_expect(!!(x), 1)
#else
#define FL_UNLIKELY(x) (x)
#define FL_LIKELY(x) (x)
#endif

enum {
  FL_PROF_FLAGS = 0,
  FL_PROF_EDGE_NS = 1,
  FL_PROF_SWEEP_NS = 2,
  FL_PROF_CALLS_XFORM_SOLID = 3,
  FL_PROF_CALLS_BEZIER_SOLID = 4,
  FL_PROF_CALLS_SOLID_BORROWED = 5,
  FL_PROF_CALLS_SOLID_UNBOUNDED = 6,
  FL_PROF_CALLS_SPANS_BORROWED = 7,
  FL_PROF_CALLS_SPANS_UNBOUNDED = 8,
  FL_PROF_BBOX_CELLS = 9,
  FL_PROF_TOUCHED_ROWS = 10,
  FL_PROF_TOUCHED_CELLS = 11,
  FL_PROF_OPAQUE_SWEEP_CALLS = 12,
  FL_PROF_TRANSLUCENT_SWEEP_CALLS = 13,
  FL_PROF_INTERIOR_PIXELS = 14,
  FL_PROF_INTERIOR_RUNS = 15,
  FL_PROF_TILES_4X4_EDGE = 16,
  FL_PROF_TILES_4X4_SOLID = 17,
  FL_PROF_SPANS_EMITTED = 18,
  FL_PROF_COUNT = 20
};

static inline int64_t fl_now_ns(void) {
#if defined(__APPLE__) && !defined(__wasm__)
  return (int64_t)clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
#elif !defined(__wasm__) && !defined(_WIN32) && defined(CLOCK_MONOTONIC)
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
#else
  return 0;
#endif
}

static inline int fl_isfinite(double v) { return !(v != v) && (v * 0.0 == 0.0); }
static inline double fl_fabs(double v) { return v < 0.0 ? -v : v; }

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

#if defined(_MSC_VER) && !defined(__clang__)
#include <intrin.h>
static int fl_ctz(uint64_t v) {
  unsigned long i;
  _BitScanForward64(&i, v);
  return (int)i;
}
#else
static int fl_ctz(uint64_t v) { return __builtin_ctzll(v); }
#endif

typedef struct {
  int32_t cover, area;
} FLCell;
typedef struct {
  FLCell *cells;
  uint64_t *used;
  size_t cell_cap, used_cap;
  int x0, y0, x1, y1, w, words, ymin, ymax;
  int used_dirty;
  int32_t *out;
  int cap, n, minx, miny, maxx, maxy;
  int64_t *prof;
  int32_t *xform_vx;
  int32_t *xform_vy;
  int32_t xform_cap;
} FLDense;

static inline int fl_dense_ensure_xform(FLDense *r, int32_t need) {
  if (need <= r->xform_cap) return 1;
  int32_t ncap = r->xform_cap ? r->xform_cap : 256;
  while (ncap < need) ncap <<= 1;
  int32_t *nx = (int32_t *)realloc(r->xform_vx, (size_t)ncap * sizeof(int32_t));
  if (!nx) return 0;
  r->xform_vx = nx;
  int32_t *ny = (int32_t *)realloc(r->xform_vy, (size_t)ncap * sizeof(int32_t));
  if (!ny) return 0;
  r->xform_vy = ny;
  r->xform_cap = ncap;
  return 1;
}

FL_EXPORT void fl_dense_set_profile(void *s, int64_t *counters) {
  FLDense *r = s;
  if (r) r->prof = counters;
}

static const uint32_t fl_rcp512[512] = {
  0u, 2147483648u, 1073741824u, 715827883u, 536870912u, 429496730u, 357913942u, 306783379u,
  268435456u, 238609295u, 214748365u, 195225787u, 178956971u, 165191050u, 153391690u, 143165577u,
  134217728u, 126322568u, 119304648u, 113025456u, 107374183u, 102261127u, 97612894u, 93368855u,
  89478486u, 85899346u, 82595525u, 79536432u, 76695845u, 74051161u, 71582789u, 69273667u,
  67108864u, 65075263u, 63161284u, 61356676u, 59652324u, 58040099u, 56512728u, 55063684u,
  53687092u, 52377650u, 51130564u, 49941481u, 48806447u, 47721859u, 46684428u, 45691142u,
  44739243u, 43826197u, 42949673u, 42107523u, 41297763u, 40518560u, 39768216u, 39045158u,
  38347923u, 37675152u, 37025581u, 36398028u, 35791395u, 35204650u, 34636834u, 34087043u,
  33554432u, 33038210u, 32537632u, 32051995u, 31580642u, 31122952u, 30678338u, 30246249u,
  29826162u, 29417585u, 29020050u, 28633116u, 28256364u, 27889399u, 27531842u, 27183338u,
  26843546u, 26512144u, 26188825u, 25873297u, 25565282u, 25264514u, 24970741u, 24683721u,
  24403224u, 24129030u, 23860930u, 23598722u, 23342214u, 23091223u, 22845571u, 22605092u,
  22369622u, 22139007u, 21913099u, 21691755u, 21474837u, 21262215u, 21053762u, 20849356u,
  20648882u, 20452226u, 20259280u, 20069941u, 19884108u, 19701685u, 19522579u, 19346700u,
  19173962u, 19004281u, 18837576u, 18673771u, 18512791u, 18354562u, 18199014u, 18046082u,
  17895698u, 17747799u, 17602325u, 17459217u, 17318417u, 17179870u, 17043522u, 16909321u,
  16777216u, 16647161u, 16519105u, 16393005u, 16268816u, 16146494u, 16025998u, 15907287u,
  15790321u, 15675064u, 15561476u, 15449523u, 15339169u, 15230381u, 15123125u, 15017369u,
  14913081u, 14810233u, 14708793u, 14608733u, 14510025u, 14412642u, 14316558u, 14221747u,
  14128182u, 14035841u, 13944700u, 13854734u, 13765921u, 13678240u, 13591669u, 13506187u,
  13421773u, 13338408u, 13256072u, 13174747u, 13094413u, 13015053u, 12936649u, 12859184u,
  12782641u, 12707004u, 12632257u, 12558384u, 12485371u, 12413201u, 12341861u, 12271336u,
  12201612u, 12132676u, 12064515u, 11997116u, 11930465u, 11864551u, 11799361u, 11734884u,
  11671107u, 11608020u, 11545612u, 11483870u, 11422786u, 11362348u, 11302546u, 11243370u,
  11184811u, 11126859u, 11069504u, 11012737u, 10956550u, 10900933u, 10845878u, 10791376u,
  10737419u, 10683999u, 10631108u, 10578738u, 10526881u, 10475530u, 10424678u, 10374318u,
  10324441u, 10275042u, 10226113u, 10177648u, 10129640u, 10082083u, 10034971u, 9988297u,
  9942054u, 9896239u, 9850843u, 9805862u, 9761290u, 9717121u, 9673350u, 9629972u,
  9586981u, 9544372u, 9502141u, 9460281u, 9418788u, 9377658u, 9336886u, 9296467u,
  9256396u, 9216669u, 9177281u, 9138229u, 9099507u, 9061113u, 9023041u, 8985288u,
  8947849u, 8910721u, 8873900u, 8837382u, 8801163u, 8765240u, 8729609u, 8694266u,
  8659209u, 8624433u, 8589935u, 8555712u, 8521761u, 8488078u, 8454661u, 8421505u,
  8388608u, 8355968u, 8323581u, 8291443u, 8259553u, 8227907u, 8196503u, 8165338u,
  8134408u, 8103712u, 8073247u, 8043010u, 8012999u, 7983211u, 7953644u, 7924294u,
  7895161u, 7866241u, 7837532u, 7809032u, 7780738u, 7752649u, 7724762u, 7697075u,
  7669585u, 7642291u, 7615191u, 7588282u, 7561563u, 7535031u, 7508685u, 7482522u,
  7456541u, 7430740u, 7405117u, 7379669u, 7354397u, 7329296u, 7304367u, 7279606u,
  7255013u, 7230585u, 7206321u, 7182220u, 7158279u, 7134498u, 7110874u, 7087405u,
  7064091u, 7040930u, 7017921u, 6995061u, 6972350u, 6949786u, 6927367u, 6905093u,
  6882961u, 6860971u, 6839120u, 6817409u, 6795835u, 6774397u, 6753094u, 6731924u,
  6710887u, 6689981u, 6669204u, 6648557u, 6628036u, 6607642u, 6587374u, 6567229u,
  6547207u, 6527306u, 6507527u, 6487867u, 6468325u, 6448900u, 6429592u, 6410399u,
  6391321u, 6372356u, 6353502u, 6334761u, 6316129u, 6297607u, 6279192u, 6260886u,
  6242686u, 6224591u, 6206601u, 6188714u, 6170931u, 6153249u, 6135668u, 6118188u,
  6100806u, 6083524u, 6066338u, 6049250u, 6032258u, 6015361u, 5998558u, 5981849u,
  5965233u, 5948709u, 5932276u, 5915933u, 5899681u, 5883517u, 5867442u, 5851455u,
  5835554u, 5819739u, 5804010u, 5788366u, 5772806u, 5757329u, 5741935u, 5726624u,
  5711393u, 5696244u, 5681174u, 5666184u, 5651273u, 5636441u, 5621685u, 5607007u,
  5592406u, 5577880u, 5563430u, 5549054u, 5534752u, 5520524u, 5506369u, 5492286u,
  5478275u, 5464335u, 5450467u, 5436668u, 5422939u, 5409279u, 5395688u, 5382165u,
  5368710u, 5355321u, 5342000u, 5328744u, 5315554u, 5302429u, 5289369u, 5276373u,
  5263441u, 5250572u, 5237765u, 5225022u, 5212339u, 5199719u, 5187159u, 5174660u,
  5162221u, 5149841u, 5137521u, 5125260u, 5113057u, 5100912u, 5088824u, 5076794u,
  5064820u, 5052903u, 5041042u, 5029236u, 5017486u, 5005790u, 4994149u, 4982561u,
  4971027u, 4959547u, 4948120u, 4936745u, 4925422u, 4914151u, 4902931u, 4891763u,
  4880645u, 4869578u, 4858561u, 4847593u, 4836675u, 4825806u, 4814986u, 4804214u,
  4793491u, 4782815u, 4772186u, 4761605u, 4751071u, 4740583u, 4730141u, 4719745u,
  4709394u, 4699089u, 4688829u, 4678614u, 4668443u, 4658316u, 4648234u, 4638194u,
  4628198u, 4618245u, 4608335u, 4598467u, 4588641u, 4578857u, 4569115u, 4559414u,
  4549754u, 4540135u, 4530557u, 4521019u, 4511521u, 4502063u, 4492644u, 4483265u,
  4473925u, 4464623u, 4455361u, 4446136u, 4436950u, 4427802u, 4418691u, 4409618u,
  4400582u, 4391583u, 4382620u, 4373694u, 4364805u, 4355951u, 4347133u, 4338351u,
  4329605u, 4320893u, 4312217u, 4303575u, 4294968u, 4286395u, 4277856u, 4269352u,
  4260881u, 4252443u, 4244039u, 4235668u, 4227331u, 4219025u, 4210753u, 4202513u,
};

// 100% bit-exact signed truncation toward zero for |num| <= 65536, 1 <= d <= 511.
static inline int fl_div_rcp512(int num, int d) {
  const uint32_t rcp = fl_rcp512[d];
  if (num >= 0) return (int)(((uint64_t)(uint32_t)num * rcp) >> 31);
  return -(int)(((uint64_t)(uint32_t)(-num) * rcp) >> 31);
}

FL_EXPORT void *fl_dense_new(void) {
  return calloc(1, sizeof(FLDense));
}
FL_EXPORT void fl_dense_free(void *s) {
  FLDense *r = s;
  if (r) {
    free(r->cells);
    free(r->used);
    free(r->xform_vx);
    free(r->xform_vy);
    free(r);
  }
}

// Release a cell plane that outgrew a 256x256 clip. The next raster reallocates.
FL_EXPORT void fl_dense_trim(void *s, int32_t max_cells) {
  FLDense *r = s;
  if (!r)
    return;
  if (r->used_dirty && r->ymax >= r->ymin && r->used && r->cells) {
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      const size_t j = (size_t)(cy - r->y0);
      uint64_t *mask = r->used + j * r->words;
      FLCell *row = r->cells + j * r->w;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        const int base = w * 64;
        while (word) {
          const int ix = base + fl_ctz(word);
          word &= word - 1;
          row[ix].cover = 0;
          row[ix].area = 0;
        }
      }
    }
    r->used_dirty = 0;
    r->ymin = 1;
    r->ymax = 0;
  }
  if ((int64_t)r->cell_cap > max_cells) {
    free(r->cells);
    r->cells = NULL;
    r->cell_cap = 0;
  }
  size_t max_used = max_cells > 0 ? ((size_t)max_cells + 63) / 64 : 0;
  if (r->used_cap > max_used) {
    free(r->used);
    r->used = NULL;
    r->used_cap = 0;
    r->used_dirty = 0;
  }
}

static inline void fl_mark_unchecked(uint64_t *row_used, FLCell *row_cells,
                                     int i, int f12, int d) {
  if (!d) return;
  row_used[i >> 6] |= UINT64_C(1) << (i & 63);
  FLCell *const cell = row_cells + i;
  cell->cover = (int32_t)((uint32_t)cell->cover + d);
  cell->area = (int32_t)((uint32_t)cell->area + f12 * d);
}

static inline void fl_touch_y(FLDense *r, int ey) {
  if (ey < r->ymin)
    r->ymin = ey;
  if (ey > r->ymax)
    r->ymax = ey;
}

// Walk long edges with an exact quotient/remainder step. The boundary is
// always between the edge's endpoints, so the sign of the quotient is fixed.
// This is the same truncation as (boundary - start) * dx / dy at each row.
typedef struct {
  int q, step_q;
  uint32_t r, step_r, divisor;
} FLStep;

static inline FLStep fl_step(uint64_t first, uint64_t step, uint32_t divisor) {
  return (FLStep){(int)(first / divisor), (int)(step / divisor),
                  (uint32_t)(first % divisor), (uint32_t)(step % divisor),
                  divisor};
}

static inline FLStep fl_step32(uint32_t first, uint32_t step, uint32_t divisor) {
  if (divisor < 512u && first <= 65536u && step <= 65536u) {
    const uint32_t rcp = fl_rcp512[divisor];
    const uint32_t q0 = (uint32_t)(((uint64_t)first * rcp) >> 31);
    const uint32_t q1 = (uint32_t)(((uint64_t)step * rcp) >> 31);
    return (FLStep){(int)q0, (int)q1, first - q0 * divisor, step - q1 * divisor, divisor};
  }
  return (FLStep){(int)(first / divisor), (int)(step / divisor),
                  first % divisor, step % divisor, divisor};
}

static inline void fl_advance(FLStep *s) {
  s->q += s->step_q;
  s->r += s->step_r;
  if (s->r >= s->divisor) {
    s->r -= s->divisor;
    ++s->q;
  }
}

// Multi-column scanline segment (ex1 != ex2) on pre-resolved row pointers.
static void fl_row_wide_ptr(FLDense *r, uint64_t *row_used, FLCell *row_cells,
                            int x1, int y1, int x2, int y2,
                            int ex1, int ex2, int delta) {
  const int dx = x2 - x1;
  int fx = x1 - ex1 * 256, fy = y1;

  if (x2 > x1) {
    if (ex1 >= r->x1) return;
    if (ex1 < r->x0) {
      if (ex2 < r->x0) {
        fl_mark_unchecked(row_used, row_cells, 0, 0, delta);
        return;
      }
      const int cross = y1 + (int)(((int64_t)r->x0 * 256 - x1) * delta / dx);
      fl_mark_unchecked(row_used, row_cells, 0, 0, cross - fy);
      fy = cross;
      ex1 = r->x0;
      fx = 0;
    }
    const int limit = ex2 < r->x1 ? ex2 : r->x1;
    const int span = limit - ex1;
    if (span >= 3) {
      const uint32_t mag_d = delta < 0 ? (uint32_t)(-delta) : (uint32_t)delta;
      const int sign_d = delta < 0 ? -1 : 1;
      const uint32_t first_dx = (uint32_t)((int64_t)(ex1 + 1) * 256 - x1);
      FLStep step = (first_dx <= 0xFFFFFFu)
          ? fl_step32(first_dx * mag_d, 256u * mag_d, (uint32_t)dx)
          : fl_step((uint64_t)first_dx * mag_d, (uint64_t)256 * mag_d, (uint32_t)dx);
      int idx = ex1 - r->x0;
      {
        const int ny = y1 + sign_d * step.q;
        fl_mark_unchecked(row_used, row_cells, idx++, fx + 256, ny - fy);
        fl_advance(&step);
        fy = ny;
        ++ex1;
      }
      while (ex1 < limit) {
        const int ny = y1 + sign_d * step.q;
        const int d = ny - fy;
        if (d) {
          row_used[idx >> 6] |= UINT64_C(1) << (idx & 63);
          FLCell *const cell = row_cells + idx;
          cell->cover = (int32_t)((uint32_t)cell->cover + d);
          cell->area = (int32_t)((uint32_t)cell->area + ((uint32_t)d << 8));
        }
        fl_advance(&step);
        fy = ny;
        ++idx;
        ++ex1;
      }
      fx = 0;
    } else if (span > 0) {
      int idx = ex1 - r->x0;
      while (ex1 < limit) {
        const int64_t num = ((int64_t)(ex1 + 1) * 256 - x1) * delta;
        const int ny = y1 + (int)(num / dx);
        fl_mark_unchecked(row_used, row_cells, idx++, fx + 256, ny - fy);
        fy = ny;
        fx = 0;
        ++ex1;
      }
    }
    if (ex1 < r->x1) {
      fl_mark_unchecked(row_used, row_cells, ex1 - r->x0, fx + (x2 - ex2 * 256), y2 - fy);
    }
  } else {
    if (ex2 >= r->x1) return;
    if (ex1 >= r->x1) {
      fy = y1 + (int)(((int64_t)r->x1 * 256 - x1) * delta / dx);
      ex1 = r->x1 - 1;
      fx = 256;
    }
    const int limit = ex2 > r->x0 - 1 ? ex2 : r->x0 - 1;
    const int span = ex1 - limit;
    if (span >= 3) {
      const uint32_t mag_d = delta < 0 ? (uint32_t)(-delta) : (uint32_t)delta;
      const int sign_d = delta < 0 ? -1 : 1;
      const uint32_t neg_dx = (uint32_t)(-dx);
      const uint32_t first_dx = (uint32_t)((int64_t)x1 - (int64_t)ex1 * 256);
      FLStep step = (first_dx <= 0xFFFFFFu)
          ? fl_step32(first_dx * mag_d, 256u * mag_d, neg_dx)
          : fl_step((uint64_t)first_dx * mag_d, (uint64_t)256 * mag_d, neg_dx);
      int idx = ex1 - r->x0;
      {
        const int ny = y1 + sign_d * step.q;
        fl_mark_unchecked(row_used, row_cells, idx--, fx, ny - fy);
        fl_advance(&step);
        fy = ny;
        --ex1;
      }
      while (ex1 > limit) {
        const int ny = y1 + sign_d * step.q;
        const int d = ny - fy;
        if (d) {
          row_used[idx >> 6] |= UINT64_C(1) << (idx & 63);
          FLCell *const cell = row_cells + idx;
          cell->cover = (int32_t)((uint32_t)cell->cover + d);
          cell->area = (int32_t)((uint32_t)cell->area + ((uint32_t)d << 8));
        }
        fl_advance(&step);
        fy = ny;
        --idx;
        --ex1;
      }
      fx = 256;
    } else if (span > 0) {
      int idx = ex1 - r->x0;
      while (ex1 > limit) {
        const int64_t num = ((int64_t)ex1 * 256 - x1) * delta;
        const int ny = y1 + (int)(num / dx);
        fl_mark_unchecked(row_used, row_cells, idx--, fx, ny - fy);
        fy = ny;
        fx = 256;
        --ex1;
      }
    }
    if (ex1 < r->x0) {
      fl_mark_unchecked(row_used, row_cells, 0, 0, y2 - fy);
    } else {
      fl_mark_unchecked(row_used, row_cells, ex1 - r->x0, fx + (x2 - ex2 * 256), y2 - fy);
    }
  }
}

static inline void fl_row_ptr(FLDense *r, uint64_t *row_used, FLCell *row_cells,
                              int x1, int y1, int x2, int y2) {
  const int delta = y2 - y1;
  if (!delta) return;
  const int ex1 = x1 >> 8, ex2 = x2 >> 8;
  if (ex1 == ex2) {
    if (ex1 < r->x1) {
      if (ex1 < r->x0) {
        fl_mark_unchecked(row_used, row_cells, 0, 0, delta);
      } else {
        fl_mark_unchecked(row_used, row_cells, ex1 - r->x0,
                          (x1 + x2) - ex1 * 512, delta);
      }
    }
    return;
  }
  // Inline 2-cell fast paths (~75% of multi-column scanline segments, zero sdiv).
  if (ex2 == ex1 + 1 && ex1 >= r->x0 && ex2 < r->x1) {
    const int bx = (ex1 + 1) << 8;
    const int ny = y1 + fl_div_rcp512((bx - x1) * delta, x2 - x1);
    const int idx = ex1 - r->x0;
    fl_mark_unchecked(row_used, row_cells, idx, (x1 - (ex1 << 8)) + 256, ny - y1);
    fl_mark_unchecked(row_used, row_cells, idx + 1, x2 - bx, y2 - ny);
    return;
  }
  if (ex2 == ex1 - 1 && ex2 >= r->x0 && ex1 < r->x1) {
    const int bx = ex1 << 8;
    const int ny = y1 + fl_div_rcp512((x1 - bx) * delta, x1 - x2);
    const int idx = ex1 - r->x0;
    fl_mark_unchecked(row_used, row_cells, idx, x1 - bx, ny - y1);
    fl_mark_unchecked(row_used, row_cells, idx - 1, 256 + (x2 - (ex2 << 8)), y2 - ny);
    return;
  }
  fl_row_wide_ptr(r, row_used, row_cells, x1, y1, x2, y2, ex1, ex2, delta);
}

static inline void fl_row(FLDense *r, int ey, int x1, int y1, int x2, int y2) {
  if (ey < r->y0 || ey >= r->y1 || y2 == y1) return;
  fl_touch_y(r, ey);
  const size_t j = (size_t)(ey - r->y0);
  fl_row_ptr(r, r->used + j * r->words, r->cells + j * r->w, x1, y1, x2, y2);
}

static void fl_edge(FLDense *r, int x1, int y1, int x2, int y2) {
  const int dy = y2 - y1;
  if (!dy) return;
  int ey1 = y1 >> 8, ey2 = y2 >> 8;
  if ((ey1 < r->y0 && ey2 < r->y0) || (ey1 >= r->y1 && ey2 >= r->y1)) return;
  const int ex1 = x1 >> 8, ex2 = x2 >> 8;
  if (ex1 >= r->x1 && ex2 >= r->x1) return;
  if (ey1 == ey2) {
    if (ex1 == ex2 && ex1 >= r->x0) {
      fl_touch_y(r, ey1);
      const int i = ex1 - r->x0;
      const size_t row_off = (size_t)(ey1 - r->y0);
      r->used[row_off * r->words + (i >> 6)] |= UINT64_C(1) << (i & 63);
      FLCell *c = r->cells + row_off * r->w + i;
      const int fx = (x1 + x2) - (ex1 << 9);
      c->cover = (int32_t)((uint32_t)c->cover + dy);
      c->area = (int32_t)((uint32_t)c->area + fx * dy);
      return;
    }
    fl_row(r, ey1, x1, y1 - (ey1 << 8), x2, y2 - (ey1 << 8));
    return;
  }

  // Fast path #1: Entire edge lies strictly left of r->x0 (zero divisions, f1=f2=0!).
  if (ex1 < r->x0 && ex2 < r->x0) {
    if (dy > 0) {
      int y = y1;
      if (ey1 < r->y0) { y = r->y0 << 8; ey1 = r->y0; }
      const int limit = ey2 < r->y1 ? ey2 : r->y1;
      const int last_ey = (ey2 < r->y1 && (y2 - (ey2 << 8)) != 0) ? ey2 : (limit - 1);
      if (ey1 > last_ey) return;
      fl_touch_y(r, ey1);
      fl_touch_y(r, last_ey);
      uint64_t *used_p = r->used + (size_t)(ey1 - r->y0) * r->words;
      FLCell *cell_p = r->cells + (size_t)(ey1 - r->y0) * r->w;
      const int rw = r->words, cw = r->w;
      while (ey1 < limit) {
        const int ny = (ey1 + 1) << 8;
        *used_p |= UINT64_C(1);
        cell_p->cover = (int32_t)((uint32_t)cell_p->cover + (ny - y));
        y = ny;
        used_p += rw;
        cell_p += cw;
        ++ey1;
      }
      if (ey1 < r->y1) {
        const int d = y2 - y;
        if (d) {
          *used_p |= UINT64_C(1);
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
        }
      }
    } else {
      int y = y1;
      if (ey1 >= r->y1) { y = r->y1 << 8; ey1 = r->y1 - 1; }
      const int limit = ey2 > r->y0 - 1 ? ey2 : r->y0 - 1;
      if (ey1 < r->y0) return;
      fl_touch_y(r, ey1);
      const int min_ey = (ey2 >= r->y0) ? ey2 : r->y0;
      fl_touch_y(r, min_ey);
      uint64_t *used_p = r->used + (size_t)(ey1 - r->y0) * r->words;
      FLCell *cell_p = r->cells + (size_t)(ey1 - r->y0) * r->w;
      const int rw = r->words, cw = r->w;
      if (ey1 == ey2) {
        const int d = y2 - y;
        if (d) {
          *used_p |= UINT64_C(1);
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
        }
        return;
      }
      {
        const int d = (ey1 << 8) - y;
        if (d) {
          *used_p |= UINT64_C(1);
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
        }
        used_p -= rw;
        cell_p -= cw;
        --ey1;
      }
      while (ey1 > limit) {
        *used_p |= UINT64_C(1);
        cell_p->cover = (int32_t)((uint32_t)cell_p->cover - 256);
        used_p -= rw;
        cell_p -= cw;
        --ey1;
      }
      if (ey1 >= r->y0) {
        const int d = (y2 - (ey1 << 8)) - 256;
        if (d) {
          *used_p |= UINT64_C(1);
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
        }
      }
    }
    return;
  }

  // Fast path #2: Same pixel column (ex1 == ex2, guaranteed in [r->x0, r->x1)).
  // Branchless zero-on-sweep cell accumulation + linear pointer stepping!
  const int dx = x2 - x1;
  if (ex1 == ex2) {
    const int i = ex1 - r->x0;
    const int w_idx = i >> 6;
    const uint64_t bit = UINT64_C(1) << (i & 63);
    const int rw = r->words, cw = r->w;
    const int col_base = ex1 << 8;
    const int fx1 = x1 - col_base, fx2 = x2 - col_base;
    if (dy > 0) {
      int x = x1, y = y1;
      if (ey1 < r->y0) {
        y = r->y0 << 8;
        x = x1 + (int)(((int64_t)(y - y1) * dx) / dy);
        ey1 = r->y0;
      }
      const int limit = ey2 < r->y1 ? ey2 : r->y1;
      const int last_ey = (ey2 < r->y1 && (y2 - (ey2 << 8)) != 0) ? ey2 : (limit - 1);
      if (ey1 > last_ey) return;
      fl_touch_y(r, ey1);
      fl_touch_y(r, last_ey);
      uint64_t *used_p = r->used + (size_t)(ey1 - r->y0) * rw + w_idx;
      FLCell *cell_p = r->cells + (size_t)(ey1 - r->y0) * cw + i;
      if (dx == 0) {
        const int f12 = fx1 << 1;
        while (ey1 < limit) {
          const int ny = (ey1 + 1) << 8;
          const int d = ny - y;
          *used_p |= bit;
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
          cell_p->area = (int32_t)((uint32_t)cell_p->area + f12 * d);
          y = ny; used_p += rw; cell_p += cw; ++ey1;
        }
        if (ey1 < r->y1) {
          const int d = y2 - y;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + f12 * d);
          }
        }
      } else {
        int fx = x - col_base;
        if (limit - ey1 >= 3) {
          const uint32_t mag = dx < 0 ? (uint32_t)(-dx) : (uint32_t)dx;
          const int sign = dx < 0 ? -1 : 1;
          const uint64_t first_num = (uint64_t)(((ey1 + 1) << 8) - y1) * mag;
          FLStep step = (first_num <= 0xFFFFFFFFu)
              ? fl_step32((uint32_t)first_num, 256u * mag, (uint32_t)dy)
              : fl_step(first_num, (uint64_t)256 * mag, (uint32_t)dy);
          while (ey1 < limit) {
            const int ny = (ey1 + 1) << 8;
            const int nfx = fx1 + sign * step.q;
            const int d = ny - y;
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * d);
            fl_advance(&step);
            fx = nfx; y = ny; used_p += rw; cell_p += cw; ++ey1;
          }
        } else {
          while (ey1 < limit) {
            const int ny = (ey1 + 1) << 8;
            const int nfx = fx1 + (int)(((int64_t)(ny - y1) * dx) / dy);
            const int d = ny - y;
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * d);
            fx = nfx; y = ny; used_p += rw; cell_p += cw; ++ey1;
          }
        }
        if (ey1 < r->y1) {
          const int d = y2 - y;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + fx2) * d);
          }
        }
      }
    } else {
      int x = x1, y = y1;
      if (ey1 >= r->y1) {
        y = r->y1 << 8;
        x = x1 + (int)(((int64_t)(y - y1) * dx) / dy);
        ey1 = r->y1 - 1;
      }
      if (ey1 < r->y0) return;
      fl_touch_y(r, ey1);
      const int min_ey = (ey2 >= r->y0) ? ey2 : r->y0;
      fl_touch_y(r, min_ey);
      uint64_t *used_p = r->used + (size_t)(ey1 - r->y0) * rw + w_idx;
      FLCell *cell_p = r->cells + (size_t)(ey1 - r->y0) * cw + i;
      int fx = x - col_base;
      if (ey1 == ey2) {
        const int d = y2 - y;
        if (d) {
          *used_p |= bit;
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
          cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + fx2) * d);
        }
        return;
      }
      const int limit = ey2 > r->y0 - 1 ? ey2 : r->y0 - 1;
      if (dx == 0) {
        const int f12 = fx1 << 1;
        {
          const int d = (ey1 << 8) - y;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + f12 * d);
          }
          used_p -= rw; cell_p -= cw; --ey1;
        }
        const int area_full = f12 * -256;
        while (ey1 > limit) {
          *used_p |= bit;
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover - 256);
          cell_p->area = (int32_t)((uint32_t)cell_p->area + area_full);
          used_p -= rw; cell_p -= cw; --ey1;
        }
        if (ey1 >= r->y0) {
          const int d = (y2 - (ey1 << 8)) - 256;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + f12 * d);
          }
        }
      } else if (ey1 - limit >= 3) {
        const uint32_t mag = dx < 0 ? (uint32_t)(-dx) : (uint32_t)dx;
        const int sign = dx < 0 ? -1 : 1;
        const uint32_t neg_dy = (uint32_t)(-dy);
        const uint64_t first_num = (uint64_t)(y1 - (ey1 << 8)) * mag;
        FLStep step = (first_num <= 0xFFFFFFFFu)
            ? fl_step32((uint32_t)first_num, 256u * mag, neg_dy)
            : fl_step(first_num, (uint64_t)256 * mag, neg_dy);
        {
          const int nfx = fx1 + sign * step.q;
          const int d = (ey1 << 8) - y;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * d);
          }
          fl_advance(&step);
          fx = nfx; used_p -= rw; cell_p -= cw; --ey1;
        }
        while (ey1 > limit) {
          const int nfx = fx1 + sign * step.q;
          *used_p |= bit;
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover - 256);
          cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * -256);
          fl_advance(&step);
          fx = nfx; used_p -= rw; cell_p -= cw; --ey1;
        }
        if (ey1 >= r->y0) {
          const int d = (y2 - (ey1 << 8)) - 256;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + fx2) * d);
          }
        }
      } else {
        {
          const int nfx = fx1 + (int)(((int64_t)((ey1 << 8) - y1) * dx) / dy);
          const int d = (ey1 << 8) - y;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * d);
          }
          fx = nfx; used_p -= rw; cell_p -= cw; --ey1;
        }
        while (ey1 > limit) {
          const int nfx = fx1 + (int)(((int64_t)((ey1 << 8) - y1) * dx) / dy);
          *used_p |= bit;
          cell_p->cover = (int32_t)((uint32_t)cell_p->cover - 256);
          cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + nfx) * -256);
          fx = nfx; used_p -= rw; cell_p -= cw; --ey1;
        }
        if (ey1 >= r->y0) {
          const int d = (y2 - (ey1 << 8)) - 256;
          if (d) {
            *used_p |= bit;
            cell_p->cover = (int32_t)((uint32_t)cell_p->cover + d);
            cell_p->area = (int32_t)((uint32_t)cell_p->area + (fx + fx2) * d);
          }
        }
      }
    }
    return;
  }

  // General multi-row, multi-column edge with direct row-pointer stepping.
  const int rw = r->words, cw = r->w;
  int x = x1, y = y1;
  if (dy > 0) {
    if (ey1 < r->y0) {
      y = r->y0 << 8;
      x = x1 + (int)(((int64_t)(y - y1) * dx) / dy);
      ey1 = r->y0;
    }
    const int limit = ey2 < r->y1 ? ey2 : r->y1;
    const int last_ey = (ey2 < r->y1 && (y2 - (ey2 << 8)) != 0) ? ey2 : (limit - 1);
    if (ey1 > last_ey) return;
    fl_touch_y(r, ey1);
    fl_touch_y(r, last_ey);
    uint64_t *row_used = r->used + (size_t)(ey1 - r->y0) * rw;
    FLCell *row_cells = r->cells + (size_t)(ey1 - r->y0) * cw;
    if (limit - ey1 >= 3) {
      const uint32_t magnitude = dx < 0 ? (uint32_t)(-dx) : (uint32_t)dx;
      const int sign = dx < 0 ? -1 : 1;
      const uint64_t first_num = (uint64_t)(((ey1 + 1) << 8) - y1) * magnitude;
      const uint64_t step_num = (uint64_t)256 * magnitude;
      FLStep step = (first_num <= 0xFFFFFFFFu && step_num <= 0xFFFFFFFFu)
          ? fl_step32((uint32_t)first_num, (uint32_t)step_num, (uint32_t)dy)
          : fl_step(first_num, step_num, (uint32_t)dy);
      while (ey1 < limit) {
        const int ny = (ey1 + 1) << 8, nx = x1 + sign * step.q;
        fl_row_ptr(r, row_used, row_cells, x, y - (ny - 256), nx, 256);
        fl_advance(&step);
        x = nx; y = ny;
        row_used += rw; row_cells += cw; ++ey1;
      }
    } else if (dy <= 1024 && dx >= -1048576 && dx <= 1048576) {
      while (ey1 < limit) {
        const int ny = (ey1 + 1) << 8;
        const int nx = x1 + ((ny - y1) * dx) / dy;
        fl_row_ptr(r, row_used, row_cells, x, y - (ny - 256), nx, 256);
        x = nx; y = ny;
        row_used += rw; row_cells += cw; ++ey1;
      }
    } else {
      while (ey1 < limit) {
        const int ny = (ey1 + 1) << 8;
        const int nx = x1 + (int)(((int64_t)(ny - y1) * dx) / dy);
        fl_row_ptr(r, row_used, row_cells, x, y - (ny - 256), nx, 256);
        x = nx; y = ny;
        row_used += rw; row_cells += cw; ++ey1;
      }
    }
    if (ey1 < r->y1)
      fl_row_ptr(r, row_used, row_cells, x, y - (ey1 << 8), x2, y2 - (ey1 << 8));
  } else {
    if (ey1 >= r->y1) {
      y = r->y1 << 8;
      x = x1 + (int)(((int64_t)(y - y1) * dx) / dy);
      ey1 = r->y1 - 1;
    }
    if (ey1 < r->y0) return;
    fl_touch_y(r, ey1);
    const int min_ey = (ey2 >= r->y0) ? ey2 : r->y0;
    fl_touch_y(r, min_ey);
    uint64_t *row_used = r->used + (size_t)(ey1 - r->y0) * rw;
    FLCell *row_cells = r->cells + (size_t)(ey1 - r->y0) * cw;
    if (ey1 == ey2) {
      fl_row_ptr(r, row_used, row_cells, x, y - (ey1 << 8), x2, y2 - (ey1 << 8));
      return;
    }
    const int limit = ey2 > r->y0 - 1 ? ey2 : r->y0 - 1;
    if (ey1 - limit >= 3) {
      const uint32_t magnitude = dx < 0 ? (uint32_t)(-dx) : (uint32_t)dx;
      const int sign = dx < 0 ? -1 : 1;
      const uint32_t neg_dy = (uint32_t)(-dy);
      const uint64_t first_num = (uint64_t)(y1 - (ey1 << 8)) * magnitude;
      const uint64_t step_num = (uint64_t)256 * magnitude;
      FLStep step = (first_num <= 0xFFFFFFFFu && step_num <= 0xFFFFFFFFu)
          ? fl_step32((uint32_t)first_num, (uint32_t)step_num, neg_dy)
          : fl_step(first_num, step_num, neg_dy);
      {
        const int nx = x1 + sign * step.q;
        fl_row_ptr(r, row_used, row_cells, x, y - (ey1 << 8), nx, 0);
        fl_advance(&step);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
      while (ey1 > limit) {
        const int nx = x1 + sign * step.q;
        fl_row_ptr(r, row_used, row_cells, x, 256, nx, 0);
        fl_advance(&step);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
    } else if (dy >= -1024 && dx >= -1048576 && dx <= 1048576) {
      {
        const int nx = x1 + (((ey1 << 8) - y1) * dx) / dy;
        fl_row_ptr(r, row_used, row_cells, x, y - (ey1 << 8), nx, 0);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
      while (ey1 > limit) {
        const int nx = x1 + (((ey1 << 8) - y1) * dx) / dy;
        fl_row_ptr(r, row_used, row_cells, x, 256, nx, 0);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
    } else {
      {
        const int nx = x1 + (int)(((int64_t)((ey1 << 8) - y1) * dx) / dy);
        fl_row_ptr(r, row_used, row_cells, x, y - (ey1 << 8), nx, 0);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
      while (ey1 > limit) {
        const int nx = x1 + (int)(((int64_t)((ey1 << 8) - y1) * dx) / dy);
        fl_row_ptr(r, row_used, row_cells, x, 256, nx, 0);
        x = nx; row_used -= rw; row_cells -= cw; --ey1;
      }
    }
    if (ey1 >= r->y0)
      fl_row_ptr(r, row_used, row_cells, x, 256, x2, y2 - (ey1 << 8));
  }
}

// A short segment can cross one grid line per axis. Split at the row
// boundary first, just like the general walker, to preserve 24.8 rounding.
static inline void fl_short_row(uint64_t *used, FLCell *cells, int x0,
                                int x1, int x2, int dy) {
  const int col = x1 >> 8, next = x2 >> 8;
  const int i = col - x0;
  if (col == next) {
    fl_mark_unchecked(used, cells, i, (x1 & 255) + (x2 & 255), dy);
    return;
  }
  const int right = next > col;
  const int end = right ? 256 : 0;
  const int fx = x1 & 255;
  const int dx = right ? x2 - x1 : x1 - x2;
  // Adjacent columns guarantee 1 <= dx <= 511 and |numerator| <= 65536.
  const int first = fl_div_rcp512((right ? 256 - fx : fx) * dy, dx);
  fl_mark_unchecked(used, cells, i, fx + end, first);
  fl_mark_unchecked(used, cells, next - x0, (x2 & 255) + 256 - end, dy - first);
}

static inline void fl_inside_edge(FLDense *r, int x1, int y1, int x2, int y2) {
  const int dy = y2 - y1;
  if (!dy) return;
  const int ax = x1 >> 8, ay = y1 >> 8, bx = x2 >> 8, by = y2 >> 8;
  if (abs(ax - bx) > 1 || abs(ay - by) > 1) {
    fl_edge(r, x1, y1, x2, y2);
    return;
  }
  const size_t a = (size_t)(ay - r->y0);
  uint64_t *used = r->used + a * r->words;
  FLCell *cells = r->cells + a * r->w;
  if (ay == by) {
    fl_short_row(used, cells, r->x0, x1, x2, dy);
    return;
  }
  const size_t b = (size_t)(by - r->y0);
  const int first = (dy > 0 ? 256 : 0) - (y1 & 255);
  const int x = x1 + first * (x2 - x1) / dy;
  fl_short_row(used, cells, r->x0, x1, x, first);
  fl_short_row(r->used + b * r->words, r->cells + b * r->w,
               r->x0, x, x2, dy - first);
}

// The transformed hull is known before intersecting with the clip or strip.
// Only skip per-edge clipping if every vertex lies inside this exact run.
static void fl_fixed_edges(FLDense *r, const int32_t *vx, const int32_t *vy,
                           const int32_t *start, const int32_t *end, int contours,
                           int x0, int y0, int x1, int y1) {
  const int inside = x0 >= r->x0 && y0 >= r->y0 && x1 <= r->x1 && y1 <= r->y1;
  if (inside) {
    r->ymin = y0;
    r->ymax = y1 - 1;
  }
  for (int k = 0; k < contours; ++k) {
    const int a = start[k], b = end[k];
    if (b - a < 2) continue;
    int ax = vx[b - 1], ay = vy[b - 1];
    for (int i = a; i < b; ++i) {
      const int bx = vx[i], by = vy[i];
      if (inside)
        fl_inside_edge(r, ax, ay, bx, by);
      else
        fl_edge(r, ax, ay, bx, by);
      ax = bx;
      ay = by;
    }
  }
}

static inline int fl_fixed_finite(double v) {
  if (FL_UNLIKELY(v > 1048576.0)) v = 1048576.0;
  else if (FL_UNLIKELY(v < -1048576.0)) v = -1048576.0;
  return (int)llround(v * 256.0);
}

static inline int fl_fixed(double v) {
  if (FL_UNLIKELY(!(v >= -1.7976931348623157e308 && v <= 1.7976931348623157e308)))
    return 0;
  return fl_fixed_finite(v);
}

static inline int fl_cov(int64_t area, int odd) {
  // Match Dart: round the magnitude before applying the fill rule.
  int64_t cov = ((area < 0 ? -area : area) + 256) >> 9;
  if (!odd)
    return cov >= 256 ? 256 : (int)cov;
  cov &= 511;
  return cov > 256 ? (int)(512 - cov) : (int)cov;
}

static inline void fl_span(FLDense *r, int y, int x, int len, int cov) {
  if (!cov || len <= 0 || r->n > r->cap)
    return;
  int idx = r->n * 2;
  if (r->n && (uint32_t)r->out[idx - 2] >> 16 == (uint32_t)y) {
    uint32_t a = r->out[idx - 2], b = r->out[idx - 1];
    if ((int)((a & 65535) + (b >> 8)) == x && (int)(b & 255) == cov - 1) {
      r->out[idx - 1] = (int32_t)(((b >> 8) + len) * 256 + (cov - 1));
      if (x + len > r->maxx)
        r->maxx = x + len;
      return;
    }
  }
  if (r->n == r->cap) {
    ++r->n;
    return;
  }
  r->out[idx] = (int32_t)(((uint32_t)y << 16) | x);
  r->out[idx + 1] = len * 256 + (cov - 1);
  ++r->n;
  if (x < r->minx)
    r->minx = x;
  if (x + len > r->maxx)
    r->maxx = x + len;
  if (y < r->miny)
    r->miny = y;
  if (y + 1 > r->maxy)
    r->maxy = y + 1;
}

// Allocation is separate so bounded leaf callers can reserve before borrowing
// Dart storage. The general raster call keeps its existing growth behavior.
FL_EXPORT int32_t fl_dense_reserve(void *state, int32_t width, int32_t height) {
  FLDense *r = state;
  if (!r || width <= 0 || height <= 0 || width > 65535 || height > 65535) return 0;
  const size_t nc = (size_t)width * height;
  const size_t nw = (size_t)((width + 63) / 64) * height;
  if (nc > 262144) return 0;
  if (nc > r->cell_cap) {
    FLCell *p = realloc(r->cells, nc * sizeof(FLCell));
    if (!p)
      return 0;
    memset(p + r->cell_cap, 0, (nc - r->cell_cap) * sizeof(FLCell));
    r->cells = p;
    r->cell_cap = nc;
  }
  if (nw > r->used_cap) {
    uint64_t *p = realloc(r->used, nw * sizeof(uint64_t));
    if (!p)
      return 0;
    memset(p + r->used_cap, 0, (nw - r->used_cap) * sizeof(uint64_t));
    r->used = p;
    r->used_cap = nw;
  }
  return 1;
}

static int32_t fl_dense_prepare_run(FLDense *r, int32_t x0, int32_t y0,
                                    int32_t x1, int32_t y1, int32_t *out,
                                    int32_t cap) {
  if (FL_UNLIKELY(r->used_dirty) && r->ymax >= r->ymin) {
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      const size_t j = (size_t)(cy - r->y0);
      uint64_t *mask = r->used + j * r->words;
      FLCell *row = r->cells + j * r->w;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        const int base = w * 64;
        while (word) {
          const int ix = base + fl_ctz(word);
          word &= word - 1;
          row[ix].cover = 0;
          row[ix].area = 0;
        }
      }
    }
  }
  r->x0 = x0;
  r->y0 = y0;
  r->x1 = x1;
  r->y1 = y1;
  r->w = x1 - x0;
  r->words = (r->w + 63) / 64;
  r->used_dirty = 1;
  r->ymin = y1;
  r->ymax = y0 - 1;
  r->out = out;
  r->cap = cap;
  r->n = 0;
  r->minx = r->miny = 0x7fffffff;
  r->maxx = r->maxy = 0;
  return 0;
}

static int32_t fl_dense_sweep_spans(FLDense *r, int32_t odd, int32_t *bounds) {
  const int32_t x0 = r->x0, y0 = r->y0, x1 = r->x1;
  for (int cy = r->ymin; cy <= r->ymax; ++cy) {
    int col = x0;
    int64_t cover = 0;
    uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
    FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
    for (int w = 0; w < r->words; ++w) {
      uint64_t word = mask[w];
      if (!word) continue;
      mask[w] = 0;
      while (word) {
        int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
        word &= word - 1;
        if (cx > col && cover)
          fl_span(r, cy, col, cx - col, fl_cov(cover * 512, odd));
        const int32_t cc = row[ix].cover, ca = row[ix].area;
        row[ix].cover = 0;
        row[ix].area = 0;
        cover += cc;
        fl_span(r, cy, cx, 1, fl_cov(cover * 512 - ca, odd));
        col = cx + 1;
      }
    }
    if (cover && col < x1)
      fl_span(r, cy, col, x1 - col, fl_cov(cover * 512, odd));
  }
  r->used_dirty = 0;
  if (r->n > r->cap)
    return -1;
  bounds[0] = r->minx;
  bounds[1] = r->miny;
  bounds[2] = r->maxx;
  bounds[3] = r->maxy;
  return r->n;
}

static void fl_dense_record_stats(const FLDense *r, int32_t odd) {
  int64_t *p = r->prof;
  if (!p) return;
  p[FL_PROF_BBOX_CELLS] += (int64_t)(r->x1 - r->x0) * (int64_t)(r->y1 - r->y0);
  if (r->ymax < r->ymin) return;
  p[FL_PROF_TOUCHED_ROWS] += (int64_t)(r->ymax - r->ymin + 1);
  if ((p[FL_PROF_FLAGS] & 2) == 0) return;

  const int32_t x0 = r->x0, y0 = r->y0, x1 = r->x1, w = r->w;
  int64_t touched_cells = 0;
  int64_t interior_pixels = 0;
  int64_t interior_runs = 0;
  for (int cy = r->ymin; cy <= r->ymax; ++cy) {
    int col = x0;
    int64_t cover = 0;
    const uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
    const FLCell *row = r->cells + (size_t)(cy - y0) * w;
    for (int wi = 0; wi < r->words; ++wi) {
      uint64_t word = mask[wi];
      while (word) {
        int ix = wi * 64 + fl_ctz(word), cx = x0 + ix;
        word &= word - 1;
        touched_cells++;
        if (cx > col && cover) {
          if (fl_cov(cover * 512, odd) > 0) {
            interior_pixels += (cx - col);
            interior_runs++;
          }
        }
        cover += row[ix].cover;
        col = cx + 1;
      }
    }
    if (cover && col < x1 && fl_cov(cover * 512, odd) > 0) {
      interior_pixels += (x1 - col);
      interior_runs++;
    }
  }
  p[FL_PROF_TOUCHED_CELLS] += touched_cells;
  p[FL_PROF_INTERIOR_PIXELS] += interior_pixels;
  p[FL_PROF_INTERIOR_RUNS] += interior_runs;

  // Exact 4x4 tile classification (Sparse Strips simulation).
  int64_t tiles_edge = 0, tiles_solid = 0;
  const int32_t band_y0 = r->ymin & ~3;
  const int32_t band_x0 = x0 & ~3;
  for (int by = band_y0; by <= r->ymax; by += 4) {
    int64_t cov4[4] = {0, 0, 0, 0};
    for (int bx = band_x0; bx < x1; bx += 4) {
      int has_edge = 0;
      int has_solid = 0;
      const int rx0 = bx < x0 ? x0 : bx;
      const int rx1 = (bx + 4) > x1 ? x1 : (bx + 4);
      for (int ry = 0; ry < 4; ++ry) {
        const int cy = by + ry;
        if (cy < r->ymin || cy > r->ymax) continue;
        const uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
        const FLCell *row = r->cells + (size_t)(cy - y0) * w;
        int row_edge = 0;
        for (int cx = rx0; cx < rx1; ++cx) {
          const int ix = cx - x0;
          if (mask[ix >> 6] & (UINT64_C(1) << (ix & 63))) {
            row_edge = 1;
            cov4[ry] += row[ix].cover;
          }
        }
        if (row_edge) {
          has_edge = 1;
        } else if (cov4[ry] && fl_cov(cov4[ry] * 512, odd) > 0) {
          has_solid = 1;
        }
      }
      if (has_edge) {
        tiles_edge++;
      } else if (has_solid) {
        tiles_solid++;
      }
    }
  }
  p[FL_PROF_TILES_4X4_EDGE] += tiles_edge;
  p[FL_PROF_TILES_4X4_SOLID] += tiles_solid;
}

static int32_t fl_dense_run(FLDense *r, const float *x, const float *y,
                            const int32_t *start, const int32_t *end,
                            int32_t contours, int32_t x0, int32_t y0,
                            int32_t x1, int32_t y1, int32_t odd,
                            int32_t *out, int32_t cap, int32_t *bounds) {
  const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
  const int64_t t0 = do_time ? fl_now_ns() : 0;
  fl_dense_prepare_run(r, x0, y0, x1, y1, out, cap);
  for (int k = 0; k < contours; ++k) {
    int a = start[k], b = end[k];
    if (a < 0 || b - a < 2)
      continue;
    int sx = fl_fixed((double)x[a]), sy = fl_fixed((double)y[a]), ax = sx, ay = sy;
    for (int i = a + 1; i < b; ++i) {
      int bx = fl_fixed((double)x[i]), by = fl_fixed((double)y[i]);
      fl_edge(r, ax, ay, bx, by);
      ax = bx;
      ay = by;
    }
    fl_edge(r, ax, ay, sx, sy);
  }
  const int64_t t1 = do_time ? fl_now_ns() : 0;
  if (FL_UNLIKELY(r->prof != NULL)) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
    fl_dense_record_stats(r, odd);
  }
  const int64_t t2 = do_time ? fl_now_ns() : 0;
  const int32_t n = fl_dense_sweep_spans(r, odd, bounds);
  if (FL_UNLIKELY(r->prof != NULL)) {
    if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
    if (n > 0) r->prof[FL_PROF_SPANS_EMITTED] += n;
  }
  return n;
}

static void fl_dense_edges_only(FLDense *r, const float *x, const float *y,
                                const int32_t *start, const int32_t *end,
                                int32_t contours, int32_t x0, int32_t y0,
                                int32_t x1, int32_t y1) {
  fl_dense_prepare_run(r, x0, y0, x1, y1, NULL, 0);
  for (int k = 0; k < contours; ++k) {
    int a = start[k], b = end[k];
    if (a < 0 || b - a < 2)
      continue;
    int sx = fl_fixed((double)x[a]), sy = fl_fixed((double)y[a]), ax = sx, ay = sy;
    for (int i = a + 1; i < b; ++i) {
      int bx = fl_fixed((double)x[i]), by = fl_fixed((double)y[i]);
      fl_edge(r, ax, ay, bx, by);
      ax = bx;
      ay = by;
    }
    fl_edge(r, ax, ay, sx, sy);
  }
}

static inline uint32_t fl_scale_premul(uint32_t premul, uint32_t factor256) {
  if (factor256 >= 256) return premul;
  if (!factor256 || !premul) return 0;
  uint32_t rb = ((((premul & 0x00FF00FF) * factor256) + 0x00800080) >> 8) & 0x00FF00FF;
  uint32_t ag = ((((premul >> 8) & 0x00FF00FF) * factor256) + 0x00800080) & 0xFF00FF00;
  return rb | ag;
}

static inline uint32_t fl_src_over(uint32_t src, uint32_t dst) {
  if (!src) return dst;
  const uint32_t alpha = src >> 24;
  if (alpha == 255 || !dst) return src;
  const uint32_t inverse = 255 - alpha;
  uint32_t rb0 = (dst & 0x00FF00FF) * inverse + 0x00800080;
  uint32_t rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FF)) >> 8) & 0x00FF00FF;
  uint32_t ag0 = ((dst >> 8) & 0x00FF00FF) * inverse + 0x00800080;
  uint32_t ag = (ag0 + ((ag0 >> 8) & 0x00FF00FF)) & 0xFF00FF00;
  return src + (rb | ag);
}

static inline void fl_blend_solid_row(uint32_t *row, int32_t len, uint32_t src) {
  const uint32_t sa = src >> 24;
  if (sa == 255) {
    int32_t p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    if (len >= 4) {
      const uint32x4_t val4 = vdupq_n_u32(src);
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
      return;
    }
#elif defined(__SSE2__) || defined(_M_X64)
    __m128i val4 = _mm_set1_epi32((int)src);
    for (; p <= len - 4; p += 4) {
      _mm_storeu_si128((__m128i*)(row + p), val4);
    }
#elif defined(__wasm_simd128__)
    v128_t val4 = wasm_i32x4_splat((int32_t)src);
    for (; p <= len - 4; p += 4) {
      wasm_v128_store(row + p, val4);
    }
#endif
    for (; p < len; ++p) {
      row[p] = src;
    }
  } else {
    const uint32_t ia = 255 - sa;
    int32_t p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    if (len >= 4) {
      uint8x16_t s16 = vreinterpretq_u8_u32(vdupq_n_u32(src));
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

        uint8x8_t res_lo = vshrn_n_u16(term_lo, 8);
        uint8x8_t res_hi = vshrn_n_u16(term_hi, 8);

        uint8x16_t out16 = vaddq_u8(s16, vcombine_u8(res_lo, res_hi));
        vst1q_u8((uint8_t*)(row + p), out16);
      }
    }
#elif defined(__SSE2__) || defined(_M_X64)
    if (len >= 4) {
      __m128i s16 = _mm_set1_epi32((int)src);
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
      v128_t s16 = wasm_i32x4_splat((int32_t)src);
      v128_t ia16 = wasm_i16x8_splat((int16_t)ia);
      v128_t c128 = wasm_i16x8_splat(128);
      for (; p <= len - 4; p += 4) {
        v128_t d16 = wasm_v128_load(row + p);
        v128_t lo = wasm_i16x8_add(
            wasm_i16x8_mul(wasm_u16x8_extend_low_u8x16(d16), ia16),
            c128);
        v128_t hi = wasm_i16x8_add(
            wasm_i16x8_mul(wasm_u16x8_extend_high_u8x16(d16), ia16),
            c128);
        lo = wasm_u16x8_shr(wasm_i16x8_add(lo, wasm_u16x8_shr(lo, 8)), 8);
        hi = wasm_u16x8_shr(wasm_i16x8_add(hi, wasm_u16x8_shr(hi, 8)), 8);
        v128_t out16 = wasm_i8x16_add(s16, wasm_u8x16_narrow_i16x8(lo, hi));
        wasm_v128_store(row + p, out16);
      }
    }
#endif
    for (; p < len; ++p) {
      const uint32_t d = row[p];
      if (!d) {
        row[p] = src;
      } else {
        uint32_t rb0 = (d & 0x00FF00FFu) * ia + 0x00800080u;
        uint32_t rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
        uint32_t ag0 = ((d >> 8) & 0x00FF00FFu) * ia + 0x00800080u;
        uint32_t ag = (ag0 + ((ag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
        row[p] = src + (rb | ag);
      }
    }
  }
}

static inline void fl_fill_solid(const int32_t *spans, int32_t count,
                          uint32_t *dst, int32_t dst_len,
                          int32_t origin_x, int32_t origin_y,
                          int32_t stride, uint32_t color) {
  if (!dst || dst_len <= 0 || stride <= 0 || !color) return;
  for (int32_t i = 0; i < count * 2; i += 2) {
    const uint32_t xy = (uint32_t)spans[i], run = (uint32_t)spans[i + 1];
    const uint32_t src = fl_scale_premul(color, (run & 255) + 1);
    if (!src) continue;
    const int32_t y = (int32_t)(xy >> 16) - origin_y;
    const int32_t x = (int32_t)(xy & 65535) - origin_x;
    const int32_t len = (int32_t)(run >> 8);
    const int64_t row_off = (int64_t)y * stride + x;
    if (len <= 0 || row_off < 0 || row_off + len > dst_len) continue;
    fl_blend_solid_row(dst + row_off, len, src);
  }
}

static inline void fl_solid_span_direct(
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, int32_t cy, int32_t x, int32_t len, int32_t cov,
    uint32_t color) {
  if (cov <= 0 || len <= 0) return;
  const uint32_t factor = (uint32_t)(cov >= 256 ? 256 : cov);
  const uint32_t src = fl_scale_premul(color, factor);
  if (!src) return;
  const int64_t row_off = (int64_t)(cy - origin_y) * stride + (x - origin_x);
  if (row_off < 0 || row_off + len > dst_len) return;
  fl_blend_solid_row(dst + row_off, len, src);
}

static inline void fl_store_opaque_neon(uint32_t *p_dst, int32_t len, uint32_t color
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    , uint32x4_t val4
#elif defined(__SSE2__) || defined(_M_X64)
    , __m128i val4
#elif defined(__wasm_simd128__)
    , v128_t val4
#endif
) {
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
  if (len >= 16) {
    int32_t p = 0;
    for (; p < len - 16; p += 16) {
      vst1q_u32(p_dst + p + 0, val4);
      vst1q_u32(p_dst + p + 4, val4);
      vst1q_u32(p_dst + p + 8, val4);
      vst1q_u32(p_dst + p + 12, val4);
    }
    vst1q_u32(p_dst + len - 16, val4);
    vst1q_u32(p_dst + len - 12, val4);
    vst1q_u32(p_dst + len - 8, val4);
    vst1q_u32(p_dst + len - 4, val4);
  } else if (len >= 8) {
    vst1q_u32(p_dst + 0, val4);
    vst1q_u32(p_dst + 4, val4);
    vst1q_u32(p_dst + len - 8, val4);
    vst1q_u32(p_dst + len - 4, val4);
  } else if (len >= 4) {
    vst1q_u32(p_dst + 0, val4);
    vst1q_u32(p_dst + len - 4, val4);
  } else {
    p_dst[0] = color;
    if (len > 1) { p_dst[1] = color; p_dst[len - 1] = color; }
  }
#else
  int32_t p = 0;
#if defined(__SSE2__) || defined(_M_X64)
  for (; p <= len - 4; p += 4) _mm_storeu_si128((__m128i*)(p_dst + p), val4);
#elif defined(__wasm_simd128__)
  for (; p <= len - 4; p += 4) wasm_v128_store(p_dst + p, val4);
#endif
  for (; p < len; ++p) p_dst[p] = color;
#endif
}

static void fl_dense_sweep_solid_direct(
    FLDense *r, int32_t odd, uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  if (r->ymax < r->ymin) { r->used_dirty = 0; return; }
  if (!dst || dst_len <= 0 || stride <= 0 || !color) return;
  const int32_t x0 = r->x0, y0 = r->y0, x1 = r->x1;
  const int fast_x = (x0 >= origin_x && (x1 - origin_x) <= stride);
  const int fast_y = (r->ymin >= origin_y &&
                      (int64_t)(r->ymax - origin_y) * stride + (x1 - origin_x) <= dst_len);
  const int fast_bounds = fast_x && fast_y;

  if (!odd && fast_bounds && (color >> 24) == 255) {
    // AOT-specialized opaque NonZero direct sweep (84.9% of solid draws).
    const uint32_t c_rb = color & 0x00FF00FFu;
    const uint32_t c_ag = (color >> 8) & 0x00FF00FFu;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    const uint32x4_t val4 = vdupq_n_u32(color);
#elif defined(__SSE2__) || defined(_M_X64)
    const __m128i val4 = _mm_set1_epi32((int)color);
#elif defined(__wasm_simd128__)
    const v128_t val4 = wasm_i32x4_splat((int32_t)color);
#endif
    const int rw = r->words;
    if (rw == 1) {
      for (int cy = r->ymin; cy <= r->ymax; ++cy) {
        const size_t j = (size_t)(cy - y0);
        uint64_t word = r->used[j];
        if (!word) continue;
        r->used[j] = 0;
        int col = x0;
        int64_t cover = 0;
        FLCell *row = r->cells + j * r->w;
        uint32_t *const dst_row = dst + (int64_t)(cy - origin_y) * stride - origin_x;
        do {
          const int ix = fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover) {
            int64_t cov = cover < 0 ? -cover : cover;
            if (cov >= 256) {
              fl_store_opaque_neon(dst_row + col, cx - col, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
                  , val4
#endif
              );
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              fl_blend_solid_row(dst_row + col, cx - col, rb | ag);
            }
          }
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          {
            const int cov = fl_cov(cover * 512 - ca, 0);
            if (cov >= 256) {
              dst_row[cx] = color;
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              const uint32_t src = rb | ag;
              const uint32_t d = dst_row[cx];
              if (!d) {
                dst_row[cx] = src;
              } else {
                const uint32_t inv = 255u - (src >> 24);
                uint32_t drb0 = (d & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t drb = ((drb0 + ((drb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
                uint32_t dag0 = ((d >> 8) & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t dag = (dag0 + ((dag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
                dst_row[cx] = src + (drb | dag);
              }
            }
          }
          col = cx + 1;
        } while (word);
        if (cover && col < x1) {
          int64_t cov = cover < 0 ? -cover : cover;
          if (cov >= 256) {
            fl_store_opaque_neon(dst_row + col, x1 - col, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
                , val4
#endif
            );
          } else if (cov > 0) {
            const uint32_t f = (uint32_t)cov;
            const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
            const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
            fl_blend_solid_row(dst_row + col, x1 - col, rb | ag);
          }
        }
      }
      r->used_dirty = 0;
      return;
    }
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      int col = x0;
      int64_t cover = 0;
      uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
      FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
      uint32_t *const dst_row = dst + (int64_t)(cy - origin_y) * stride - origin_x;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        while (word) {
          const int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover) {
            int64_t cov = cover < 0 ? -cover : cover;
            if (cov >= 256) {
              fl_store_opaque_neon(dst_row + col, cx - col, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
                  , val4
#endif
              );
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              fl_blend_solid_row(dst_row + col, cx - col, rb | ag);
            }
          }
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          {
            const int cov = fl_cov(cover * 512 - ca, 0);
            if (cov >= 256) {
              dst_row[cx] = color;
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              const uint32_t src = rb | ag;
              const uint32_t d = dst_row[cx];
              if (!d) {
                dst_row[cx] = src;
              } else {
                const uint32_t inv = 255u - (src >> 24);
                uint32_t drb0 = (d & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t drb = ((drb0 + ((drb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
                uint32_t dag0 = ((d >> 8) & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t dag = (dag0 + ((dag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
                dst_row[cx] = src + (drb | dag);
              }
            }
          }
          col = cx + 1;
        }
      }
      if (cover && col < x1) {
        int64_t cov = cover < 0 ? -cover : cover;
        if (cov >= 256) {
          fl_store_opaque_neon(dst_row + col, x1 - col, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
              , val4
#endif
          );
        } else if (cov > 0) {
          const uint32_t f = (uint32_t)cov;
          const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
          const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
          fl_blend_solid_row(dst_row + col, x1 - col, rb | ag);
        }
      }
    }
    r->used_dirty = 0;
    return;
  }

  if (!odd && fast_bounds) {
    const uint32_t sa = color >> 24;
    const uint32_t ia = 255u - sa;
    const uint32_t c_rb = color & 0x00FF00FFu;
    const uint32_t c_ag = (color >> 8) & 0x00FF00FFu;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    const uint8x16_t s16 = vreinterpretq_u8_u32(vdupq_n_u32(color));
    const uint8x8_t ia8 = vdup_n_u8((uint8_t)ia);
    const uint16x8_t c128 = vdupq_n_u16(128);
#endif
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      int col = x0;
      int64_t cover = 0;
      uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
      FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
      uint32_t *const dst_row = dst + (int64_t)(cy - origin_y) * stride - origin_x;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        while (word) {
          const int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover) {
            int64_t cov = cover < 0 ? -cover : cover;
            if (cov >= 256) {
              uint32_t *const p_dst = dst_row + col;
              const int32_t len = cx - col;
              int32_t p = 0;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
              for (; p <= len - 8; p += 8) {
                uint8x16_t d0 = vld1q_u8((const uint8_t *)(p_dst + p));
                uint8x16_t d1 = vld1q_u8((const uint8_t *)(p_dst + p + 4));
                uint16x8_t p0lo = vmlal_u8(c128, vget_low_u8(d0), ia8);
                uint16x8_t p0hi = vmlal_u8(c128, vget_high_u8(d0), ia8);
                uint16x8_t p1lo = vmlal_u8(c128, vget_low_u8(d1), ia8);
                uint16x8_t p1hi = vmlal_u8(c128, vget_high_u8(d1), ia8);
                uint8x8_t r0lo = vshrn_n_u16(vaddq_u16(p0lo, vshrq_n_u16(p0lo, 8)), 8);
                uint8x8_t r0hi = vshrn_n_u16(vaddq_u16(p0hi, vshrq_n_u16(p0hi, 8)), 8);
                uint8x8_t r1lo = vshrn_n_u16(vaddq_u16(p1lo, vshrq_n_u16(p1lo, 8)), 8);
                uint8x8_t r1hi = vshrn_n_u16(vaddq_u16(p1hi, vshrq_n_u16(p1hi, 8)), 8);
                vst1q_u8((uint8_t *)(p_dst + p), vaddq_u8(s16, vcombine_u8(r0lo, r0hi)));
                vst1q_u8((uint8_t *)(p_dst + p + 4), vaddq_u8(s16, vcombine_u8(r1lo, r1hi)));
              }
              for (; p <= len - 4; p += 4) {
                uint8x16_t d16 = vld1q_u8((const uint8_t *)(p_dst + p));
                uint16x8_t prod_lo = vmlal_u8(c128, vget_low_u8(d16), ia8);
                uint16x8_t prod_hi = vmlal_u8(c128, vget_high_u8(d16), ia8);
                uint8x8_t res_lo = vshrn_n_u16(vaddq_u16(prod_lo, vshrq_n_u16(prod_lo, 8)), 8);
                uint8x8_t res_hi = vshrn_n_u16(vaddq_u16(prod_hi, vshrq_n_u16(prod_hi, 8)), 8);
                vst1q_u8((uint8_t *)(p_dst + p), vaddq_u8(s16, vcombine_u8(res_lo, res_hi)));
              }
#endif
              for (; p < len; ++p) {
                const uint32_t d = p_dst[p];
                if (!d) {
                  p_dst[p] = color;
                } else {
                  uint32_t rb0 = (d & 0x00FF00FFu) * ia + 0x00800080u;
                  uint32_t rb = ((rb0 + ((rb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
                  uint32_t ag0 = ((d >> 8) & 0x00FF00FFu) * ia + 0x00800080u;
                  uint32_t ag = (ag0 + ((ag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
                  p_dst[p] = color + (rb | ag);
                }
              }
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              const uint32_t src = rb | ag;
              if (src) fl_blend_solid_row(dst_row + col, cx - col, src);
            }
          }
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          {
            const int cov = fl_cov(cover * 512 - ca, 0);
            if (cov > 0) {
              uint32_t src;
              if (cov >= 256) {
                src = color;
              } else {
                const uint32_t f = (uint32_t)cov;
                src = ((((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu) |
                      (((c_ag * f) + 0x00800080u) & 0xFF00FF00u);
              }
              if (src) {
                const uint32_t d = dst_row[cx];
                if (!d) {
                  dst_row[cx] = src;
                } else {
                  const uint32_t inv = 255u - (src >> 24);
                  uint32_t drb0 = (d & 0x00FF00FFu) * inv + 0x00800080u;
                  uint32_t drb = ((drb0 + ((drb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
                  uint32_t dag0 = ((d >> 8) & 0x00FF00FFu) * inv + 0x00800080u;
                  uint32_t dag = (dag0 + ((dag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
                  dst_row[cx] = src + (drb | dag);
                }
              }
            }
          }
          col = cx + 1;
        }
      }
      if (cover && col < x1) {
        int64_t cov = cover < 0 ? -cover : cover;
        if (cov > 0) {
          const uint32_t src = cov >= 256 ? color : fl_scale_premul(color, (uint32_t)cov);
          if (src) fl_blend_solid_row(dst_row + col, x1 - col, src);
        }
      }
    }
    r->used_dirty = 0;
    return;
  }

  if (odd && fast_bounds) {
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      int col = x0;
      int64_t cover = 0;
      uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
      FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
      uint32_t *const dst_row = dst + (int64_t)(cy - origin_y) * stride - origin_x;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        while (word) {
          const int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover) {
            const int cov = fl_cov(cover * 512, 1);
            if (cov > 0) {
              const uint32_t src = cov >= 256 ? color : fl_scale_premul(color, (uint32_t)cov);
              if (src) fl_blend_solid_row(dst_row + col, cx - col, src);
            }
          }
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          {
            const int cov = fl_cov(cover * 512 - ca, 1);
            if (cov > 0) {
              const uint32_t src = cov >= 256 ? color : fl_scale_premul(color, (uint32_t)cov);
              if (src) dst_row[cx] = fl_src_over(src, dst_row[cx]);
            }
          }
          col = cx + 1;
        }
      }
      if (cover && col < x1) {
        const int cov = fl_cov(cover * 512, 1);
        if (cov > 0) {
          const uint32_t src = cov >= 256 ? color : fl_scale_premul(color, (uint32_t)cov);
          if (src) fl_blend_solid_row(dst_row + col, x1 - col, src);
        }
      }
    }
    r->used_dirty = 0;
    return;
  }

  if (!odd) {
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      int col = x0;
      int64_t cover = 0;
      uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
      FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        while (word) {
          int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover) {
            int64_t cov = (cover * 512) >> 9;
            if (cov < 0) cov = -cov;
            fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy,
                                 col, cx - col, cov >= 256 ? 256 : (int32_t)cov,
                                 color);
          }
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          {
            const int cov = fl_cov(cover * 512 - ca, 0);
            fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy,
                                 cx, 1, cov >= 256 ? 256 : (int32_t)cov, color);
          }
          col = cx + 1;
        }
      }
      if (cover && col < x1) {
        int64_t cov = (cover * 512) >> 9;
        if (cov < 0) cov = -cov;
        fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy, col,
                             x1 - col, cov >= 256 ? 256 : (int32_t)cov, color);
      }
    }
  } else {
    for (int cy = r->ymin; cy <= r->ymax; ++cy) {
      int col = x0;
      int64_t cover = 0;
      uint64_t *mask = r->used + (size_t)(cy - y0) * r->words;
      FLCell *row = r->cells + (size_t)(cy - y0) * r->w;
      for (int w = 0; w < r->words; ++w) {
        uint64_t word = mask[w];
        if (!word) continue;
        mask[w] = 0;
        while (word) {
          int ix = w * 64 + fl_ctz(word), cx = x0 + ix;
          word &= word - 1;
          if (cx > col && cover)
            fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy,
                                 col, cx - col, fl_cov(cover * 512, 1), color);
          const int32_t cc = row[ix].cover, ca = row[ix].area;
          row[ix].cover = 0;
          row[ix].area = 0;
          cover += cc;
          fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy, cx,
                               1, fl_cov(cover * 512 - ca, 1), color);
          col = cx + 1;
        }
      }
      if (cover && col < x1)
        fl_solid_span_direct(dst, dst_len, origin_x, origin_y, stride, cy, col,
                             x1 - col, fl_cov(cover * 512, 1), color);
    }
  }
  r->used_dirty = 0;
}

// Negative result: -1 asks the caller to grow the output, -2 falls back to the
// Dart scanline (unsupported bounds or allocation failure).
FL_EXPORT int32_t fl_dense_raster(void *state, const float *x, const float *y,
                                  const int32_t *start, const int32_t *end,
                                  int32_t contours, int32_t x0, int32_t y0,
                                  int32_t x1, int32_t y1, int32_t odd,
                                  int32_t *out, int32_t cap, int32_t *bounds) {
  if (x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      cap < 1 || !fl_dense_reserve(state, x1 - x0, y1 - y0)) return -2;
  FLDense *r = state;
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_SPANS_UNBOUNDED]++;
  return fl_dense_run(state, x, y, start, end, contours,
                      x0, y0, x1, y1, odd, out, cap, bounds);
}

// No allocation or retained pointers. Bound contour indexing, clip and estimated
// edge/sweep work before calling from a VM leaf. Complex draws keep the regular
// call, which can cooperate with GC while native code runs.
FL_EXPORT int32_t fl_dense_raster_borrowed(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    int32_t *out, int32_t cap, int32_t *bounds) {
  FLDense *r = state;
  if (!r || vertices < 2 || vertices > 1024 || contours < 1 || contours > 128 ||
      x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      x1 - x0 > 384 || y1 - y0 > 384 || cap < 1) return -2;
  const int w = x1 - x0, h = y1 - y0;
  if (vertices * (w + h + 4) + w * h > 196608 ||
      (size_t)w * h > r->cell_cap || (size_t)((w + 63) / 64) * h > r->used_cap) return -2;
  int previous = 0;
  for (int i = 0; i < contours; ++i) {
    if (start[i] < previous || end[i] < start[i] || end[i] > vertices) return -2;
    previous = end[i];
  }
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_SPANS_BORROWED]++;
  return fl_dense_run(r, x, y, start, end, contours,
                      x0, y0, x1, y1, odd, out, cap, bounds);
}

// Common mobile path: coverage generation and normal solid compositing cross
// the Dart FFI boundary once. When `out == NULL` (`cap == 0`), sweeps directly
// into `dst` without generating RleSpans.
FL_EXPORT int32_t fl_dense_raster_solid_borrowed(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    int32_t *out, int32_t cap, int32_t *bounds, uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  FLDense *r = state;
  if (!r || !dst || dst_len <= 0 || vertices < 2 || vertices > 1024 ||
      contours < 1 || contours > 128 ||
      x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      x1 - x0 > 384 || y1 - y0 > 384 || (out != NULL && cap < 1) || stride <= 0)
    return -2;
  const int w = x1 - x0, h = y1 - y0;
  if (vertices * (w + h + 4) + w * h > 196608 ||
      (size_t)w * h > r->cell_cap || (size_t)((w + 63) / 64) * h > r->used_cap) return -2;
  int previous = 0;
  for (int i = 0; i < contours; ++i) {
    if (start[i] < previous || end[i] < start[i] || end[i] > vertices) return -2;
    previous = end[i];
  }
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_SOLID_BORROWED]++;
  if (!out) {
    const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_edges_only(r, x, y, start, end, contours, x0, y0, x1, y1);
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (FL_UNLIKELY(r->prof != NULL)) {
      if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
      fl_dense_record_stats(r, odd);
      if ((color >> 24) == 255) r->prof[FL_PROF_OPAQUE_SWEEP_CALLS]++;
      else r->prof[FL_PROF_TRANSLUCENT_SWEEP_CALLS]++;
    }
    const int64_t t2 = do_time ? fl_now_ns() : 0;
    fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                stride, color);
    if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
    return 0;
  }
  const int32_t count = fl_dense_run(r, x, y, start, end, contours,
                                     x0, y0, x1, y1, odd, out, cap, bounds);
  if (count >= 0) {
    const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
    const int64_t t2 = do_time ? fl_now_ns() : 0;
    fl_fill_solid(out, count, dst, dst_len, origin_x, origin_y, stride, color);
    if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
  }
  return count;
}

// Unbounded fused raster + solid fill for both Native (>384px / >1024v) and
// JS Web Worker (Wasm) callers. Supports `out == NULL` for direct solid fill
// without RleSpans materialization.
FL_EXPORT int32_t fl_dense_raster_solid(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    int32_t *out, int32_t cap, int32_t *bounds,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  if (!state || !dst || dst_len <= 0 || stride <= 0 ||
      x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      (out != NULL && cap < 1) ||
      !fl_dense_reserve(state, x1 - x0, y1 - y0)) return -2;
  FLDense *r = state;
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_SOLID_UNBOUNDED]++;
  if (!out) {
    const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_edges_only(r, x, y, start, end, contours, x0, y0, x1, y1);
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (FL_UNLIKELY(r->prof != NULL)) {
      if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
      fl_dense_record_stats(r, odd);
      if ((color >> 24) == 255) r->prof[FL_PROF_OPAQUE_SWEEP_CALLS]++;
      else r->prof[FL_PROF_TRANSLUCENT_SWEEP_CALLS]++;
    }
    const int64_t t2 = do_time ? fl_now_ns() : 0;
    fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                stride, color);
    if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
    return 0;
  }
  const int32_t count = fl_dense_run(r, x, y, start, end, contours,
                                     x0, y0, x1, y1, odd, out, cap, bounds);
  if (count >= 0) {
    const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
    const int64_t t2 = do_time ? fl_now_ns() : 0;
    fl_fill_solid(out, count, dst, dst_len, origin_x, origin_y, stride, color);
    if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
  }
  return count;
}

typedef struct {
  FLDense *r;
  float last_fx, last_fy;
  int32_t has_last, start_ix, start_iy, cur_ix, cur_iy, remaining;
} FLBezierEdgeSink;

static inline int fl_bezier_emit(FLBezierEdgeSink *s, double dx, double dy) {
  if (FL_UNLIKELY(!fl_isfinite(dx) || !fl_isfinite(dy))) return -2;
  if (s->has_last &&
      fl_fabs(dx - (double)s->last_fx) + fl_fabs(dy - (double)s->last_fy) < 1e-7) {
    return 0;
  }
  const float fx = (float)dx, fy = (float)dy;
  const int ix = fl_fixed_finite((double)fx), iy = fl_fixed_finite((double)fy);
  s->last_fx = fx;
  s->last_fy = fy;
  if (!s->has_last) {
    s->has_last = 1;
    s->start_ix = s->cur_ix = ix;
    s->start_iy = s->cur_iy = iy;
  } else {
    fl_edge(s->r, s->cur_ix, s->cur_iy, ix, iy);
    s->cur_ix = ix;
    s->cur_iy = iy;
  }
  return 0;
}

static inline void fl_bezier_emit_fast(FLBezierEdgeSink *s, double dx, double dy) {
  if (s->has_last &&
      fl_fabs(dx - (double)s->last_fx) + fl_fabs(dy - (double)s->last_fy) < 1e-7) {
    return;
  }
  const float fx = (float)dx, fy = (float)dy;
  const int ix = fl_fixed_finite((double)fx), iy = fl_fixed_finite((double)fy);
  s->last_fx = fx;
  s->last_fy = fy;
  if (!s->has_last) {
    s->has_last = 1;
    s->start_ix = s->cur_ix = ix;
    s->start_iy = s->cur_iy = iy;
    return;
  }
  fl_edge(s->r, s->cur_ix, s->cur_iy, ix, iy);
  s->cur_ix = ix;
  s->cur_iy = iy;
}

// Wang's formula + NEON f32x4 cubic evaluator with convex-hull clip rejection.
// Falls back to iterative De Casteljau only for extreme (>64 segment) curves.
static int fl_bezier_cubic_to_edge(
    FLBezierEdgeSink *s,
    double x0, double y0, double x1, double y1,
    double x2, double y2, double x3, double y3,
    double flatness_sq, int start_depth) {
  const double limit_sq = flatness_sq * 16.0;
  const FLDense *r = s->r;
  const double cy0 = (double)r->y0 - 1.0;
  const double cy1 = (double)r->y1 + 1.0;
  const double cx0 = (double)r->x0 - 1.0;
  const double cx1 = (double)r->x1 + 1.0;

  // Root convex-hull clip rejection.
  {
    double rminx = x0 < x1 ? x0 : x1, rmaxx = x0 > x1 ? x0 : x1;
    double rminy = y0 < y1 ? y0 : y1, rmaxy = y0 > y1 ? y0 : y1;
    if (x2 < rminx) rminx = x2; if (x2 > rmaxx) rmaxx = x2;
    if (x3 < rminx) rminx = x3; if (x3 > rmaxx) rmaxx = x3;
    if (y2 < rminy) rminy = y2; if (y2 > rmaxy) rmaxy = y2;
    if (y3 < rminy) rminy = y3; if (y3 > rmaxy) rmaxy = y3;
    if (rmaxy < cy0 || rminy >= cy1 || rminx >= cx1 || rmaxx <= cx0) {
      if (FL_UNLIKELY(--s->remaining < 0)) return -2;
      return fl_bezier_emit(s, x3, y3);
    }
  }

  // Wang's formula in double precision (100% bit-exact with PolyPath.addCubic).
  if (flatness_sq > 0.0 && start_depth == 0) {
    const double d1x = x0 - 2.0 * x1 + x2;
    const double d1y = y0 - 2.0 * y1 + y2;
    const double d2x = x1 - 2.0 * x2 + x3;
    const double d2y = y1 - 2.0 * y2 + y3;
    const double m1 = d1x * d1x + d1y * d1y;
    const double m2 = d2x * d2x + d2y * d2y;
    const double m = m1 > m2 ? m1 : m2;
    const double scaled = m * (0.5625 / flatness_sq);
    if (FL_LIKELY(fl_isfinite(scaled) && scaled <= 16777216.0)) {
      if (scaled <= 1.0) {
        if (FL_UNLIKELY(--s->remaining < 0)) return -2;
        return fl_bezier_emit(s, x3, y3);
      }
      int n = (int)sqrt(sqrt(scaled)) + 1;
      if (n < 2) n = 2;
      if (n > 64) n = 64;
      if (FL_UNLIKELY((s->remaining -= n) < 0)) return -2;

      const double ax = d2x - d1x;
      const double ay = d2y - d1y;
      const double bx = 3.0 * d1x;
      const double by = 3.0 * d1y;
      const double cx = 3.0 * (x1 - x0);
      const double cy = 3.0 * (y1 - y0);
      const double inv_n = 1.0 / (double)n;

      int k = 1;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
      const float64x2_t vax = vdupq_n_f64(ax), vay = vdupq_n_f64(ay);
      const float64x2_t vbx = vdupq_n_f64(bx), vby = vdupq_n_f64(by);
      const float64x2_t vcx = vdupq_n_f64(cx), vcy = vdupq_n_f64(cy);
      const float64x2_t vdx = vdupq_n_f64(x0), vdy = vdupq_n_f64(y0);
      const float64x2_t vstep = vdupq_n_f64(2.0 * inv_n);
      float64x2_t vt = {1.0 * inv_n, 2.0 * inv_n};
      for (; k + 1 < n; k += 2) {
        const float64x2_t px = vaddq_f64(vmulq_f64(vaddq_f64(vmulq_f64(vaddq_f64(vmulq_f64(vax, vt), vbx), vt), vcx), vt), vdx);
        const float64x2_t py = vaddq_f64(vmulq_f64(vaddq_f64(vmulq_f64(vaddq_f64(vmulq_f64(vay, vt), vby), vt), vcy), vt), vdy);
        fl_bezier_emit_fast(s, vgetq_lane_f64(px, 0), vgetq_lane_f64(py, 0));
        fl_bezier_emit_fast(s, vgetq_lane_f64(px, 1), vgetq_lane_f64(py, 1));
        vt = vaddq_f64(vt, vstep);
      }
#endif
      for (; k < n; ++k) {
        const double t = (double)k * inv_n;
        const double px = ((ax * t + bx) * t + cx) * t + x0;
        const double py = ((ay * t + by) * t + cy) * t + y0;
        fl_bezier_emit_fast(s, px, py);
      }
      return fl_bezier_emit(s, x3, y3);
    }
  }

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
  typedef struct {
    float64x2_t p0, p1, p2, p3;
    int depth;
  } FLCubicItem;
  FLCubicItem stk[12];
  int sp = 0;

  float64x2_t p0 = {x0, y0};
  float64x2_t p1 = {x1, y1};
  float64x2_t p2 = {x2, y2};
  float64x2_t p3 = {x3, y3};
  int depth = start_depth;
  const float64x2_t vhalf = vdupq_n_f64(0.5);
  const float64x2_t v2 = vdupq_n_f64(2.0);
  const float64x2_t v3 = vdupq_n_f64(3.0);

  // Check once at root if convex hull is strictly inside clip (true for ~95% of curves).
  const float64x2_t rlo = vminq_f64(vminq_f64(p0, p1), vminq_f64(p2, p3));
  const float64x2_t rhi = vmaxq_f64(vmaxq_f64(p0, p1), vmaxq_f64(p2, p3));
  if (vgetq_lane_f64(rhi, 1) < cy0 || vgetq_lane_f64(rlo, 1) >= cy1 ||
      vgetq_lane_f64(rlo, 0) >= cx1 || vgetq_lane_f64(rhi, 0) <= cx0) {
    if (FL_UNLIKELY(--s->remaining < 0)) return -2;
    return fl_bezier_emit(s, x3, y3);
  }
  const int fully_inside =
      vgetq_lane_f64(rlo, 0) > cx0 && vgetq_lane_f64(rhi, 0) < cx1 &&
      vgetq_lane_f64(rlo, 1) >= cy0 && vgetq_lane_f64(rhi, 1) < cy1;

  if (fully_inside) {
    for (;;) {
      if (FL_UNLIKELY(--s->remaining < 0)) return -2;
      int emit_now = (depth >= 10);
      if (!emit_now) {
        const float64x2_t d1v = vsubq_f64(vmulq_f64(v3, p1), vaddq_f64(vmulq_f64(v2, p0), p3));
        const float64x2_t d2v = vsubq_f64(vmulq_f64(v3, p2), vaddq_f64(p0, vmulq_f64(v2, p3)));
        const float64x2_t d12 = vpaddq_f64(vmulq_f64(d1v, d1v), vmulq_f64(d2v, d2v));
        const double d1 = vgetq_lane_f64(d12, 0);
        const double d2 = vgetq_lane_f64(d12, 1);
        if (d1 <= limit_sq && d2 <= limit_sq) {
          emit_now = 1;
        } else if (FL_UNLIKELY(!fl_isfinite(d1) || !fl_isfinite(d2))) {
          return -2;
        }
      }
      if (emit_now) {
        const int res = fl_bezier_emit(s, vgetq_lane_f64(p3, 0), vgetq_lane_f64(p3, 1));
        if (FL_UNLIKELY(res)) return res;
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
      stk[sp++] = (FLCubicItem){m, p123, p23, p3, depth + 1};
      p1 = p01; p2 = p012; p3 = m;
      depth++;
    }
  }

  for (;;) {
    if (FL_UNLIKELY(--s->remaining < 0)) return -2;
    int emit_now = (depth >= 10);
    if (!emit_now) {
      const float64x2_t lo = vminq_f64(vminq_f64(p0, p1), vminq_f64(p2, p3));
      const float64x2_t hi = vmaxq_f64(vmaxq_f64(p0, p1), vmaxq_f64(p2, p3));
      if (vgetq_lane_f64(hi, 1) < cy0 || vgetq_lane_f64(lo, 1) >= cy1 ||
          vgetq_lane_f64(lo, 0) >= cx1 || vgetq_lane_f64(hi, 0) <= cx0) {
        emit_now = 1;
      } else {
        const float64x2_t d1v = vsubq_f64(vmulq_f64(v3, p1), vaddq_f64(vmulq_f64(v2, p0), p3));
        const float64x2_t d2v = vsubq_f64(vmulq_f64(v3, p2), vaddq_f64(p0, vmulq_f64(v2, p3)));
        const float64x2_t d12 = vpaddq_f64(vmulq_f64(d1v, d1v), vmulq_f64(d2v, d2v));
        const double d1 = vgetq_lane_f64(d12, 0);
        const double d2 = vgetq_lane_f64(d12, 1);
        if (d1 <= limit_sq && d2 <= limit_sq) {
          emit_now = 1;
        } else if (FL_UNLIKELY(!fl_isfinite(d1) || !fl_isfinite(d2))) {
          return -2;
        }
      }
    }
    if (emit_now) {
      const int res = fl_bezier_emit(s, vgetq_lane_f64(p3, 0), vgetq_lane_f64(p3, 1));
      if (FL_UNLIKELY(res)) return res;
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
    stk[sp++] = (FLCubicItem){m, p123, p23, p3, depth + 1};
    p1 = p01; p2 = p012; p3 = m;
    depth++;
  }
#else
  typedef struct {
    double x0, y0, x1, y1, x2, y2, x3, y3;
    int depth;
  } FLCubicItem;
  FLCubicItem stk[12];
  int sp = 0;
  int depth = start_depth;

  for (;;) {
    if (FL_UNLIKELY(--s->remaining < 0)) return -2;
    int emit_now = (depth >= 10);
    if (!emit_now) {
      double minx = x0 < x1 ? x0 : x1, maxx = x0 > x1 ? x0 : x1;
      double miny = y0 < y1 ? y0 : y1, maxy = y0 > y1 ? y0 : y1;
      if (x2 < minx) minx = x2; if (x2 > maxx) maxx = x2;
      if (x3 < minx) minx = x3; if (x3 > maxx) maxx = x3;
      if (y2 < miny) miny = y2; if (y2 > maxy) maxy = y2;
      if (y3 < miny) miny = y3; if (y3 > maxy) maxy = y3;
      if (maxy < cy0 || miny >= cy1 || minx >= cx1 || maxx <= cx0) {
        emit_now = 1;
      } else {
        const double dx1 = 3.0 * x1 - (2.0 * x0 + x3);
        const double dy1 = 3.0 * y1 - (2.0 * y0 + y3);
        const double dx2 = 3.0 * x2 - (x0 + 2.0 * x3);
        const double dy2 = 3.0 * y2 - (y0 + 2.0 * y3);
        const double d1 = dx1 * dx1 + dy1 * dy1;
        const double d2 = dx2 * dx2 + dy2 * dy2;
        if (FL_UNLIKELY(!fl_isfinite(d1) || !fl_isfinite(d2))) return -2;
        if (d1 <= limit_sq && d2 <= limit_sq) emit_now = 1;
      }
    }
    if (emit_now) {
      const int res = fl_bezier_emit(s, x3, y3);
      if (FL_UNLIKELY(res)) return res;
      if (sp == 0) return 0;
      --sp;
      x0 = stk[sp].x0; y0 = stk[sp].y0;
      x1 = stk[sp].x1; y1 = stk[sp].y1;
      x2 = stk[sp].x2; y2 = stk[sp].y2;
      x3 = stk[sp].x3; y3 = stk[sp].y3;
      depth = stk[sp].depth;
      continue;
    }
    const double x01 = (x0 + x1) * 0.5, y01 = (y0 + y1) * 0.5;
    const double x12 = (x1 + x2) * 0.5, y12 = (y1 + y2) * 0.5;
    const double x23 = (x2 + x3) * 0.5, y23 = (y2 + y3) * 0.5;
    const double x012 = (x01 + x12) * 0.5, y012 = (y01 + y12) * 0.5;
    const double x123 = (x12 + x23) * 0.5, y123 = (y12 + y23) * 0.5;
    const double mx = (x012 + x123) * 0.5, my = (y012 + y123) * 0.5;
    stk[sp++] = (FLCubicItem){mx, my, x123, y123, x23, y23, x3, y3, depth + 1};
    x1 = x01; y1 = y01; x2 = x012; y2 = y012; x3 = mx; y3 = my;
    depth++;
  }
#endif
}

#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
// Match fl_fixed after the affine result has been rounded to float. Scaling
// by 256 is exact, and FCVTAS rounds halfway cases away from zero.
static inline int32x2_t fl_fixed_pair(float32x2_t v) {
  const uint32x2_t finite = vcale_f32(v, vdup_n_f32(FLT_MAX));
  v = vbsl_f32(finite, v, vdup_n_f32(0));
  v = vmax_f32(vmin_f32(v, vdup_n_f32(1048576.0f)), vdup_n_f32(-1048576.0f));
  return vcvta_s32_f32(vmul_f32(v, vdup_n_f32(256.0f)));
}
#endif

static inline void fl_xform_contour_to_fixed(
    const float *x, const float *y, int a, int b,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t *out_x, int32_t *out_y,
    int32_t *min_x, int32_t *max_x, int32_t *min_y, int32_t *max_y) {
  int i = a;
  int32_t mnx = *min_x, mxx = *max_x, mny = *min_y, mxy = *max_y;
#if defined(__aarch64__) && (defined(__ARM_NEON) || defined(__ARM_NEON__))
  const float64x2_t vma = vdupq_n_f64(ma), vmb = vdupq_n_f64(mb);
  const float64x2_t vmc = vdupq_n_f64(mc), vmd = vdupq_n_f64(md);
  const float64x2_t vmtx = vdupq_n_f64(mtx), vmty = vdupq_n_f64(mty);
  int32x2_t minx = vdup_n_s32(mnx), maxx = vdup_n_s32(mxx);
  int32x2_t miny = vdup_n_s32(mny), maxy = vdup_n_s32(mxy);
  for (; i <= b - 2; i += 2) {
    const float64x2_t vlx = vcvt_f64_f32(vld1_f32(x + i));
    const float64x2_t vly = vcvt_f64_f32(vld1_f32(y + i));
    const float64x2_t vtx = vaddq_f64(vaddq_f64(vmulq_f64(vma, vlx), vmulq_f64(vmc, vly)), vmtx);
    const float64x2_t vty = vaddq_f64(vaddq_f64(vmulq_f64(vmb, vlx), vmulq_f64(vmd, vly)), vmty);
    const float32x2_t f32x = vcvt_f32_f64(vtx);
    const float32x2_t f32y = vcvt_f32_f64(vty);
    const int32x2_t ix = fl_fixed_pair(f32x);
    const int32x2_t iy = fl_fixed_pair(f32y);
    vst1_s32(out_x + i, ix);
    vst1_s32(out_y + i, iy);
    minx = vmin_s32(minx, ix); maxx = vmax_s32(maxx, ix);
    miny = vmin_s32(miny, iy); maxy = vmax_s32(maxy, iy);
  }
  mnx = vminv_s32(minx); mxx = vmaxv_s32(maxx);
  mny = vminv_s32(miny); mxy = vmaxv_s32(maxy);
#endif
  for (; i < b; ++i) {
    const double lx = (double)x[i], ly = (double)y[i];
    const float fx = (float)(ma * lx + mc * ly + mtx);
    const float fy = (float)(mb * lx + md * ly + mty);
    const int32_t ix = fl_fixed((double)fx), iy = fl_fixed((double)fy);
    out_x[i] = ix; out_y[i] = iy;
    if (ix < mnx) mnx = ix; if (ix > mxx) mxx = ix;
    if (iy < mny) mny = iy; if (iy > mxy) mxy = iy;
  }
  *min_x = mnx; *max_x = mxx; *min_y = mny; *max_y = mxy;
}

// Single-call fused Bézier flatten -> dense coverage edges -> solid fill.
// Eliminates PolyPath vertex arrays and RleSpans for non-retained fills.
FL_EXPORT int32_t fl_bezier_fill_solid(
    void *state, const float *pts, int32_t count, int32_t closing_curve,
    double ma, double mb, double mc, double md, double mtx, double mty,
    double flatness_sq, int32_t odd,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  FLDense *r = state;
  if (!r || !pts || !dst || dst_len <= 0 || stride <= 0 || count < 1 ||
      count > 128 || x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 ||
      x0 >= x1 || y0 >= y1 || !fl_isfinite(ma) || !fl_isfinite(mb) ||
      !fl_isfinite(mc) || !fl_isfinite(md) || !fl_isfinite(mtx) ||
      !fl_isfinite(mty) || !fl_isfinite(flatness_sq) || flatness_sq < 0.0) {
    return -2;
  }
  const int32_t pt_floats = count * 6;
  for (int32_t i = 0; i < pt_floats; ++i) {
    uint32_t bits;
    memcpy(&bits, pts + i, 4);
    if (FL_UNLIKELY((bits & 0x7F800000u) == 0x7F800000u)) return -2;
  }
  if (!color) return 0;

  const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_BEZIER_SOLID]++;
  const int64_t t0 = do_time ? fl_now_ns() : 0;

  // Transform anchors + handles once & compute tight transformed convex-hull bbox.
  double tax[128], tay[128], tix[128], tiy[128], tox[128], toy[128];
  uint8_t has_in[128], has_out[128];
  double hminx = 1e300, hmaxx = -1e300, hminy = 1e300, hmaxy = -1e300;
  for (int v = 0; v < count; ++v) {
    const int p = v * 6;
    const double ax = (double)pts[p], ay = (double)pts[p + 1];
    const double tx = ma * ax + mc * ay + mtx;
    const double ty = mb * ax + md * ay + mty;
    if (FL_UNLIKELY(!fl_isfinite(tx) || !fl_isfinite(ty))) return -2;
    tax[v] = tx; tay[v] = ty;
    if (tx < hminx) hminx = tx; if (tx > hmaxx) hmaxx = tx;
    if (ty < hminy) hminy = ty; if (ty > hmaxy) hmaxy = ty;
    const double ix = (double)pts[p + 2], iy = (double)pts[p + 3];
    if (fl_fabs(ix) > 1e-4 || fl_fabs(iy) > 1e-4) {
      const double cx = tx + ma * ix + mc * iy;
      const double cy = ty + mb * ix + md * iy;
      if (FL_UNLIKELY(!fl_isfinite(cx) || !fl_isfinite(cy))) return -2;
      tix[v] = cx; tiy[v] = cy; has_in[v] = 1;
      if (cx < hminx) hminx = cx; if (cx > hmaxx) hmaxx = cx;
      if (cy < hminy) hminy = cy; if (cy > hmaxy) hmaxy = cy;
    } else {
      tix[v] = tx; tiy[v] = ty; has_in[v] = 0;
    }
    const double ox = (double)pts[p + 4], oy = (double)pts[p + 5];
    if (fl_fabs(ox) > 1e-4 || fl_fabs(oy) > 1e-4) {
      const double cx = tx + ma * ox + mc * oy;
      const double cy = ty + mb * ox + md * oy;
      if (FL_UNLIKELY(!fl_isfinite(cx) || !fl_isfinite(cy))) return -2;
      tox[v] = cx; toy[v] = cy; has_out[v] = 1;
      if (cx < hminx) hminx = cx; if (cx > hmaxx) hmaxx = cx;
      if (cy < hminy) hminy = cy; if (cy > hmaxy) hmaxy = cy;
    } else {
      tox[v] = tx; toy[v] = ty; has_out[v] = 0;
    }
  }
  const int32_t bx0 = (fl_fixed(hminx) >> 8) - 1;
  const int32_t by0 = (fl_fixed(hminy) >> 8) - 1;
  const int32_t bx1 = (fl_fixed(hmaxx) >> 8) + 2;
  const int32_t by1 = (fl_fixed(hmaxy) >> 8) + 2;
  if (bx0 > x0) x0 = bx0;
  if (by0 > y0) y0 = by0;
  if (bx1 < x1) x1 = bx1;
  if (by1 < y1) y1 = by1;
  if (x0 >= x1 || y0 >= y1) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (fl_now_ns() - t0);
    return 0;
  }
  const int32_t w = x1 - x0, h = y1 - y0;
  if ((size_t)w * (size_t)h > 262144 || !fl_dense_reserve(r, w, h)) return -2;

  fl_dense_prepare_run(r, x0, y0, x1, y1, NULL, 0);
  FLBezierEdgeSink sink = {r, 0.0f, 0.0f, 0, 0, 0, 0, 0, 8192};
  if (fl_bezier_emit(&sink, tax[0], tay[0])) {
    return -2;
  }
  const int limit = closing_curve ? count : count - 1;
  for (int step = 1; step <= limit; ++step) {
    const int pv = step - 1, kv = (step == count) ? 0 : step;
    int res;
    if (!has_out[pv] && !has_in[kv]) {
      res = fl_bezier_emit(&sink, tax[kv], tay[kv]);
    } else {
      res = fl_bezier_cubic_to_edge(
          &sink,
          tax[pv], tay[pv],
          tox[pv], toy[pv],
          tix[kv], tiy[kv],
          tax[kv], tay[kv],
          flatness_sq, 0);
    }
    if (res) return -2;
  }
  if (sink.has_last) {
    fl_edge(r, sink.cur_ix, sink.cur_iy, sink.start_ix, sink.start_iy);
  }
  const int64_t t1 = do_time ? fl_now_ns() : 0;
  if (FL_UNLIKELY(r->prof != NULL)) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
    fl_dense_record_stats(r, odd);
    if ((color >> 24) == 255) r->prof[FL_PROF_OPAQUE_SWEEP_CALLS]++;
    else r->prof[FL_PROF_TRANSLUCENT_SWEEP_CALLS]++;
  }
  const int64_t t2 = do_time ? fl_now_ns() : 0;
  fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                              stride, color);
  if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
  return 0;
}

// Single-call local-space polyline affine transform -> dense 24.8 edges ->
// solid fill. Eliminates Dart-side PolyPath.appendTransformed() copies for
// static fill leaves drawn under animated parent transforms.
FL_EXPORT int32_t fl_dense_raster_solid_xform_borrowed(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t vertices, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  FLDense *r = state;
  if (!r || !x || !y || !start || !end || !dst || dst_len <= 0 ||
      vertices < 2 || vertices > 1024 || contours < 1 || contours > 128 ||
      x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 || x0 >= x1 || y0 >= y1 ||
      x1 - x0 > 512 || y1 - y0 > 512 || stride <= 0 ||
      !fl_isfinite(ma) || !fl_isfinite(mb) || !fl_isfinite(mc) ||
      !fl_isfinite(md) || !fl_isfinite(mtx) || !fl_isfinite(mty)) {
    return -2;
  }
  const int orig_w = x1 - x0, orig_h = y1 - y0;
  if (vertices * (orig_w + orig_h + 4) + orig_w * orig_h > 524288 ||
      (size_t)orig_w * orig_h > r->cell_cap ||
      (size_t)((orig_w + 63) / 64) * orig_h > r->used_cap) {
    return -2;
  }
  int previous = 0;
  for (int i = 0; i < contours; ++i) {
    if (start[i] < previous || end[i] < start[i] || end[i] > vertices) {
      return -2;
    }
    previous = end[i];
  }
  if (!color) return 0;

  const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_XFORM_SOLID]++;
  const int64_t t0 = do_time ? fl_now_ns() : 0;

  // NEON transform all contour vertices & tighten bbox to exact vertex hull.
  int32_t vx[1024], vy[1024];
  int32_t mnx = 0x7fffffff, mxx = -0x7fffffff;
  int32_t mny = 0x7fffffff, mxy = -0x7fffffff;
  for (int k = 0; k < contours; ++k) {
    const int a = start[k], b = end[k];
    if (b - a < 2) continue;
    fl_xform_contour_to_fixed(x, y, a, b, ma, mb, mc, md, mtx, mty,
                              vx, vy, &mnx, &mxx, &mny, &mxy);
  }
  if (mnx > mxx) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (fl_now_ns() - t0);
    return 0;
  }
  const int32_t tx0 = mnx >> 8, ty0 = mny >> 8;
  const int32_t tx1 = (mxx >> 8) + 1, ty1 = (mxy >> 8) + 1;
  if (tx0 > x0) x0 = tx0;
  if (ty0 > y0) y0 = ty0;
  if (tx1 < x1) x1 = tx1;
  if (ty1 < y1) y1 = ty1;
  if (x0 >= x1 || y0 >= y1) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (fl_now_ns() - t0);
    return 0;
  }

  fl_dense_prepare_run(r, x0, y0, x1, y1, NULL, 0);
  fl_fixed_edges(r, vx, vy, start, end, contours, tx0, ty0, tx1, ty1);
  const int64_t t1 = do_time ? fl_now_ns() : 0;
  if (FL_UNLIKELY(r->prof != NULL)) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
    fl_dense_record_stats(r, odd);
    if ((color >> 24) == 255) r->prof[FL_PROF_OPAQUE_SWEEP_CALLS]++;
    else r->prof[FL_PROF_TRANSLUCENT_SWEEP_CALLS]++;
  }
  const int64_t t2 = do_time ? fl_now_ns() : 0;
  fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                              stride, color);
  if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
  return 0;
}

// Internal helper called by fused stroke-to-solid in fastlottie_geometry.c.
// Transforms up to 8192 expanded stroke vertices directly into 24.8 edges and
// sweeps directly into dst without a Dart intermediate PolyPath copy.
FL_EXPORT int32_t fl_dense_raster_solid_xform_unbounded(
    void *state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color) {
  FLDense *r = state;
  if (!r || !x || !y || !start || !end || !dst || dst_len <= 0 ||
      contours < 1 || x0 < 0 || y0 < 0 || x1 > 65535 || y1 > 65535 ||
      x0 >= x1 || y0 >= y1 || stride <= 0 ||
      !fl_isfinite(ma) || !fl_isfinite(mb) || !fl_isfinite(mc) ||
      !fl_isfinite(md) || !fl_isfinite(mtx) || !fl_isfinite(mty)) {
    return -2;
  }
  if (!color) return 0;

  const int do_time = FL_UNLIKELY(r->prof != NULL) && (r->prof[FL_PROF_FLAGS] & 1);
  if (FL_UNLIKELY(r->prof != NULL)) r->prof[FL_PROF_CALLS_SOLID_BORROWED]++;
  const int64_t t0 = do_time ? fl_now_ns() : 0;

  int32_t max_end = 0;
  for (int k = 0; k < contours; ++k) {
    if (end[k] > max_end) max_end = end[k];
  }

  if (max_end <= 2048) {
    int32_t vx[2048], vy[2048];
    int32_t mnx = 0x7fffffff, mxx = -0x7fffffff;
    int32_t mny = 0x7fffffff, mxy = -0x7fffffff;
    for (int k = 0; k < contours; ++k) {
      const int a = start[k], b = end[k];
      if (a < 0 || b - a < 2) continue;
      fl_xform_contour_to_fixed(x, y, a, b, ma, mb, mc, md, mtx, mty,
                                vx, vy, &mnx, &mxx, &mny, &mxy);
    }
    if (mnx > mxx) {
      if (do_time) r->prof[FL_PROF_EDGE_NS] += (fl_now_ns() - t0);
      return 0;
    }
    const int32_t tx0 = mnx >> 8, ty0 = mny >> 8;
    const int32_t tx1 = (mxx >> 8) + 1, ty1 = (mxy >> 8) + 1;
    if (tx0 > x0) x0 = tx0;
    if (ty0 > y0) y0 = ty0;
    if (tx1 < x1) x1 = tx1;
    if (ty1 < y1) y1 = ty1;
    if (x0 >= x1 || y0 >= y1) {
      if (do_time) r->prof[FL_PROF_EDGE_NS] += (fl_now_ns() - t0);
      return 0;
    }
    const int32_t w = x1 - x0, h = y1 - y0;
    if ((size_t)w * (size_t)h > 262144 || !fl_dense_reserve(r, w, h)) return -2;

    fl_dense_prepare_run(r, x0, y0, x1, y1, NULL, 0);
    fl_fixed_edges(r, vx, vy, start, end, contours, tx0, ty0, tx1, ty1);
  } else {
    const int32_t w = x1 - x0, h = y1 - y0;
    if ((size_t)w * (size_t)h > 262144 || !fl_dense_reserve(r, w, h)) return -2;
    fl_dense_prepare_run(r, x0, y0, x1, y1, NULL, 0);
    for (int k = 0; k < contours; ++k) {
      const int a = start[k], b = end[k];
      if (a < 0 || b - a < 2) continue;
      double lx = (double)x[a], ly = (double)y[a];
      float fx = (float)(ma * lx + mc * ly + mtx);
      float fy = (float)(mb * lx + md * ly + mty);
      int sx = fl_fixed((double)fx), sy = fl_fixed((double)fy);
      int ax = sx, ay = sy;
      for (int i = a + 1; i < b; ++i) {
        lx = (double)x[i];
        ly = (double)y[i];
        fx = (float)(ma * lx + mc * ly + mtx);
        fy = (float)(mb * lx + md * ly + mty);
        const int bx = fl_fixed((double)fx), by = fl_fixed((double)fy);
        fl_edge(r, ax, ay, bx, by);
        ax = bx;
        ay = by;
      }
      fl_edge(r, ax, ay, sx, sy);
    }
  }
  const int64_t t1 = do_time ? fl_now_ns() : 0;
  if (FL_UNLIKELY(r->prof != NULL)) {
    if (do_time) r->prof[FL_PROF_EDGE_NS] += (t1 - t0);
    fl_dense_record_stats(r, odd);
    if ((color >> 24) == 255) r->prof[FL_PROF_OPAQUE_SWEEP_CALLS]++;
    else r->prof[FL_PROF_TRANSLUCENT_SWEEP_CALLS]++;
  }
  const int64_t t2 = do_time ? fl_now_ns() : 0;
  fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                              stride, color);
  if (do_time) r->prof[FL_PROF_SWEEP_NS] += (fl_now_ns() - t2);
  return 0;
}

// --- Bit-Exact Back-to-Front SRC_OVER Masked Sweep (Dirty 8x8 Tiles) ---
// Sweeps directly into dst strictly inside dirty 8x8 tiles, preserving exact
// painter's order (100% bit-exact with fl_dense_sweep_solid_direct) while
// using AOT-specialized opaque NEON stores and branchless span masking.

static inline uint64_t fl_bit_range64_cov(int lo, int hi) {
  const int count = hi - lo + 1;
  const uint64_t ones = (count >= 64) ? ~UINT64_C(0) : ((UINT64_C(1) << count) - 1u);
  return ones << lo;
}

static inline int fl_bit_test64(const uint64_t *row, int32_t tx8) {
  return (int)((row[tx8 >> 6] >> (tx8 & 63)) & 1u);
}

static inline void fl_store_opaque_masked_span(
    uint32_t *dst_row, int32_t x0, int32_t x1, uint32_t color,
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    uint32x4_t val4,
#elif defined(__SSE2__) || defined(_M_X64)
    __m128i val4,
#elif defined(__wasm_simd128__)
    v128_t val4,
#endif
    const uint64_t *act_row, int32_t active_words) {
  if (x0 >= x1) return;
  const int32_t t0 = x0 >> 3;
  const int32_t t1 = (x1 - 1) >> 3;
  if (active_words == 1) {
    const uint64_t span_mask = fl_bit_range64_cov(t0, t1);
    uint64_t m = act_row[0] & span_mask;
    if (!m) return;
    if (m == span_mask) {
      fl_store_opaque_neon(dst_row + x0, x1 - x0, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
          , val4
#endif
      );
      return;
    }
    while (m) {
      const int32_t s = fl_ctz(m);
      const uint64_t inv = ~(m >> s);
      const int32_t run_t = inv ? fl_ctz(inv) : (64 - s);
      const int32_t e = s + run_t;
      m &= ~fl_bit_range64_cov(s, e - 1);
      const int32_t px0 = (s << 3) > x0 ? (s << 3) : x0;
      const int32_t px1 = (e << 3) < x1 ? (e << 3) : x1;
      if (px0 < px1) {
        fl_store_opaque_neon(dst_row + px0, px1 - px0, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
            , val4
#endif
        );
      }
    }
    return;
  }
  int32_t t = t0;
  while (t <= t1) {
    if (!fl_bit_test64(act_row, t)) { t++; continue; }
    int32_t e = t + 1;
    while (e <= t1 && fl_bit_test64(act_row, e)) e++;
    const int32_t px0 = (t << 3) > x0 ? (t << 3) : x0;
    const int32_t px1 = (e << 3) < x1 ? (e << 3) : x1;
    if (px0 < px1) {
      fl_store_opaque_neon(dst_row + px0, px1 - px0, color
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
          , val4
#endif
      );
    }
    t = e;
  }
}

static inline void fl_src_over_masked_span(
    uint32_t *dst_row, int32_t x0, int32_t x1, uint32_t eff_color,
    const uint64_t *act_row, int32_t active_words) {
  if (x0 >= x1 || !eff_color) return;
  const int32_t t0 = x0 >> 3;
  const int32_t t1 = (x1 - 1) >> 3;
  if (active_words == 1) {
    const uint64_t span_mask = fl_bit_range64_cov(t0, t1);
    uint64_t m = act_row[0] & span_mask;
    if (!m) return;
    if (m == span_mask) {
      fl_blend_solid_row(dst_row + x0, x1 - x0, eff_color);
      return;
    }
    while (m) {
      const int32_t s = fl_ctz(m);
      const uint64_t inv = ~(m >> s);
      const int32_t run_t = inv ? fl_ctz(inv) : (64 - s);
      const int32_t e = s + run_t;
      m &= ~fl_bit_range64_cov(s, e - 1);
      const int32_t px0 = (s << 3) > x0 ? (s << 3) : x0;
      const int32_t px1 = (e << 3) < x1 ? (e << 3) : x1;
      if (px0 < px1) fl_blend_solid_row(dst_row + px0, px1 - px0, eff_color);
    }
    return;
  }
  int32_t t = t0;
  while (t <= t1) {
    if (!fl_bit_test64(act_row, t)) { t++; continue; }
    int32_t e = t + 1;
    while (e <= t1 && fl_bit_test64(act_row, e)) e++;
    const int32_t px0 = (t << 3) > x0 ? (t << 3) : x0;
    const int32_t px1 = (e << 3) < x1 ? (e << 3) : x1;
    if (px0 < px1) fl_blend_solid_row(dst_row + px0, px1 - px0, eff_color);
    t = e;
  }
}

static void fl_dense_sweep_src_over_masked(
    FLDense *r, int32_t odd,
    uint32_t *dst, int32_t dst_len,
    int32_t origin_x, int32_t origin_y, int32_t stride, uint32_t color,
    const uint64_t *active_bits, int32_t active_words) {
  if (r->ymax < r->ymin) { r->used_dirty = 0; return; }
  if (!color) return;
  const int32_t x0 = r->x0, x1 = r->x1, y0 = r->y0;
  const uint64_t shape_xmask =
      (active_words == 1) ? fl_bit_range64_cov(x0 >> 3, (x1 - 1) >> 3) : 0;
  const int fast_x = (x0 >= origin_x && (x1 - origin_x) <= stride);
  const int fast_y = (r->ymin >= origin_y &&
                      (int64_t)(r->ymax - origin_y) * stride + (x1 - origin_x) <= dst_len);
  const int fast_bounds = fast_x && fast_y;
  int cleared_all = 1;

  if (!odd && fast_bounds && (color >> 24) == 255) {
    // AOT-specialized opaque NonZero masked sweep (branchless NEON + fast edge AA).
    const uint32_t c_rb = color & 0x00FF00FFu;
    const uint32_t c_ag = (color >> 8) & 0x00FF00FFu;
#if defined(__ARM_NEON) || defined(__ARM_NEON__)
    const uint32x4_t val4 = vdupq_n_u32(color);
#elif defined(__SSE2__) || defined(_M_X64)
    const __m128i val4 = _mm_set1_epi32((int)color);
#elif defined(__wasm_simd128__)
    const v128_t val4 = wasm_i32x4_splat((int32_t)color);
#endif
    for (int32_t y = r->ymin; y <= r->ymax; ++y) {
      const uint64_t *act_row = active_bits + (size_t)(y >> 3) * active_words;
      if (active_words == 1 && (act_row[0] & shape_xmask) == 0) {
        cleared_all = 0;
        continue;
      }
      const size_t j = (size_t)(y - y0);
      uint64_t *mask = r->used + j * r->words;
      FLCell *cells = r->cells + j * r->w;
      uint32_t *const dst_row = dst + (int64_t)(y - origin_y) * stride - origin_x;
      int64_t cover = 0;
      int32_t prev = x0;
      for (int w = 0; w < r->words; ++w) {
        uint64_t bits = mask[w];
        if (!bits) continue;
        mask[w] = 0;
        const int32_t base = w * 64;
        while (bits) {
          const int32_t ix = base + fl_ctz(bits);
          bits &= bits - 1;
          const int32_t x = x0 + ix;
          if (x > prev && cover) {
            const int64_t cov = cover < 0 ? -cover : cover;
            if (cov >= 256) {
              fl_store_opaque_masked_span(dst_row, prev, x, color,
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
                  val4,
#endif
                  act_row, active_words);
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              fl_src_over_masked_span(dst_row, prev, x, rb | ag, act_row, active_words);
            }
          }
          const int32_t cc = cells[ix].cover, ca = cells[ix].area;
          cells[ix].cover = 0;
          cells[ix].area = 0;
          cover += cc;
          if (fl_bit_test64(act_row, x >> 3)) {
            const int cov = fl_cov(cover * 512 - ca, 0);
            if (cov >= 256) {
              dst_row[x] = color;
            } else if (cov > 0) {
              const uint32_t f = (uint32_t)cov;
              const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
              const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
              const uint32_t src = rb | ag;
              const uint32_t d = dst_row[x];
              if (!d) {
                dst_row[x] = src;
              } else {
                const uint32_t inv = 255u - (src >> 24);
                uint32_t drb0 = (d & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t drb = ((drb0 + ((drb0 >> 8) & 0x00FF00FFu)) >> 8) & 0x00FF00FFu;
                uint32_t dag0 = ((d >> 8) & 0x00FF00FFu) * inv + 0x00800080u;
                uint32_t dag = (dag0 + ((dag0 >> 8) & 0x00FF00FFu)) & 0xFF00FF00u;
                dst_row[x] = src + (drb | dag);
              }
            }
          }
          prev = x + 1;
        }
      }
      if (prev < x1 && cover) {
        const int64_t cov = cover < 0 ? -cover : cover;
        if (cov >= 256) {
          fl_store_opaque_masked_span(dst_row, prev, x1, color,
#if defined(__ARM_NEON) || defined(__ARM_NEON__) || defined(__SSE2__) || defined(_M_X64) || defined(__wasm_simd128__)
              val4,
#endif
              act_row, active_words);
        } else if (cov > 0) {
          const uint32_t f = (uint32_t)cov;
          const uint32_t rb = (((c_rb * f) + 0x00800080u) >> 8) & 0x00FF00FFu;
          const uint32_t ag = ((c_ag * f) + 0x00800080u) & 0xFF00FF00u;
          fl_src_over_masked_span(dst_row, prev, x1, rb | ag, act_row, active_words);
        }
      }
    }
    if (cleared_all) r->used_dirty = 0;
    return;
  }

  for (int32_t y = r->ymin; y <= r->ymax; ++y) {
    const int32_t dy = y - origin_y;
    if (dy < 0) { cleared_all = 0; continue; }
    const int64_t row_off = (int64_t)dy * stride - origin_x;
    if (row_off + x0 < 0 || row_off + x1 > dst_len) { cleared_all = 0; continue; }
    const uint64_t *act_row = active_bits + (size_t)(y >> 3) * active_words;
    if (active_words == 1 && (act_row[0] & shape_xmask) == 0) { cleared_all = 0; continue; }

    const size_t j = (size_t)(y - y0);
    uint64_t *mask = r->used + j * r->words;
    FLCell *cells = r->cells + j * r->w;
    uint32_t *dst_row = dst + row_off;
    int64_t cover = 0;
    int32_t prev = x0;
    for (int w = 0; w < r->words; ++w) {
      uint64_t bits = mask[w];
      if (!bits) continue;
      mask[w] = 0;
      const int32_t base = w * 64;
      while (bits) {
        const int bit = fl_ctz(bits);
        bits &= bits - 1;
        const int32_t ix = base + bit;
        const int32_t x = x0 + ix;
        if (x > prev && cover) {
          const int gap_cov = fl_cov(cover * 512, odd);
          if (gap_cov) {
            const uint32_t eff = gap_cov == 256 ? color : fl_scale_premul(color, (uint32_t)gap_cov);
            fl_src_over_masked_span(dst_row, prev, x, eff, act_row, active_words);
          }
        }
        const int32_t cc = cells[ix].cover, ca = cells[ix].area;
        cells[ix].cover = 0;
        cells[ix].area = 0;
        cover += cc;
        const int cell_cov = fl_cov(cover * 512 - ca, odd);
        if (cell_cov && fl_bit_test64(act_row, x >> 3)) {
          const uint32_t eff = cell_cov == 256 ? color : fl_scale_premul(color, (uint32_t)cell_cov);
          if (eff) dst_row[x] = fl_src_over(eff, dst_row[x]);
        }
        prev = x + 1;
      }
    }
    if (prev < x1 && cover) {
      const int gap_cov = fl_cov(cover * 512, odd);
      if (gap_cov) {
        const uint32_t eff = gap_cov == 256 ? color : fl_scale_premul(color, (uint32_t)gap_cov);
        fl_src_over_masked_span(dst_row, prev, x1, eff, act_row, active_words);
      }
    }
  }
  if (cleared_all) r->used_dirty = 0;
}

FL_EXPORT int32_t fl_dense_exec_poly_xform(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    double ma, double mb, double mc, double md, double mtx, double mty,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time) {
  FLDense *r = dense_state;
  if (x0 >= x1 || y0 >= y1) return 0;

  int32_t max_end = 0;
  for (int k = 0; k < contours; ++k) {
    if (start[k] < 0 || end[k] < start[k]) return -2;
    if (end[k] > max_end) max_end = end[k];
  }
  if (max_end <= 4096 && fl_dense_ensure_xform(r, max_end)) {
    const int64_t t_pre = do_time ? fl_now_ns() : 0;
    int32_t *vx = r->xform_vx;
    int32_t *vy = r->xform_vy;
    int32_t mnx = 0x7fffffff, mxx = -0x7fffffff;
    int32_t mny = 0x7fffffff, mxy = -0x7fffffff;
    for (int k = 0; k < contours; ++k) {
      const int a = start[k], b = end[k];
      if (a < 0 || b - a < 2) continue;
      fl_xform_contour_to_fixed(x, y, a, b, ma, mb, mc, md, mtx, mty,
                                vx, vy, &mnx, &mxx, &mny, &mxy);
    }
    if (mnx > mxx) {
      if (do_time) *out_edge_ns += (fl_now_ns() - t_pre);
      return 0;
    }
    const int32_t tx0 = mnx >> 8, ty0 = mny >> 8;
    const int32_t tx1 = (mxx >> 8) + 1, ty1 = (mxy >> 8) + 1;
    if (tx0 > x0) x0 = tx0;
    if (ty0 > y0) y0 = ty0;
    if (tx1 < x1) x1 = tx1;
    if (ty1 < y1) y1 = ty1;
    if (x0 >= x1 || y0 >= y1) {
      if (do_time) *out_edge_ns += (fl_now_ns() - t_pre);
      return 0;
    }
    if (do_time) *out_edge_ns += (fl_now_ns() - t_pre);

    const int32_t w = x1 - x0;
    int32_t strip_h = (262144 / w) & ~7;
    if (strip_h < 8) strip_h = 8;
    for (int32_t sy0 = y0; sy0 < y1; sy0 += strip_h) {
      int32_t sy1 = sy0 + strip_h;
      if (sy1 > y1) sy1 = y1;
      if (!fl_dense_reserve(r, w, sy1 - sy0)) return -2;

      const int64_t t0 = do_time ? fl_now_ns() : 0;
      fl_dense_prepare_run(r, x0, sy0, x1, sy1, NULL, 0);
      fl_fixed_edges(r, vx, vy, start, end, contours, tx0, ty0, tx1, ty1);
      const int64_t t1 = do_time ? fl_now_ns() : 0;
      if (do_time) *out_edge_ns += (t1 - t0);

      if (dirty_bits) {
        fl_dense_sweep_src_over_masked(r, odd, dst, dst_len, origin_x, origin_y,
                                       stride, color, dirty_bits, dirty_words);
      } else {
        fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                    stride, color);
      }
      if (do_time) *out_sweep_ns += (fl_now_ns() - t1);
    }
    return 0;
  }

  const int32_t w = x1 - x0;
  int32_t strip_h = (262144 / w) & ~7;
  if (strip_h < 8) strip_h = 8;

  for (int32_t sy0 = y0; sy0 < y1; sy0 += strip_h) {
    int32_t sy1 = sy0 + strip_h;
    if (sy1 > y1) sy1 = y1;
    if (!fl_dense_reserve(r, w, sy1 - sy0)) return -2;

    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_prepare_run(r, x0, sy0, x1, sy1, NULL, 0);
    for (int k = 0; k < contours; ++k) {
      const int a = start[k], b = end[k];
      if (a < 0 || b - a < 2) continue;
      double lx = (double)x[a], ly = (double)y[a];
      float fx = (float)(ma * lx + mc * ly + mtx);
      float fy = (float)(mb * lx + md * ly + mty);
      int sx = fl_fixed((double)fx), sy = fl_fixed((double)fy);
      int ax = sx, ay = sy;
      for (int i = a + 1; i < b; ++i) {
        lx = (double)x[i];
        ly = (double)y[i];
        fx = (float)(ma * lx + mc * ly + mtx);
        fy = (float)(mb * lx + md * ly + mty);
        const int bx = fl_fixed((double)fx), by = fl_fixed((double)fy);
        fl_edge(r, ax, ay, bx, by);
        ax = bx;
        ay = by;
      }
      fl_edge(r, ax, ay, sx, sy);
    }
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (do_time) *out_edge_ns += (t1 - t0);

    if (dirty_bits) {
      fl_dense_sweep_src_over_masked(r, odd, dst, dst_len, origin_x, origin_y,
                                     stride, color, dirty_bits, dirty_words);
    } else {
      fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                  stride, color);
    }
    if (do_time) *out_sweep_ns += (fl_now_ns() - t1);
  }
  return 0;
}

FL_EXPORT int32_t fl_dense_exec_poly(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time) {
  FLDense *r = dense_state;
  const int32_t w = x1 - x0;
  if (w <= 0 || y0 >= y1) return 0;
  for (int k = 0; k < contours; ++k) {
    if (start[k] < 0 || end[k] < start[k]) return -2;
  }
  int32_t strip_h = (262144 / w) & ~7;
  if (strip_h < 8) strip_h = 8;

  for (int32_t sy0 = y0; sy0 < y1; sy0 += strip_h) {
    int32_t sy1 = sy0 + strip_h;
    if (sy1 > y1) sy1 = y1;
    if (!fl_dense_reserve(r, w, sy1 - sy0)) return -2;

    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_edges_only(r, x, y, start, end, contours, x0, sy0, x1, sy1);
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (do_time) *out_edge_ns += (t1 - t0);

    if (dirty_bits) {
      fl_dense_sweep_src_over_masked(r, odd, dst, dst_len, origin_x, origin_y,
                                     stride, color, dirty_bits, dirty_words);
    } else {
      fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                  stride, color);
    }
    if (do_time) *out_sweep_ns += (fl_now_ns() - t1);
  }
  return 0;
}

FL_EXPORT int32_t fl_dense_exec_bezier(
    void *dense_state, const float *pts, int32_t count, int32_t closing_curve,
    double ma, double mb, double mc, double md, double mtx, double mty,
    double flatness_sq,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd, uint32_t color,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time) {
  FLDense *r = dense_state;
  if (x0 >= x1 || y0 >= y1 || count < 1 || count > 128) return 0;

  const int64_t t_pre = do_time ? fl_now_ns() : 0;
  double tax[128], tay[128], tix[128], tiy[128], tox[128], toy[128];
  uint8_t has_in[128], has_out[128];
  double hminx = 1e300, hmaxx = -1e300, hminy = 1e300, hmaxy = -1e300;
  for (int v = 0; v < count; ++v) {
    const int p = v * 6;
    const double ax = (double)pts[p], ay = (double)pts[p + 1];
    const double tx = ma * ax + mc * ay + mtx;
    const double ty = mb * ax + md * ay + mty;
    if (FL_UNLIKELY(!fl_isfinite(tx) || !fl_isfinite(ty))) return -2;
    tax[v] = tx; tay[v] = ty;
    if (tx < hminx) hminx = tx; if (tx > hmaxx) hmaxx = tx;
    if (ty < hminy) hminy = ty; if (ty > hmaxy) hmaxy = ty;
    const double ix = (double)pts[p + 2], iy = (double)pts[p + 3];
    if (fl_fabs(ix) > 1e-4 || fl_fabs(iy) > 1e-4) {
      const double cx = tx + ma * ix + mc * iy;
      const double cy = ty + mb * ix + md * iy;
      if (FL_UNLIKELY(!fl_isfinite(cx) || !fl_isfinite(cy))) return -2;
      tix[v] = cx; tiy[v] = cy; has_in[v] = 1;
      if (cx < hminx) hminx = cx; if (cx > hmaxx) hmaxx = cx;
      if (cy < hminy) hminy = cy; if (cy > hmaxy) hmaxy = cy;
    } else {
      tix[v] = tx; tiy[v] = ty; has_in[v] = 0;
    }
    const double ox = (double)pts[p + 4], oy = (double)pts[p + 5];
    if (fl_fabs(ox) > 1e-4 || fl_fabs(oy) > 1e-4) {
      const double cx = tx + ma * ox + mc * oy;
      const double cy = ty + mb * ox + md * oy;
      if (FL_UNLIKELY(!fl_isfinite(cx) || !fl_isfinite(cy))) return -2;
      tox[v] = cx; toy[v] = cy; has_out[v] = 1;
      if (cx < hminx) hminx = cx; if (cx > hmaxx) hmaxx = cx;
      if (cy < hminy) hminy = cy; if (cy > hmaxy) hmaxy = cy;
    } else {
      tox[v] = tx; toy[v] = ty; has_out[v] = 0;
    }
  }
  const int32_t bx0 = (fl_fixed(hminx) >> 8) - 1;
  const int32_t by0 = (fl_fixed(hminy) >> 8) - 1;
  const int32_t bx1 = (fl_fixed(hmaxx) >> 8) + 2;
  const int32_t by1 = (fl_fixed(hmaxy) >> 8) + 2;
  if (bx0 > x0) x0 = bx0;
  if (by0 > y0) y0 = by0;
  if (bx1 < x1) x1 = bx1;
  if (by1 < y1) y1 = by1;
  if (do_time) *out_edge_ns += (fl_now_ns() - t_pre);
  if (x0 >= x1 || y0 >= y1) return 0;

  const int32_t w = x1 - x0;
  int32_t strip_h = (262144 / w) & ~7;
  if (strip_h < 8) strip_h = 8;

  for (int32_t sy0 = y0; sy0 < y1; sy0 += strip_h) {
    int32_t sy1 = sy0 + strip_h;
    if (sy1 > y1) sy1 = y1;
    if (!fl_dense_reserve(r, w, sy1 - sy0)) return -2;

    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_prepare_run(r, x0, sy0, x1, sy1, NULL, 0);
    FLBezierEdgeSink sink = {r, 0.0f, 0.0f, 0, 0, 0, 0, 0, 8192};
    if (fl_bezier_emit(&sink, tax[0], tay[0])) {
      return -2;
    }
    const int limit = closing_curve ? count : count - 1;
    for (int step = 1; step <= limit; ++step) {
      const int pv = step - 1, kv = (step == count) ? 0 : step;
      int res;
      if (!has_out[pv] && !has_in[kv]) {
        res = fl_bezier_emit(&sink, tax[kv], tay[kv]);
      } else {
        res = fl_bezier_cubic_to_edge(
            &sink,
            tax[pv], tay[pv],
            tox[pv], toy[pv],
            tix[kv], tiy[kv],
            tax[kv], tay[kv],
            flatness_sq, 0);
      }
      if (res) return -2;
    }
    if (sink.has_last) {
      fl_edge(r, sink.cur_ix, sink.cur_iy, sink.start_ix, sink.start_iy);
    }
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (do_time) *out_edge_ns += (t1 - t0);

    if (dirty_bits) {
      fl_dense_sweep_src_over_masked(r, odd, dst, dst_len, origin_x, origin_y,
                                     stride, color, dirty_bits, dirty_words);
    } else {
      fl_dense_sweep_solid_direct(r, odd, dst, dst_len, origin_x, origin_y,
                                  stride, color);
    }
    if (do_time) *out_sweep_ns += (fl_now_ns() - t1);
  }
  return 0;
}

extern void fastlottie_gradient_spans_tile_v2(
    uint32_t *dst, int32_t dst_len, int32_t ox, int32_t oy, int32_t stride,
    const int32_t *spans, int32_t count, const uint32_t *lut,
    uint32_t opacity, int32_t radial, int32_t opaque_hint,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    const uint64_t *dirty_bits, int32_t dirty_words);

// Classify [x0, x1) against 8x8 dirty bitmask row:
//   0 = all clean, 1 = partial (mixed clean/dirty), 2 = all dirty.
static inline int fl_span_dirty_state(
    const uint64_t *act_row, int32_t active_words, int32_t x0, int32_t x1) {
  const int32_t t0 = x0 >> 3;
  const int32_t t1 = (x1 - 1) >> 3;
  if (FL_LIKELY(active_words == 1)) {
    const uint64_t m = fl_bit_range64_cov(t0, t1);
    const uint64_t hit = act_row[0] & m;
    if (!hit) return 0;
    return (hit == m) ? 2 : 1;
  }
  int any_dirty = 0, any_clean = 0;
  for (int32_t t = t0; t <= t1; ++t) {
    if (fl_bit_test64(act_row, t)) any_dirty = 1;
    else any_clean = 1;
    if (any_dirty && any_clean) return 1;
  }
  return any_dirty ? 2 : 0;
}

typedef struct {
  int32_t *data;
  int32_t count;
  int32_t cap;
} FLSpanVec;

static inline int fl_span_vec_grow(FLSpanVec *v, int32_t need) {
  if (FL_LIKELY(need <= v->cap)) return 1;
  int32_t next = v->cap ? v->cap * 2 : 2048;
  while (next < need) next *= 2;
  int32_t *p = (int32_t *)realloc(v->data, (size_t)next * 2 * sizeof(int32_t));
  if (!p) return 0;
  v->data = p;
  v->cap = next;
  return 1;
}

static inline void fl_span_vec_push_raw(FLSpanVec *v, uint32_t w0, uint32_t w1) {
  if (FL_UNLIKELY(v->count >= v->cap)) {
    if (!fl_span_vec_grow(v, v->count + 1)) return;
  }
  const int32_t idx = v->count++ * 2;
  v->data[idx] = (int32_t)w0;
  v->data[idx + 1] = (int32_t)w1;
}

static inline int fl_span_vec_grow_stack(FLSpanVec *v, int *is_heap, int32_t need) {
  if (FL_LIKELY(need <= v->cap)) return 1;
  int32_t next = v->cap ? v->cap * 2 : 2048;
  while (next < need) next *= 2;
  int32_t *p;
  if (*is_heap) {
    p = (int32_t *)realloc(v->data, (size_t)next * 2 * sizeof(int32_t));
  } else {
    p = (int32_t *)malloc((size_t)next * 2 * sizeof(int32_t));
    if (p && v->count > 0) {
      memcpy(p, v->data, (size_t)v->count * 2 * sizeof(int32_t));
    }
  }
  if (!p) return 0;
  v->data = p;
  v->cap = next;
  *is_heap = 1;
  return 1;
}

static inline void fl_span_vec_push_stack(FLSpanVec *v, int *is_heap, uint32_t w0, uint32_t w1) {
  if (FL_UNLIKELY(v->count >= v->cap)) {
    if (!fl_span_vec_grow_stack(v, is_heap, v->count + 1)) return;
  }
  const int32_t idx = v->count++ * 2;
  v->data[idx] = (int32_t)w0;
  v->data[idx + 1] = (int32_t)w1;
}

static inline void fl_row_span_emit(
    int32_t *row_buf, int32_t *row_n, int32_t row_cap,
    int32_t y, int32_t x, int32_t len, int32_t cov) {
  if (len <= 0 || cov <= 0) return;
  if (cov > 256) cov = 256;
  const uint32_t pc = (uint32_t)(cov - 1);
  if (*row_n > 0) {
    const int32_t last = (*row_n - 1) * 2;
    const uint32_t w0 = (uint32_t)row_buf[last];
    const uint32_t w1 = (uint32_t)row_buf[last + 1];
    if ((w1 & 255u) == pc) {
      const int32_t lx = (int32_t)(w0 & 65535u);
      const int32_t llen = (int32_t)(w1 >> 8);
      if (lx + llen == x) {
        row_buf[last + 1] = (int32_t)(((uint32_t)(llen + len) << 8) | pc);
        return;
      }
    }
  }
  if (FL_LIKELY(*row_n < row_cap)) {
    const int32_t idx = (*row_n)++ * 2;
    row_buf[idx] = (int32_t)(((uint32_t)y << 16) | ((uint32_t)x & 65535u));
    row_buf[idx + 1] = (int32_t)(((uint32_t)len << 8) | pc);
  }
}

FL_EXPORT int32_t fl_dense_exec_poly_gradient(
    void *dense_state, const float *x, const float *y,
    const int32_t *start, const int32_t *end, int32_t contours,
    int32_t x0, int32_t y0, int32_t x1, int32_t y1, int32_t odd,
    const uint32_t *lut, uint32_t opacity, int32_t radial, int32_t lut_opaque,
    double ia, double ib, double ic, double id, double itx, double ity,
    double sx, double sy, double ex, double ey,
    uint32_t *dst, int32_t dst_len, int32_t origin_x, int32_t origin_y,
    int32_t stride, const uint64_t *dirty_bits, int32_t dirty_words,
    int32_t **span_buf_io, int32_t *span_cap_io,
    int64_t *out_edge_ns, int64_t *out_sweep_ns, int do_time) {
  FLDense *r = dense_state;
  const int32_t w = x1 - x0;
  if (!r || !lut || opacity == 0 || w <= 0 || y0 >= y1) return 0;

  int32_t strip_h = (262144 / w) & ~7;
  if (strip_h < 8) strip_h = 8;

  FLSpanVec full_spans = {*span_buf_io, 0, *span_cap_io};
  int32_t partial_stack[1024 * 2];
  FLSpanVec partial_spans = {partial_stack, 0, 1024};
  int partial_heap = 0;
  int32_t row_stack[4096 * 2];
  int32_t *row_buf = row_stack;
  int32_t row_cap = 4096;
  if (w > row_cap) {
    row_buf = (int32_t *)malloc((size_t)w * 2 * sizeof(int32_t));
    if (!row_buf) return -2;
    row_cap = w;
  }

  const uint64_t shape_xmask =
      (dirty_bits && dirty_words == 1) ? fl_bit_range64_cov(x0 >> 3, (x1 - 1) >> 3) : 0;

  for (int32_t sy0 = y0; sy0 < y1; sy0 += strip_h) {
    int32_t sy1 = sy0 + strip_h;
    if (sy1 > y1) sy1 = y1;
    if (!fl_dense_reserve(r, w, sy1 - sy0)) {
      if (row_buf != row_stack) free(row_buf);
      if (partial_heap) free(partial_spans.data);
      *span_buf_io = full_spans.data;
      *span_cap_io = full_spans.cap;
      return -2;
    }

    const int64_t t0 = do_time ? fl_now_ns() : 0;
    fl_dense_edges_only(r, x, y, start, end, contours, x0, sy0, x1, sy1);
    const int64_t t1 = do_time ? fl_now_ns() : 0;
    if (do_time) *out_edge_ns += (t1 - t0);

    full_spans.count = 0;
    partial_spans.count = 0;

    if (r->ymax >= r->ymin) {
      int cleared_all = 1;
      for (int32_t cy = r->ymin; cy <= r->ymax; ++cy) {
        const uint64_t *act_row =
            dirty_bits ? (dirty_bits + (size_t)(cy >> 3) * dirty_words) : NULL;
        if (act_row && dirty_words == 1 && (act_row[0] & shape_xmask) == 0) {
          cleared_all = 0;
          continue;
        }
        int32_t row_n = 0;
        int col = x0;
        int64_t cover = 0;
        const size_t j = (size_t)(cy - r->y0);
        uint64_t *mask = r->used + j * r->words;
        FLCell *row = r->cells + j * r->w;
        for (int wi = 0; wi < r->words; ++wi) {
          uint64_t word = mask[wi];
          if (!word) continue;
          mask[wi] = 0;
          const int base = wi * 64;
          while (word) {
            const int ix = base + fl_ctz(word);
            const int cx = x0 + ix;
            word &= word - 1;
            if (cx > col && cover) {
              fl_row_span_emit(row_buf, &row_n, row_cap, cy, col, cx - col,
                               fl_cov(cover * 512, odd));
            }
            const int32_t cc = row[ix].cover, ca = row[ix].area;
            row[ix].cover = 0;
            row[ix].area = 0;
            cover += cc;
            fl_row_span_emit(row_buf, &row_n, row_cap, cy, cx, 1,
                             fl_cov(cover * 512 - ca, odd));
            col = cx + 1;
          }
        }
        if (cover && col < x1) {
          fl_row_span_emit(row_buf, &row_n, row_cap, cy, col, x1 - col,
                           fl_cov(cover * 512, odd));
        }

        if (!act_row) {
          if (row_n > 0 && fl_span_vec_grow(&full_spans, full_spans.count + row_n)) {
            memcpy(full_spans.data + (size_t)full_spans.count * 2, row_buf,
                   (size_t)row_n * 2 * sizeof(int32_t));
            full_spans.count += row_n;
          }
        } else {
          for (int32_t si = 0; si < row_n; ++si) {
            const uint32_t w0 = (uint32_t)row_buf[si * 2];
            const uint32_t w1 = (uint32_t)row_buf[si * 2 + 1];
            const int32_t sp_x = (int32_t)(w0 & 65535u);
            const int32_t sp_len = (int32_t)(w1 >> 8);
            const int st = fl_span_dirty_state(act_row, dirty_words, sp_x, sp_x + sp_len);
            if (st == 2) {
              fl_span_vec_push_raw(&full_spans, w0, w1);
            } else if (st == 1) {
              fl_span_vec_push_stack(&partial_spans, &partial_heap, w0, w1);
            }
          }
        }
      }
      if (cleared_all) r->used_dirty = 0;

      if (full_spans.count > 0) {
        fastlottie_gradient_spans_tile_v2(
            dst, dst_len, origin_x, origin_y, stride,
            full_spans.data, full_spans.count, lut, opacity, radial, lut_opaque,
            ia, ib, ic, id, itx, ity, sx, sy, ex, ey, NULL, 0);
      }

      if (partial_spans.count > 0) {
        fastlottie_gradient_spans_tile_v2(
            dst, dst_len, origin_x, origin_y, stride,
            partial_spans.data, partial_spans.count, lut, opacity, radial, lut_opaque,
            ia, ib, ic, id, itx, ity, sx, sy, ex, ey, dirty_bits, dirty_words);
      }
    } else {
      r->used_dirty = 0;
    }

    if (do_time) *out_sweep_ns += (fl_now_ns() - t1);
  }

  if (row_buf != row_stack) free(row_buf);
  if (partial_heap) free(partial_spans.data);
  *span_buf_io = full_spans.data;
  *span_cap_io = full_spans.cap;
  return 0;
}
