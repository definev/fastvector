#!/usr/bin/env python3
"""End-to-End On-Screen Flutter AOT Release Benchmark Orchestrator for Android.

Compares FastSVG (raster & vector) vs flutter_svg (SVG, .vec, ColorFilter)
vs jovial_svg on a real Android arm64 device (Impeller/Vulkan) across S1..S6,
collecting Flutter FrameTiming + SurfaceFlinger latency + /proc CPU + meminfo PSS
+ thermal throttling guard.
"""

from __future__ import annotations

import argparse
import datetime
import json
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any

SCRIPT_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(SCRIPT_DIR))

from onscreen_bench_common import (  # noqa: E402
    SCENARIO_SPECS,
    aggregate_cold_runs,
    format_markdown_report,
)
from prepare_onscreen_corpus import DEFAULT_OUT as DEFAULT_CORPUS, prepare_corpus  # noqa: E402

ROOT = SCRIPT_DIR.parents[1]
APP_DIR = SCRIPT_DIR / "onscreen_app"
RESULTS_DIR = ROOT / "benchmark/results"
APK_PATH = APP_DIR / "build/app/outputs/flutter-apk/app-release.apk"
PKG = "dev.fastvector.fastsvg_onscreen_bench"
ACTIVITY = f"{PKG}/.MainActivity"
DEVICE_FILES_DIR = f"/storage/emulated/0/Android/data/{PKG}/files"


