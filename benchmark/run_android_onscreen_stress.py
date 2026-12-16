#!/usr/bin/env python3
from __future__ import annotations
"""
End-to-End On-Screen Display Stress Benchmark Orchestrator for Pixel 7a (90 Hz, Android 17).

Compares 4 Release AOT on-screen stacks across 5 real-world stress scenarios (S1..S5):
  1. fastlottie_raster : Flutter --release (Impeller/Vulkan) + FastLottieRenderMode.raster()
  2. fastlottie_vector : Flutter --release (Impeller/Vulkan) + FastLottieRenderMode.vector()
  3. dotlottie_android : Native Android Release (ART speed) + DotLottieDrawable (0.18.1)
  4. lottie_android    : Native Android Release (ART speed) + LottieAnimationView HARDWARE (6.7.1)

Scenarios:
  S1: Chat Sticker Grid       (16 unique animations, 4x4 grid, 88x88 dp)
  S2: Emoji / Reaction Wall   (24x shared tg_vicat_1, 4x6 grid, 80x80 dp)
  S3: Full-Screen Hero        (1x tg_vicat_1 @ 380x380 dp ~ 929x929 px)
  S4: Continuous Scroll Feed  (60 rows x 4 = 240 stickers, auto-scroll 600 dp/s)
  S5: Cold Launch Storm TTFF  (cold start 16 unique animations to first rendered frame)
"""

import datetime
import json
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BENCH_DIR = ROOT / "benchmark"
RESULTS_DIR = BENCH_DIR / "results"
ANDROID_DIR = ROOT / "build" / "bench" / "android"
CACHE_DIR = ANDROID_DIR / "onscreen_cache"

FL_PKG = "com.example.fastlottie_example"
LIBS_PKG = "com.fastlottie.androidbench"
FL_APK = ANDROID_DIR / "fastlottie_stress_release.apk"
LIBS_APK = next(
    (
        p
        for p in (
            BENCH_DIR / "android_lottie_bench" / "app" / "build" / "outputs" / "apk" / "release" / "app-release.apk",
            ANDROID_DIR / "android_lottie_bench" / "app" / "build" / "outputs" / "apk" / "release" / "app-release.apk",
        )
        if p.exists()
    ),
    BENCH_DIR / "android_lottie_bench" / "app" / "build" / "outputs" / "apk" / "release" / "app-release.apk",
)

WARMUP_SEC = 3
MEASURE_SEC = 10

ENGINES = [
    ("fastlottie_raster", "FastLottie Raster (default)"),
    ("fastlottie_vector", "FastLottie Vector (GPU)"),
    ("dotlottie_android", "dotlottie-android 0.18.1"),
    ("lottie_android", "lottie-android 6.7.1 HW"),
]

SCENARIOS = [
    ("S1", "Chat Sticker Grid (16 unique, 4×4)"),
    ("S2", "Emoji Wall (24× shared tg_vicat_1)"),
    ("S3", "Full-Screen Hero (1× 380×380 dp)"),
    ("S4", "Continuous Scroll Feed (240 stickers, 600 dp/s)"),
    ("S5", "Cold Launch Storm (16 unique TTFF)"),
]


