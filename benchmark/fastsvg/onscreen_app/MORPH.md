# Android morph benchmark

From this directory run `flutter run --release -t tool/morph.dart` on an Android device and look for `MORPH_RESULT` in the Flutter logs. This uses the existing on-screen benchmark application ID.

The grid repeats 24 multi-layer demo icons four times with independent scratch buffers and staggered phases. Each cell is one eighth of the display width. Use a portrait display at least 1.5 times as tall as it is wide. Each run discards 60 warmup frames and samples 360 frames over three animation cycles.

## Pixel 7a measurements

Android 17, release AOT, Impeller Vulkan, 1080 × 1920 virtual display at 450 dpi on the phone. Each icon is 48 logical pixels wide. The virtual display used scrcpy with video forwarding capped at 5 fps and audio disabled. Flutter vsync intervals were around 11.09 ms. FrameTiming measures the engine pipeline. Physical presentation, background activity and thermal state can affect observed results.

Three alternating pairs compared the previous scene cache implementation with the adaptive stroke and straight-line draw paths. Times are in milliseconds. Span is FrameTiming.totalSpan. The last two columns count spans and successive vsync intervals longer than 16,667 µs.

| Run | UI P50 | Raster P50 | Span P50 | Span P95 | Span P99 | Long spans | Long intervals |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Before 1 | 6.513 | 5.700 | 13.238 | 15.553 | 16.089 | 4 | 0 |
| After 1 | 4.562 | 3.952 | 10.098 | 15.281 | 23.458 | 12 | 4 |
| Before 2 | 4.780 | 3.609 | 9.987 | 15.660 | 21.380 | 16 | 2 |
| After 2 | 4.613 | 4.067 | 10.367 | 14.941 | 18.583 | 6 | 0 |
| Before 3 | 5.058 | 3.707 | 10.370 | 13.576 | 17.032 | 5 | 0 |
| After 3 | 4.772 | 4.005 | 10.028 | 14.138 | 15.744 | 3 | 2 |

Both versions met the P95 target in all three runs. Median P99 increased, and the optimized build still had 21 long spans across 1,080 frames. These measurements do not establish a consistent raster speedup.

A separate software raster check compared alpha coverage across 24 icon transitions at 15 evenly spaced midpoint samples rendered at 135 physical pixels per icon. The mean absolute difference was 0.0088 on a 0–255 scale with a maximum of 37. This check does not cover Impeller-specific antialiasing.

## Repeating vector frames and Perfetto

The default entry point still draws every path directly. For a loop with known progress samples, use the shared picture cache. No picture is recorded before the first paint. The 24 plans each have 60 distinct progress values and four staggered consumers. Each reverse frame uses the exact same progress as its forward counterpart. Resizing replaces the cache. For a different style or plan, create a new cache. Dispose it after use. A gesture with arbitrary progress should continue drawing directly.

```sh
flutter run --release -t tool/morph.dart --dart-define=MORPH_FRAMES=true
flutter run --release -t tool/morph.dart --dart-define=MORPH_VERIFY=true
```

For either timing build, install the APK first and capture one launch per trace. Run the following from this directory with Perfetto trace_processor on PATH. The example targets the default unlocked display. For a virtual display add the appropriate --display ID to am start.

```sh
pkg=dev.fastvector.fastsvg_onscreen_bench
adb shell am force-stop "$pkg"
adb shell perfetto --txt -c - -o /data/misc/perfetto-traces/morph96.pftrace <tool/morph.pbtxt &
job=$!
sleep 1
adb shell am start -n "$pkg/.MainActivity"
wait "$job"
adb pull /data/misc/perfetto-traces/morph96.pftrace .
trace_processor query -f tool/morph.sql morph96.pftrace
```

The SQL independently samples slices 61–420 per stage. Nested stages overlap. Runnable time means the thread could run but was waiting for CPU. These slices do not measure hardware GPU execution.

