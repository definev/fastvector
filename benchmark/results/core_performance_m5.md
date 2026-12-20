# Core performance on Apple M5

> This report covers the first optimization pass. The [updated report in Vietnamese](core_performance_m5.vi.md) includes the subsequent FastLottie changes, updated memory measurements and test counts.

These measurements compare commit `6a67468` with the optimized tree on macOS
27.2.1 arm64 using Dart 3.15.0-256.0.dev AOT. Both builds used the same updated
benchmark drivers and corpus. Lower is better. Percentages use unrounded values.
These are local measurements. Small differences can reflect scheduling, memory
page residency, and garbage collection.

## FastLottie

Three processes per build in ABBAAB order. Loading time sums the median for
each of 16 fixtures. Rendering uses the geometric mean over the 15 animated
fixtures, excluding the static `features` case. Each fixture contributes the
median of its three process results. The render percentiles describe round
averages per frame (24 samples per round), so they do not measure individual
frame stalls. Rendering uses FFI without retained coverage.

| Time (µs) | 6a67468 | Optimized | Change |
|---|---:|---:|---:|
| Load from UTF-8 bytes | 53570.00 | 28971.00 | -45.9% |
| JSON decode and compile | 33003.00 | 32503.00 | -1.5% |
| Compile decoded map | 12466.00 | 11998.00 | -3.8% |
| 128x128 p50 | 57.69 | 55.37 | -4.0% |
| 128x128 p95 | 60.57 | 57.82 | -4.5% |
| 256x256 p50 | 103.81 | 99.89 | -3.8% |
| 256x256 p95 | 106.60 | 102.30 | -4.0% |
| 512x512 p50 | 212.90 | 205.45 | -3.5% |
| 512x512 p95 | 216.50 | 208.42 | -3.7% |

## FastSVG

Two processes per build in reversed ABBA order. Each row for the 14 SVGs
uses the geometric mean of per-case median p50s. The icon batch is timed as
a whole. Raw render output matched byte for byte across the 14 cases.

| Time (µs) | 6a67468 | Optimized | Change |
|---|---:|---:|---:|
| Parse and compile (14 SVGs) | 2875.36 | 983.10 | -65.8% |
| Parse and compile (100 icons) | 59611.50 | 23481.50 | -60.6% |
| Native render (14 SVGs) | 8582.62 | 6959.14 | -18.9% |
| Native render (100 icons) | 281841.00 | 192445.50 | -31.7% |
| Dart render (14 SVGs) | 16210.76 | 13048.94 | -19.5% |
| Dart render (100 icons) | 285358.50 | 195965.00 | -31.3% |

## FastVector

Two processes per build and case in ABBA order. Each cell shows the median
of the two p50 values. Checksums matched for all 44 combinations. Some
cases, including coverage, ran slightly slower in this sample.

| Time per operation at 512 px (µs) | 6a67468 | Optimized | Change |
|---|---:|---:|---:|
| flatten / native | 0.14 | 0.14 | +0.9% |
| flatten / dart | 0.26 | 0.26 | +0.1% |
| stroke / native | 0.81 | 0.81 | +0.3% |
| stroke / dart | 1.91 | 1.90 | -0.6% |
| boolean / native | 30.37 | 21.64 | -28.7% |
| boolean / dart | 30.27 | 21.72 | -28.2% |
| scanline / native | 8.33 | 8.33 | +0.1% |
| scanline / dart | 22.96 | 22.97 | +0.0% |
| coverage / native | 7.29 | 7.45 | +2.2% |
| coverage / dart | 7.29 | 7.40 | +1.6% |
| smallMask / native | 0.26 | 0.26 | -0.9% |
| smallMask / dart | 0.26 | 0.26 | -0.2% |
| solid / native | 18.64 | 7.83 | -58.0% |
| solid / dart | 28.01 | 17.86 | -36.2% |
| linear / native | 155.58 | 157.29 | +1.1% |
| linear / dart | 227.16 | 226.49 | -0.3% |
| vertical / native | 18.20 | 17.96 | -1.3% |
| vertical / dart | 37.68 | 37.79 | +0.3% |
| horizontal / native | 19.94 | 20.33 | +1.9% |
| horizontal / dart | 39.13 | 39.45 | +0.8% |
| radial / native | 208.76 | 207.26 | -0.7% |
| radial / dart | 312.79 | 311.04 | -0.6% |
| radialFade / native | 140.11 | 139.80 | -0.2% |
| radialFade / dart | 294.22 | 294.97 | +0.3% |
| badge / native | 0.23 | 0.05 | -77.1% |
| badge / dart | 0.66 | 0.13 | -80.5% |
| bezierBadge / native | 0.55 | 0.50 | -9.8% |
| bezierBadge / dart | 1.13 | 0.99 | -12.5% |
| layer / native | 0.48 | 0.37 | -23.4% |
| layer / dart | 2.11 | 1.83 | -13.6% |
| blur / native | 74.32 | 16.20 | -78.2% |
| blur / dart | 159.93 | 104.90 | -34.4% |
| blurBounds / native | 2.95 | 2.84 | -3.7% |
| blurBounds / dart | 24.97 | 24.74 | -0.9% |
| allocate / native | 0.71 | 0.72 | +1.7% |
| allocate / dart | 0.72 | 0.74 | +2.0% |
| direct / native | 25.04 | 8.78 | -64.9% |
| direct / dart | 49.77 | 13.99 | -71.9% |
| clipped / native | 12.16 | 4.92 | -59.6% |
| clipped / dart | 29.08 | 8.92 | -69.3% |
| record / native | 0.38 | 0.37 | -0.5% |
| record / dart | 0.37 | 0.38 | +0.4% |
| replay / native | 25.28 | 8.71 | -65.5% |
| replay / dart | 49.56 | 14.16 | -71.4% |