def adb(*args: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(["adb", *args], check=check, text=True, capture_output=capture)


def adb_shell(cmd: str, check: bool = True) -> subprocess.CompletedProcess:
    return adb("shell", cmd, check=check)


def detect_android_device() -> tuple[str, float]:
    model = adb_shell("getprop ro.product.model", check=False).stdout.strip() or "Android"
    rel = adb_shell("getprop ro.build.version.release", check=False).stdout.strip()
    abi = adb_shell("getprop ro.product.cpu.abi", check=False).stdout.strip()
    refresh_hz = 60.0
    disp = adb_shell("dumpsys display | grep -E 'mRefreshRate|renderFrameRate|activeMode' | head -n 10", check=False).stdout
    m = re.search(r"(?:renderFrameRate|mRefreshRate|fps)[=:\s]+(\d+(?:\.\d+)?)", disp)
    if m:
        refresh_hz = round(float(m.group(1)), 1)
    else:
        sf = adb_shell("dumpsys SurfaceFlinger --latency", check=False).stdout.splitlines()
        if sf and sf[0].strip().isdigit() and int(sf[0].strip()) > 0:
            refresh_hz = round(1e9 / int(sf[0].strip()), 1)
    return f"{model} (Android {rel}, {abi})", refresh_hz


def get_thermal_state() -> dict[str, Any]:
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


def wait_cooldown(label: str, min_wait: int = 3, max_wait: int = 40) -> dict[str, Any]:
    time.sleep(min_wait)
    waited = min_wait
    state = get_thermal_state()
    while state["thermal_status"] > 0 and waited < max_wait:
        print(
            f"  [cooldown:{label}] thermal={state['thermal_status']} temp={state['battery_temp_c']}C, waiting 5s...",
            flush=True,
        )
        time.sleep(5)
        waited += 5
        state = get_thermal_state()
    return state


def get_pid() -> int | None:
    out = adb_shell(f"pidof -s {PKG}", check=False).stdout.strip()
    return int(out) if out.isdigit() else None


def read_proc_cpu_ticks(pid: int) -> int | None:
    out = adb_shell(f"cat /proc/{pid}/stat", check=False).stdout.strip()
    if not out:
        return None
    rp = out.rfind(")")
    if rp == -1:
        return None
    fields = out[rp + 2 :].split()
    if len(fields) < 13:
        return None
    return int(fields[11]) + int(fields[12])


def read_meminfo_pss_mb() -> tuple[float, float]:
    out = adb_shell(f"dumpsys meminfo {PKG}", check=False).stdout
    total_pss_mb = 0.0
    graphics_mb = 0.0
    m_tot = re.search(r"TOTAL PSS:\s+(\d+)", out)
    if m_tot:
        total_pss_mb = round(int(m_tot.group(1)) / 1024.0, 1)
    else:
        m_tot2 = re.search(r"TOTAL\s+(\d+)\s+", out)
        if m_tot2:
            total_pss_mb = round(int(m_tot2.group(1)) / 1024.0, 1)
    m_gfx = re.search(r"Graphics:\s+(\d+)", out)
    if m_gfx:
        graphics_mb = round(int(m_gfx.group(1)) / 1024.0, 1)
    return total_pss_mb, graphics_mb


def find_sf_layer() -> str | None:
    out = adb_shell("dumpsys SurfaceFlinger --list", check=False).stdout
    candidates = []
    for line in out.splitlines():
        if PKG not in line:
            continue
        m = re.search(r"RequestedLayerState\{([^}]+)\}", line)
        raw = m.group(1) if m else line.strip()
        layer = raw.split(" parentId=")[0].strip()
        candidates.append(layer)
    for c in candidates:
        if "(BLAST)" in c and "SurfaceView[" in c and "Background" not in c:
            return c
    for c in candidates:
        if "SurfaceView[" in c and "Background" not in c:
            return c
    for c in candidates:
        if c.startswith("VRI-") or "MainActivity" in c:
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
            d, a, r = int(parts[0]), int(parts[1]), int(parts[2])
        except ValueError:
            continue
        if a <= 0 or a >= max_i64:
            continue
        frames.append((d, a, r))
    return refresh_ns, frames


def compute_sf_metrics(refresh_ns: int, seen_actuals: list[int]) -> dict[str, Any]:
    if len(seen_actuals) < 3:
        return {"sf_frames": len(seen_actuals), "sf_fps": 0.0, "sf_jank_pct": 0.0}
    pts = sorted(set(seen_actuals))
    span_s = (pts[-1] - pts[0]) / 1e9
    if span_s <= 0:
        return {"sf_frames": len(pts), "sf_fps": 0.0, "sf_jank_pct": 0.0}
    deltas_ms = [(pts[i] - pts[i - 1]) / 1e6 for i in range(1, len(pts))]
    budget_ms = (refresh_ns / 1e6) * 1.35
    janky = sum(1 for d in deltas_ms if d > budget_ms)
    return {
        "sf_frames": len(pts),
        "sf_fps": round((len(pts) - 1) / span_s, 1),
        "sf_jank_pct": round(janky * 100.0 / len(deltas_ms), 1),
    }


def build_and_install_apk() -> None:
    print("[build] flutter build apk --release --target-platform android-arm64 ...", flush=True)
    proc = subprocess.run(
        ["flutter", "build", "apk", "--release", "--target-platform", "android-arm64"],
        cwd=str(APP_DIR),
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout + "\n" + proc.stderr + "\n")
        raise SystemExit(proc.returncode)
    if not APK_PATH.exists():
        raise RuntimeError(f"APK missing at {APK_PATH}")
    print(f"[adb] installing {APK_PATH} ...", flush=True)
    adb("install", "-r", "-g", str(APK_PATH))


def ensure_app_files_dir_owned() -> None:
    # Check if external files dir already exists and is NOT owned by shell.
    ls_out = adb_shell(f"ls -ld {DEVICE_FILES_DIR}", check=False).stdout.strip()
    if ls_out and " shell " not in ls_out:
        return
    print(f"[adb] bootstrapping app-owned files dir {DEVICE_FILES_DIR} ...", flush=True)
    adb_shell(f"am force-stop {PKG}", check=False)
    adb_shell(f"rm -rf /storage/emulated/0/Android/data/{PKG}", check=False)
    adb_shell(f"am start -S -W -n {ACTIVITY}")
    time.sleep(1.5)
    adb_shell(f"am force-stop {PKG}", check=False)


def push_corpus(corpus_dir: Path) -> None:
    ensure_app_files_dir_owned()
    print(f"[adb] pushing corpus to {DEVICE_FILES_DIR}/corpus ...", flush=True)
    adb_shell(f"rm -rf {DEVICE_FILES_DIR}/corpus")
    adb("push", str(corpus_dir), f"{DEVICE_FILES_DIR}/corpus")


def ensure_screen_awake() -> None:
    adb_shell("input keyevent 224", check=False)
    adb_shell("wm dismiss-keyguard", check=False)
    adb_shell("svc power stayon usb", check=False)


def run_single(
    scenario: str,
    engine: str,
    warmup_sec: int,
    measure_sec: int,
    refresh_hz: float,
    screenshot_path: Path | None = None,
) -> dict[str, Any]:
    adb_shell(f"am force-stop {PKG}", check=False)
    adb_shell(
        f"rm -f {DEVICE_FILES_DIR}/WARMUP_DONE {DEVICE_FILES_DIR}/BENCH_DONE "
        f"{DEVICE_FILES_DIR}/bench_result.json {DEVICE_FILES_DIR}/bench_config.json",
        check=False,
    )

    cfg = {
        "engine": engine,
        "scenario": scenario,
        "warmup_sec": warmup_sec,
        "measure_sec": measure_sec,
        "target_refresh_hz": refresh_hz,
    }
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as tf:
        json.dump(cfg, tf, indent=2)
        cfg_tmp = Path(tf.name)
    try:
        adb("push", str(cfg_tmp), f"{DEVICE_FILES_DIR}/bench_config.json")
    finally:
        cfg_tmp.unlink(missing_ok=True)

    adb_shell(f"am start -S -W -n {ACTIVITY}")

    timeout = warmup_sec + measure_sec + 50
    t0 = time.monotonic()
    warmed = False
    pid: int | None = None
    cpu_t0: int | None = None
    wall_t0 = 0.0
    sf_layer: str | None = None
    sf_refresh_ns = int(1e9 / max(refresh_hz, 30.0))
    sf_actuals: list[int] = []
    screenshot_taken = False

    while time.monotonic() - t0 < timeout:
        if not warmed:
            chk = adb_shell(f"test -f {DEVICE_FILES_DIR}/WARMUP_DONE && echo YES", check=False).stdout.strip()
            if chk == "YES":
                warmed = True
                pid = get_pid()
                if pid is not None:
                    cpu_t0 = read_proc_cpu_ticks(pid)
                wall_t0 = time.monotonic()
                if scenario != "S6":
                    sf_layer = find_sf_layer()
                    if sf_layer:
                        adb_shell(f"dumpsys SurfaceFlinger --latency-clear '{sf_layer}'", check=False)
        else:
            if sf_layer:
                sf_refresh_ns, frames = poll_sf_frames(sf_layer)
                for _, a, _ in frames:
                    sf_actuals.append(a)
            if screenshot_path and not screenshot_taken and scenario != "S6":
                screenshot_taken = True
                adb_shell("screencap -p /data/local/tmp/fastsvg_shot.png", check=False)
                adb("pull", "/data/local/tmp/fastsvg_shot.png", str(screenshot_path), check=False)
            chk_done = adb_shell(f"test -f {DEVICE_FILES_DIR}/BENCH_DONE && echo YES", check=False).stdout.strip()
            if chk_done == "YES":
                break
        time.sleep(0.35 if warmed else 0.15)
    else:
        adb_shell(f"am force-stop {PKG}", check=False)
        raise TimeoutError(f"Timed out waiting for {scenario}/{engine} on Android")

    wall_dt = max(time.monotonic() - wall_t0, 0.001)
    cpu_pct = 0.0
    if pid is not None and cpu_t0 is not None:
        cpu_t1 = read_proc_cpu_ticks(pid)
        if cpu_t1 is not None and cpu_t1 >= cpu_t0:
            # USER_HZ = 100 on Android Linux kernels
            cpu_sec = (cpu_t1 - cpu_t0) / 100.0
            cpu_pct = round(cpu_sec * 100.0 / wall_dt, 1)

    pss_mb, gfx_mb = read_meminfo_pss_mb()
    if screenshot_path and not screenshot_taken:
        adb_shell("screencap -p /data/local/tmp/fastsvg_shot.png", check=False)
        adb("pull", "/data/local/tmp/fastsvg_shot.png", str(screenshot_path), check=False)

    raw_json = adb_shell(f"cat {DEVICE_FILES_DIR}/bench_result.json").stdout
    data = json.loads(raw_json)
    data["os_cpu_pct_mean"] = cpu_pct
    data["os_mem_mb"] = pss_mb
    data["os_graphics_mb"] = gfx_mb
    if sf_layer and sf_actuals:
        data["surfaceflinger"] = compute_sf_metrics(sf_refresh_ns, sf_actuals)

    adb_shell(f"am force-stop {PKG}", check=False)
    return data


def main() -> None:
    parser = argparse.ArgumentParser(description="Run FastSVG on-screen Flutter benchmark on Android.")
    parser.add_argument("--scenarios", default="S1,S2,S3,S4,S5,S6,S7", help="Comma-separated scenario IDs")
    parser.add_argument("--engines", default="", help="Optional comma-separated engine filter")
    parser.add_argument("--warmup", type=int, default=3)
    parser.add_argument("--measure", type=int, default=8)
    parser.add_argument("--cold-repeats", type=int, default=3)
    parser.add_argument("--skip-build", action="store_true")
    parser.add_argument("--skip-push", action="store_true")
    parser.add_argument("--screenshots", action="store_true")
    args = parser.parse_args()

    selected_scenarios = {s.strip() for s in args.scenarios.split(",") if s.strip()}
    engine_filter = {e.strip() for e in args.engines.split(",") if e.strip()}

    corpus_dir = prepare_corpus(DEFAULT_CORPUS)
    device_name, refresh_hz = detect_android_device()
    print(f"[android] device={device_name}, refresh={refresh_hz} Hz", flush=True)

    if not args.skip_build:
        build_and_install_apk()
    if not args.skip_push:
        push_corpus(corpus_dir)

    ensure_screen_awake()

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    shot_dir = ROOT / "build/bench/fastsvg_android_screenshots" / ts
    if args.screenshots:
        shot_dir.mkdir(parents=True, exist_ok=True)

    results: dict[str, dict[str, Any]] = {}
    for sc_id, sc_name, engines in SCENARIO_SPECS:
        if sc_id not in selected_scenarios:
            continue
        print(f"\n=== {sc_id}: {sc_name} ===", flush=True)
        results[sc_id] = {}
        for eng in engines:
            if engine_filter and eng not in engine_filter:
                continue
            shot = (shot_dir / f"{sc_id}_{eng}.png") if args.screenshots else None
            wait_cooldown(f"{sc_id}_{eng}", min_wait=2)
            if sc_id == "S6":
                cold_runs = []
                for r_idx in range(args.cold_repeats):
                    res = run_single(
                        sc_id,
                        eng,
                        0,
                        0,
                        refresh_hz,
                        shot if r_idx == 0 else None,
                    )
                    cold_runs.append(res)
                    time.sleep(1.0)
                agg = aggregate_cold_runs(cold_runs)
                results[sc_id][eng] = agg
                print(
                    f"  {eng:24s} TTFF p50={agg['ttff_ms_p50']:7.2f} ms "
                    f"(runs={agg['ttff_ms_all']}) PSS={agg.get('os_mem_mb_p50', agg['process_rss_mb_p50']):.1f} MB",
                    flush=True,
                )
            else:
                res = run_single(
                    sc_id,
                    eng,
                    args.warmup,
                    args.measure,
                    refresh_hz,
                    shot,
                )
                results[sc_id][eng] = res
                if res.get("target_refresh_hz", 0) > 10:
                    refresh_hz = float(res["target_refresh_hz"])
                ui = res["ui_build_ms"]
                ra = res["raster_gpu_ms"]
                tot = res["total_frame_ms"]
                sf_fps = res.get("surfaceflinger", {}).get("sf_fps", 0.0)
                print(
                    f"  {eng:24s} FPS={res['effective_fps']:5.1f} (SF {sf_fps:5.1f})  "
                    f"UI={ui['p50']:5.2f}/{ui['p95']:5.2f}ms  "
                    f"Raster={ra['p50']:5.2f}/{ra['p95']:5.2f}ms  "
                    f"Tot={tot['p50']:5.2f}/{tot['p95']:5.2f}ms  "
                    f"Jank={res['jank_1x_pct']:4.1f}%  "
                    f"CPU={res.get('os_cpu_pct_mean', 0):5.1f}%  "
                    f"PSS={res.get('os_mem_mb', 0):5.1f}MB",
                    flush=True,
                )

    report = {
        "meta": {
            "platform": "android",
            "platform_label": f"Android (Impeller/Vulkan — {device_name})",
            "device": device_name,
            "target_refresh_hz": refresh_hz,
            "warmup_sec": args.warmup,
            "measure_sec": args.measure,
            "cold_repeats": args.cold_repeats,
            "timestamp": datetime.datetime.now().isoformat(),
        },
        "results": results,
    }
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    json_path = RESULTS_DIR / f"fastsvg_onscreen_android_{ts}.json"
    md_path = RESULTS_DIR / f"fastsvg_onscreen_android_{ts}.md"
    json_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    md_text = format_markdown_report(report)
    md_path.write_text(md_text, encoding="utf-8")
    print(f"\n[done] saved:\n  {json_path}\n  {md_path}\n", flush=True)
    print(md_text)


if __name__ == "__main__":
    main()