On the Pixel 7a virtual display, 17 direct raster draws exceeding 8 ms averaged 10.74 ms elapsed, 3.62 ms running and 6.36 ms runnable. Eight slow UI begin-frame slices averaged 13.43 ms elapsed and 11.43 ms running. With pictures, no sampled slice in either stage exceeded 8 ms in the second trace. This is a single comparison under varying scheduler load.

### Three alternating release runs without tracing

Each row includes 360 steady-state frames and reports the first 60 separately. All times are milliseconds. The device reported thermal status 1. These results supersede the earlier timing comparison for the repeating workload.

| Run | First 60 P95 | Span P50 | Span P95 | Span P99 | Spans over 16.667 ms after warmup |
| --- | ---: | ---: | ---: | ---: | ---: |
| Direct 1 | 15.160 | 6.297 | 6.728 | 7.268 | 0 |
| Pictures 1 | 10.739 | 9.837 | 12.668 | 13.717 | 0 |
| Direct 2 | 16.024 | 12.758 | 14.725 | 15.437 | 3 |
| Pictures 2 | 9.149 | 3.787 | 4.231 | 4.584 | 0 |
| Direct 3 | 11.175 | 12.337 | 14.981 | 16.175 | 3 |
| Pictures 3 | 10.316 | 3.798 | 4.258 | 6.927 | 0 |

The first pair favored direct rendering. The median of the three picture P95 values met the target, but one run exceeded 11.11 ms. Both modes had six spans over 16.667 ms in their combined first 180 frames. The 1,440 pictures reported 743,904 bytes via Picture.approximateBytesUsed, excluding other app and GPU memory.

The separate Android Impeller readback compared 15 grids of 96 icons at 1080 × 1620 on white. Of 104,976,000 RGBA channel values, 558 differed. Mean absolute difference was 0.000237 out of 255 and peak difference was 64. Local coordinates plus canvas translation can produce different subpixel rounding from direct viewport projection.

## Direct vector rendering and incremental prewarming

The direct path projects each point during interpolation. For a single open stroke with two samples, Flutter draws the line directly. Backends without VectorLineCanvas retain the path fallback. The direct benchmark uses the same 96 scratch buffers and staggered animation as before. It records zero pictures.

The following runs use the physical 1080 × 2400 display at 90 Hz on the same Pixel 7a. Each icon still occupies 135 physical pixels. The default direct mode has no Android scheduling hints from the harness. The optional Android 12+ hint session reports actual paint time on the platform thread with a 3.2 ms paint budget. The Pixel measurements below used a benchmark-specific Android host. The current harness uses the optional FastSvgMorphPerformanceHint widget from fastsvg with the same budget. It closes on pause or completion. The hintRequested field reports the requested mode. Check the actual session separately with adb shell dumpsys performance_hint.

```sh
flutter run --release -t tool/morph.dart
flutter run --release -t tool/morph.dart --dart-define=MORPH_HINTS=true
flutter run --release -t tool/morph.dart --dart-define=MORPH_PREWARM=true
```

For a controlled comparison on the previous virtual display, three alternating runs per build gave a median P95 of 15.408 ms before the direct changes and 15.046 ms afterwards. Median P99 went from 16.493 to 16.243 ms. The virtual display missed the P95 goal. On the physical display the initial three alternating runs without hints had P95 values of 14.618, 6.001 and 6.123 ms. With hints they were 6.208, 6.217 and 6.359 ms. Device scheduling varied substantially.

### Prewarm tradeoffs

FastSvgMorphFrames.prewarm shares a soft 500 µs budget and a limit of eight new pictures per frame across the supplied animations. It records after paint, skips existing frames and stops processing disposed instances. A single recording can exceed the budget. Prepare during idle time when upcoming animations are known. Do not block an interactive transition on full preparation.