## Memory

Median peak resident set size for each whole process, including warmup.
FastSVG uses `/usr/bin/time -l`. FastLottie uses `ProcessInfo.maxRss`.
The single-cycle tests ran eight times per build with two render rounds.
The two cache flags were both off or both on. The 80-cycle tests ran three
times per build with both flags on and one render round per cycle.

| Peak RSS (MiB) | 6a67468 | Optimized | Change |
|---|---:|---:|---:|
| FastSVG full suite | 169.99 | 126.91 | -25.3% |
| FastLottie byte load run | 40.875 | 32.484 | -20.53% |
| FastLottie JSON and three render sizes | 71.328 | 71.344 | +0.02% |
| 128 px, one cycle, caches off | 33.36 | 30.00 | -10.1% |
| 128 px, one cycle, caches on | 33.73 | 30.26 | -10.3% |
| 512 px, one cycle, caches off | 39.62 | 36.20 | -8.6% |
| 512 px, one cycle, caches on | 39.60 | 35.69 | -9.9% |
| 128 px, 80 cycles | 61.52 | 60.91 | -1.0% |
| 512 px, 80 cycles | 67.34 | 66.27 | -1.6% |

The JSON run increased by 16 KiB. Single-cycle native allocator bytes in use
after disposal increased by 8–9 KiB even though bytes in use at the end of
rendering fell. The allocator probe covers the entire process. It cannot
attribute that difference to a scene. Scratch pixel and retained coverage
byte counts were identical between builds in all single-cycle configurations.

| After cycle 80, physical footprint (MiB) | 6a67468 | Optimized | Change |
|---|---:|---:|---:|
| 128 px | 50.56 | 51.74 | +2.3% |
| 512 px | 56.28 | 57.08 | +1.4% |

On both builds, native allocator bytes in use returned to the pre-cycle value
in the final cycle of every long run. The process footprint after disposal
rose at both sizes. One optimized 512 px run also peaked at 72.16 MiB, above
the baseline range of 67.31–67.41 MiB. These results do not establish a
zero-regression memory guarantee.

In a separate 128 px, 80-cycle run with `DART_VM_OPTIONS=--verbose-gc`,
young-generation collections fell from 42 to 28. The sum of the reported
young-generation used-space drops fell from about 1,260 MB to 781 MB.
The last collections occurred at different points in playback. The footprint
probe samples immediately after disposal without requesting garbage collection.

## Correctness checks

- Baseline and optimized frame checksums matched in 4,608 comparisons
  across Dart and FFI, including both scene loading paths.
- The web smoke test matched checksums on five fixtures across WasmGC,
  a JavaScript worker with C Wasm and a worker with the Dart fallback.
  Test assets were built outside the checked-in release directories.
- Six package suites passed 864 tests and skipped one optional rlottie test.
  Invoking that test with the external renderer reproduced the existing
  `matte-3` and `matte-4` differences. Its error metrics matched the baseline.

## Reproduction

Run from the repository root with dependencies resolved. Use a separate output
directory per build. To measure the baseline, copy the updated
`benchmark/bench_fastlottie.dart` and `benchmark/mem_fastlottie.dart` into
a checkout of `6a67468` before building. Use the same Dart SDK for both.
Alternate processes as above, with A denoting the baseline and B the new build.

```sh
out=$(mktemp -d)
python3 -c 'from benchmark.run_benchmark import prepare_corpus; print(prepare_corpus())'
manifest=build/bench/corpus/manifest.tsv
for target in benchmark/bench_fastlottie benchmark/mem_fastlottie benchmark/fastsvg/bench_realworld_aot
do
  dart build cli --root-package=fastvector --target="$target.dart" -o "$out/${target##*/}"
done
dart build cli --root-package=fastvector --target=benchmark/fastvector/bench.dart \
  -DFASTLOTTIE_TELEMETRY=true -o "$out/vector"
lottie="$out/bench_fastlottie/bundle/bin/bench_fastlottie"
mem="$out/mem_fastlottie/bundle/bin/mem_fastlottie"
vector="$out/vector/bundle/bin/bench"
svg="$out/bench_realworld_aot/bundle/bin/bench_realworld_aot"

"$lottie" --manifest="$manifest" --compile-bytes --load-rounds=21 --rounds=1 --sizes=128 --warmup=0
"$lottie" --manifest="$manifest" --rounds=12 --sizes=128,256,512 --load-rounds=5
for size in 128 512
do
  for cache in 0 1
  do
    "$mem" --manifest="$manifest" --size="$size" --rounds=2 --retain-coverage="$cache" --reuse-dst="$cache"
  done
  "$mem" --manifest="$manifest" --size="$size" --rounds=1 --cycles=80
done
mkdir -p "$out/raw"
/usr/bin/time -l "$svg" --dump-raw "$out/raw"
"$vector" --list | python3 -c 'import sys,json; print(*json.load(sys.stdin)["cases"], sep="\n")' |
while read -r workload
do
  "$vector" "$workload" native 512 8 31 2500
  "$vector" "$workload" dart 512 8 31 2500
done
```

Compare the two raw SVG directories with `diff -qr`. Compare Lottie and vector
checksums for the same fixture, size, mode and configuration before interpreting
timings. The visibility boundary fix increments `rasterSemanticsVersion` to 6.
Use freshly generated caches when profiling playback.