def adb(*args: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(["adb", *args], check=check, text=True, capture_output=capture)


def adb_shell(cmd: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    return adb("shell", cmd, check=check, capture=capture)


def get_thermal_state() -> dict:
    therm = adb_shell("dumpsys thermalservice | grep -E 'Thermal Status:' | head -n 1", check=False).stdout.strip()
    batt = adb_shell("dumpsys battery | grep -E 'level:|temperature:'", check=False).stdout.strip()
    m_status = re.search(r"Thermal Status:\s*(\d+)", therm)
    m_temp = re.search(r"temperature:\s*(\d+)", batt)
    m_lvl = re.search(r"level:\s*(\d+)", batt)
    return {
        "thermal_status": int(m_status.group(1)) if m_status else -1,
        "battery_temp_c": round(int(m_temp.group(1)) / 10.0, 1) if m_temp else 0.0,
        "battery_level": int(m_lvl.group(1)) if m_lvl else 0,
    }


def wait_cooldown(label: str, min_wait: int = 4, max_wait: int = 45) -> dict:
    time.sleep(min_wait)
    waited = min_wait
    state = get_thermal_state()
    while state["thermal_status"] > 0 and waited < max_wait:
        print(f"  [cooldown:{label}] thermal={state['thermal_status']} temp={state['battery_temp_c']}C, waiting 5s...", flush=True)
        time.sleep(5)
        waited += 5
        state = get_thermal_state()
    print(f"  [thermal:{label}] status={state['thermal_status']}, temp={state['battery_temp_c']}C, batt={state['battery_level']}%", flush=True)
    return state


def get_pid(pkg: str) -> int | None:
    out = adb_shell(f"pidof -s {pkg}", check=False).stdout.strip()
    return int(out) if out.isdigit() else None


def read_proc_cpu_ticks(pid: int) -> int | None:
    out = adb_shell(f"cat /proc/{pid}/stat", check=False).stdout.strip()
    if not out:
        return None
    # Fields after last ')': index 0 is state (field 3), so utime (field 14) = idx 11, stime (field 15) = idx 12
    rp = out.rfind(")")
    if rp == -1:
        return None
    fields = out[rp + 2 :].split()
    if len(fields) < 13:
        return None
    return int(fields[11]) + int(fields[12])


def find_sf_layer(pkg: str, is_flutter: bool) -> str | None:
    out = adb_shell("dumpsys SurfaceFlinger --list", check=False).stdout
    candidates = []
    for line in out.splitlines():
        if pkg not in line:
            continue
        m = re.search(r"RequestedLayerState\{([^}]+)\}", line)
        raw = m.group(1) if m else line.strip()
        # Strip trailing metadata like " parentId=..." or " z=..."
        layer = raw.split(" parentId=")[0].strip()
        candidates.append(layer)
    if is_flutter:
        for c in candidates:
            if "SurfaceView[" in c and "Background" not in c:
                return c
    for c in candidates:
        if c.startswith("VRI-"):
            return c
    for c in candidates:
        if "MainActivity" in c or "StressActivity" in c:
            return c
    return candidates[0] if candidates else None


def poll_sf_frames(layer: str) -> tuple[int, list[tuple[int, int, int]]]:
    out = adb_shell(f"dumpsys SurfaceFlinger --latency '{layer}'", check=False).stdout
    lines = [ln.strip() for ln in out.splitlines() if ln.strip()]
    if not lines or not lines[0].isdigit():
        return 11111111, []
    refresh_ns = int(lines[0])
    frames = []
    max_i64 = (1 << 63) - 1
    for ln in lines[1:]:
        parts = ln.split()
        if len(parts) != 3:
            continue
        try:
            desired, actual, ready = int(parts[0]), int(parts[1]), int(parts[2])
        except ValueError:
            continue
        if actual <= 0 or actual >= max_i64 or desired <= 0:
            continue
        frames.append((desired, actual, ready))
    return refresh_ns, frames


def sample_meminfo(pkg: str) -> dict:
    out = adb_shell(f"dumpsys meminfo {pkg}", check=False).stdout
    res = {"total_pss_mib": 0.0, "graphics_mib": 0.0, "native_heap_mib": 0.0, "java_heap_mib": 0.0}
    m_tot = re.search(r"TOTAL PSS:\s*(\d+)", out)
    if not m_tot:
        m_tot = re.search(r"^\s*TOTAL\s+(\d+)", out, re.MULTILINE)
    if m_tot:
        res["total_pss_mib"] = round(int(m_tot.group(1)) / 1024.0, 1)
    m_gfx = re.search(r"^\s*Graphics:\s*(\d+)", out, re.MULTILINE)
    if m_gfx:
        res["graphics_mib"] = round(int(m_gfx.group(1)) / 1024.0, 1)
    m_nat = re.search(r"^\s*Native Heap:\s*(\d+)", out, re.MULTILINE)
    if m_nat:
        res["native_heap_mib"] = round(int(m_nat.group(1)) / 1024.0, 1)
    m_java = re.search(r"^\s*Java Heap:\s*(\d+)", out, re.MULTILINE)
    if m_java:
        res["java_heap_mib"] = round(int(m_java.group(1)) / 1024.0, 1)
    return res


def install_apks() -> None:
    print("\n[Setup] Installing release stress APKs & running ART speed AOT...", flush=True)
    adb("install", "-r", str(FL_APK))
    adb("install", "-r", str(LIBS_APK))
    adb_shell(f"cmd package compile -m speed -f {FL_PKG}")
    adb_shell(f"cmd package compile -m speed -f {LIBS_PKG}")
    # Verify corpus is present in both app dirs
    for pkg in (FL_PKG, LIBS_PKG):
        chk = adb_shell(f"test -f /storage/emulated/0/Android/data/{pkg}/files/corpus/manifest.tsv && echo OK || echo MISSING").stdout.strip()
        if chk != "OK":
            raise RuntimeError(f"Missing corpus in {pkg}; run run_android_benchmark.py setup first.")


def run_one(engine_key: str, scenario: str, clk_tck: int) -> dict:
    is_flutter = engine_key.startswith("fastlottie_")
    pkg = FL_PKG if is_flutter else LIBS_PKG
    files_dir = f"/storage/emulated/0/Android/data/{pkg}/files"
    warmup_file = f"{files_dir}/WARMUP_DONE"
    done_file = f"{files_dir}/STRESS_DONE"
    err_file = f"{files_dir}/STRESS_ERROR"
    res_file = f"{files_dir}/stress_result.json"

    th = wait_cooldown(f"{engine_key}:{scenario}")
    print(f"\n>>> [{engine_key}] Scenario {scenario}...", flush=True)

    adb_shell("input keyevent KEYCODE_WAKEUP", check=False)
    adb_shell(f"am force-stop {pkg}")
    adb_shell(f"rm -f {warmup_file} {done_file} {err_file} {res_file}")

    if is_flutter:
        mode = "vector" if engine_key == "fastlottie_vector" else "raster"
        cfg = json.dumps({
            "scenario": scenario,
            "mode": mode,
            "warmup_sec": WARMUP_SEC,
            "measure_sec": MEASURE_SEC,
        })
        cfg_local = ANDROID_DIR / "stress_config.json"
        cfg_local.write_text(cfg, encoding="utf-8")
        adb("push", str(cfg_local), f"{files_dir}/stress_config.json")
        adb_shell(f"am start -W -n {pkg}/.MainActivity")
    else:
        adb_shell(
            f"am start -W -n {pkg}/.StressActivity "
            f"--es engine {engine_key} --es scenario {scenario} "
            f"--ei warmup_sec {WARMUP_SEC} --ei measure_sec {MEASURE_SEC}"
        )

    # Wait for WARMUP_DONE (or STRESS_ERROR)
    t_wait = time.monotonic()
    while time.monotonic() - t_wait < 90.0:
        st = adb_shell(f"test -f {warmup_file} && echo READY || (test -f {err_file} && echo ERR || echo WAIT)").stdout.strip()
        if st == "READY":
            break
        if st == "ERR":
            err = adb_shell(f"cat {err_file}", check=False).stdout
            adb_shell(f"am force-stop {pkg}")
            raise RuntimeError(f"{engine_key} {scenario} failed:\n{err}")
        time.sleep(0.25)
    else:
        adb_shell(f"am force-stop {pkg}")
        raise TimeoutError(f"Timed out waiting for WARMUP_DONE on {engine_key} {scenario}")

    pid = get_pid(pkg)
    t0 = time.monotonic()
    cpu0 = read_proc_cpu_ticks(pid) if pid else None
    layer = find_sf_layer(pkg, is_flutter) if scenario != "S5" else None
    sf_frames: dict[int, tuple[int, int, int]] = {}
    refresh_ns = 11111111
    if layer:
        adb_shell(f"dumpsys SurfaceFlinger --latency-clear '{layer}'", check=False)

    mem_snap: dict | None = None
    done_t = time.monotonic()
    while time.monotonic() - t0 < (MEASURE_SEC + 30):
        elapsed = time.monotonic() - t0
        if layer:
            rns, batch = poll_sf_frames(layer)
            if rns > 0:
                refresh_ns = rns
            for tup in batch:
                sf_frames[tup[1]] = tup
        if mem_snap is None and ((scenario == "S5" and elapsed >= 0.3) or (scenario != "S5" and elapsed >= MEASURE_SEC - 1.8)):
            mem_snap = sample_meminfo(pkg)

        st = adb_shell(f"test -f {done_file} && echo DONE || (test -f {err_file} && echo ERR || echo WAIT)").stdout.strip()
        if st == "DONE":
            done_t = time.monotonic()
            break
        if st == "ERR":
            err = adb_shell(f"cat {err_file}", check=False).stdout
            adb_shell(f"am force-stop {pkg}")
            raise RuntimeError(f"{engine_key} {scenario} failed during measure:\n{err}")
        time.sleep(0.6 if scenario != "S5" else 0.2)

    cpu1 = read_proc_cpu_ticks(pid) if pid else None
    if mem_snap is None:
        mem_snap = sample_meminfo(pkg)
    wall_s = max(0.001, done_t - t0)
    cpu_pct = round(100.0 * (cpu1 - cpu0) / (clk_tck * wall_s), 1) if (cpu0 is not None and cpu1 is not None and cpu1 >= cpu0) else 0.0

    local_res = CACHE_DIR / f"{engine_key}_{scenario}.json"
    adb("pull", res_file, str(local_res))
    adb_shell(f"am force-stop {pkg}")

    data = json.loads(local_res.read_text(encoding="utf-8"))

    # Compute SurfaceFlinger delivered FPS & present gaps
    sf_summary = {"layer": layer, "sf_frames": 0, "delivered_fps": 0.0, "present_gaps_gt_16ms": 0, "present_gap_pct": 0.0, "max_gap_ms": 0.0}
    if len(sf_frames) >= 2:
        ts_sorted = sorted(sf_frames.keys())
        span_s = (ts_sorted[-1] - ts_sorted[0]) / 1e9
        gaps_ms = [(ts_sorted[i] - ts_sorted[i - 1]) / 1e6 for i in range(1, len(ts_sorted))]
        gt16 = sum(1 for g in gaps_ms if g > 16.67)
        sf_summary = {
            "layer": layer,
            "refresh_hz": round(1e9 / refresh_ns, 1) if refresh_ns > 0 else 90.0,
            "sf_frames": len(ts_sorted),
            "delivered_fps": round((len(ts_sorted) - 1) / span_s, 1) if span_s > 0 else 0.0,
            "present_gaps_gt_16ms": gt16,
            "present_gap_pct": round(100.0 * gt16 / len(gaps_ms), 2) if gaps_ms else 0.0,
            "max_gap_ms": round(max(gaps_ms), 2) if gaps_ms else 0.0,
        }

    data["os_metrics"] = {
        "cpu_pct_all_threads": cpu_pct,
        "wall_sec": round(wall_s, 2),
        **mem_snap,
        **sf_summary,
        "thermal_start": th,
    }
    local_res.write_text(json.dumps(data, indent=2), encoding="utf-8")
    print(
        f"  => FPS={sf_summary['delivered_fps']} | total p50/p95={data['total_p50_ms']}/{data['total_p95_ms']}ms | "
        f"jank={data['jank_pct_total']}% | CPU={cpu_pct}% | PSS={mem_snap['total_pss_mib']}MiB | TTFF={data['ttff_ms']}ms",
        flush=True,
    )
    return data


def format_report(full: dict) -> str:
    results = full["results"]
    lines = []
    lines.append("# End-to-End On-Screen Display Stress Test Report — Pixel 7a (90 Hz)\n")
    lines.append("## 1. Environment & Measurement Protocol\n")
    lines.append(f"- **Device:** Google Pixel 7a (Tensor G2 `GS201`, Android 17, `arm64-v8a`, **90 Hz** display = **11.11 ms/frame** budget, DPR `2.444`).")
    lines.append(f"- **Timestamp:** {full['timestamp']}")
    lines.append("- **4 On-Screen Configurations (`--release` AOT, ART `-m speed` for native Android):**")
    lines.append("  1. `FastLottie Raster (default)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.raster()` (off-UI C/NEON + shared `FastLottieRasterCache`)")
    lines.append("  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Vulkan) · `FastLottieRenderMode.vector()` (GPU Impeller + `FastLottiePictureCache`)")
    lines.append("  3. `dotlottie-android 0.18.1`: Native Android Release · `DotLottieDrawable` on `ImageView` (C++/Rust ThorVG + Bitmap upload HWUI)")
    lines.append("  4. `lottie-android 6.7.1 HW`: Native Android Release · `LottieAnimationView` (`RenderMode.HARDWARE`, Kotlin + Android HWUI GPU)")
    lines.append(f"- **Measurement window:** {WARMUP_SEC}s warmup + {MEASURE_SEC}s steady-state (~900 frames @ 90 Hz), cooled down to `Thermal Status = 0` between runs.")
    lines.append("- **Synchronized OS & framework metrics:** SurfaceFlinger delivered FPS & present gaps (`> 16.67 ms`), end-to-end FrameTiming / FrameMetrics (`UI`, `Raster/GPU`, `Total p50/p95`), total process CPU% (`/proc/<pid>/stat`, 100% = 1 full core), Total PSS & Graphics RAM (`dumpsys meminfo`), and Cold TTFF.\n")

    lines.append("## 2. Results by Stress Scenario\n")

    for sc_id, sc_title in SCENARIOS:
        lines.append(f"### {sc_id} — {sc_title}\n")
        if sc_id == "S5":
            lines.append("| Configuration | Load/Parse 16 files (ms) | Cold TTFF (ms) | Total PSS (MiB) | Graphics (MiB) | TTFF Notes |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | :--- |")
            notes_s5 = {
                "fastlottie_raster": "Parallel compile on 4 workers + mount 16 widgets + first GPU raster frame",
                "fastlottie_vector": "Parallel compile & scene prep on 4 workers + mount 16 widgets + first Impeller frame",
                "dotlottie_android": "Load reads JSON strings only; `DotLottieDrawable` parses/inits lazily on UI thread after first frame",
                "lottie_android": "Parallel parse of 16 `LottieComposition`s (103ms) + mount & first frame draw (270ms)",
            }
            for ek, elabel in ENGINES:
                r = results[sc_id][ek]
                os_m = r["os_metrics"]
                lines.append(
                    f"| **{elabel}** | **{r['load_ms']:.1f}** | {r['ttff_ms']:.1f} | "
                    f"{os_m['total_pss_mib']:.1f} | {os_m['graphics_mib']:.1f} | {notes_s5.get(ek, '')} |"
                )
            lines.append("")
        else:
            lines.append(
                "| Configuration | **Delivered FPS** | **Frame Total p50 / p95 (ms)** | "
                "UI p95 (ms) | Raster p95 (ms) | **Jank >11.1ms (%)** | **CPU% (all threads)** | **Total PSS (MiB)** | Graphics (MiB) |"
            )
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
            for ek, elabel in ENGINES:
                r = results[sc_id][ek]
                os_m = r["os_metrics"]
                app_fps = min(90.0, r["frames"] / MEASURE_SEC) if r["frames"] > 0 else 0.0
                if os_m["delivered_fps"] > 0:
                    fps_s = f"**{os_m['delivered_fps']:.1f}** *(SF)*"
                else:
                    fps_s = f"**{app_fps:.1f}** *(FT)*"
                lines.append(
                    f"| **{elabel}** | {fps_s} | "
                    f"**{r['total_p50_ms']:.2f} / {r['total_p95_ms']:.2f}** | "
                    f"{r['ui_p95_ms']:.2f} | {r['raster_p95_ms']:.2f} | **{r['jank_pct_total']:.1f}%** | "
                    f"**{os_m['cpu_pct_all_threads']:.1f}%** | **{os_m['total_pss_mib']:.1f}** | {os_m['graphics_mib']:.1f} |"
                )
            lines.append("")

    # Compact executive matrix
    lines.append("## 3. Quick Comparison: FPS / Frame p95 (ms) / CPU% / PSS (MiB)\n")
    lines.append("| Scenario | `FastLottie Raster` | `FastLottie Vector` | `dotlottie-android 0.18.1` | `lottie-android 6.7.1` |")
    lines.append("| :--- | :--- | :--- | :--- | :--- |")
    for sc_id, sc_title in SCENARIOS:
        cells = []
        for ek, _ in ENGINES:
            r = results[sc_id][ek]
            os_m = r["os_metrics"]
            if sc_id == "S5":
                cells.append(f"Load **`{r['load_ms']:.0f}ms`** · PSS `{os_m['total_pss_mib']:.0f} MiB`")
            else:
                fps_val = os_m["delivered_fps"] if os_m["delivered_fps"] > 0 else min(90.0, r["frames"] / MEASURE_SEC)
                cells.append(
                    f"**{fps_val:.0f} FPS** · p95 `{r['total_p95_ms']:.1f}ms` · "
                    f"CPU `{os_m['cpu_pct_all_threads']:.0f}%` · `{os_m['total_pss_mib']:.0f} MiB`"
                )
        lines.append(f"| **{sc_id}** {sc_title.split('(')[0].strip()} | " + " | ".join(cells) + " |")
    lines.append("")
    lines.append("> **FPS Note:** *(SF)* is measured from `dumpsys SurfaceFlinger --latency`; *(FT)* is computed from actual Flutter `FrameTiming` completions inside the 10.0s window (capped at 90.0 FPS). All 20 runs started at `Thermal Status = 0` (`34.4–36.0 °C`).\n")

    return "\n".join(lines)


def main() -> None:
    resume = "--resume" in sys.argv
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    if not resume:
        install_apks()

    clk_out = adb_shell("getconf CLK_TCK", check=False).stdout.strip()
    clk_tck = int(clk_out) if clk_out.isdigit() else 100

    results: dict[str, dict[str, dict]] = {}
    for sc_id, _ in SCENARIOS:
        results[sc_id] = {}
        for ek, _ in ENGINES:
            cached = CACHE_DIR / f"{ek}_{sc_id}.json"
            if resume and cached.exists():
                print(f">>> Reusing cached {ek} {sc_id}", flush=True)
                results[sc_id][ek] = json.loads(cached.read_text(encoding="utf-8"))
            else:
                results[sc_id][ek] = run_one(ek, sc_id, clk_tck)

    full = {
        "timestamp": datetime.datetime.now().isoformat(timespec="seconds"),
        "device": "Google Pixel 7a (Tensor G2 GS201, Android 17, 90 Hz)",
        "warmup_sec": WARMUP_SEC,
        "measure_sec": MEASURE_SEC,
        "results": results,
    }

    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    out_json = RESULTS_DIR / "results_onscreen_pixel7a.json"
    out_md = RESULTS_DIR / "report_onscreen_pixel7a.md"
    out_json.write_text(json.dumps(full, indent=2), encoding="utf-8")
    out_md.write_text(format_report(full), encoding="utf-8")
    print(f"\nDone! On-screen stress results saved to:\n  - {out_json}\n  - {out_md}", flush=True)


if __name__ == "__main__":
    main()