In an experiment starting preparation during playback, 198 of 1,440 pictures were prepared ahead of demand. Median P95 in the first 60 frames was 15.526 ms versus 13.983 ms with lazy recording. The MORPH_PREWARM benchmark therefore measures preparation separately before playback. Preparing all pictures took 2.070, 2.044 and 6.972 seconds in three runs. The first 60 playback frames had P95 values of 4.379, 4.416 and 17.093 ms. Preparation does not guarantee faster playback.

The direct Android readback checksum was 6552900 before and after the changes across 15 grids. The separate CPU reference comparison matched byte for byte. These checks cover the demo corpus, not arbitrary art.

### Final physical display runs

Three alternating release runs per configuration on the built-in display with tracing off. All six reported zero pictures, zero picture bytes and zero prewarmed samples. Times are Flutter totalSpan in ms. The first 60 frames are separate from the following 360. Thermal status was 1.

| Direct mode | First 60 P95 | P50 | P95 | P99 | Spans over 16.667 ms after warmup |
| --- | ---: | ---: | ---: | ---: | ---: |
| Default 1 | 23.220 | 13.130 | 15.017 | 15.894 | 2 |
| Hint 1 | 8.560 | 5.611 | 6.165 | 6.470 | 0 |
| Default 2 | 10.381 | 13.140 | 14.739 | 15.400 | 2 |
| Hint 2 | 9.423 | 5.680 | 6.181 | 6.485 | 0 |
| Default 3 | 10.221 | 5.603 | 6.190 | 6.705 | 0 |
| Hint 3 | 10.409 | 5.652 | 6.175 | 6.331 | 0 |

The median of per-run P95 values was 14.739 ms by default and 6.175 ms with the hint. Median P99 was 15.400 and 6.470 ms respectively. The default missed the P95 goal twice. The host hint met both goals in these three runs. Earlier exploratory runs with the same hint included a P95 of 11.897 ms. This is not a guarantee for other devices, temperatures or host applications. Startup still included two spans above 16.667 ms per hinted run.


## Sustained direct rendering

From this directory, use an unlocked ARM64 device with USB debugging or
wireless ADB. Keep brightness and refresh rate fixed and let the phone cool
to a comparable starting temperature before repeating with reversed order.
Use wireless ADB and unplug power for battery measurements.

```sh
python3 tool/morph_soak.py --serial "$ANDROID_SERIAL" --seconds 300 --output pair.json
python3 tool/morph_soak.py --serial "$ANDROID_SERIAL" --seconds 300 --hint-first --output reversed.json
```

The runner installs two release APKs using the benchmark package ID.
Each run discards 60 warmup frames and draws 96 icons directly for the
requested number of seconds. It records Flutter totalSpan percentiles in
microseconds for the full run and each minute, including a final partial
minute. Check that mode is vector and recorded, bytes and prewarmed are
zero. The goals are P95 below 11,110 µs and P99 below 16,670 µs.

The runner samples thermal status, battery temperature and charge counter
roughly every ten seconds. It stops on severe thermal status. A positive
hint_session_observed means dumpsys exposed the expected session for the
app's main thread at least once. A missing observation can also mean a
different dumpsys format. Whole-device drain includes the display and
background activity over the sampled interval, including startup. It is
reported only for unplugged physical devices with a decreasing charge
counter. Compare repeated runs and inspect the raw telemetry before
attributing differences to hints.

### Android 35 emulator validation

The ARM64 emulator ran Impeller OpenGLES on SwiftShader at 1080 × 2400.
A five-minute release run with the plugin active recorded 5,698 frames,
zero pictures and zero prewarmed samples. Median UI and raster durations
were 4.104 and 39.868 ms. Total span P95 was 223.950 ms and P99 was
423.609 ms. A separate 30-second pair validated the runner, including
session detection and per-window reporting. The software renderer missed
both targets. These runs cannot establish physical GPU performance, battery
drain or sustained thermal behavior on the Pixel.
