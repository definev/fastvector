#!/usr/bin/env python3
"""End-to-End On-Screen Flutter AOT Release Benchmark Orchestrator for macOS.

Compares FastSVG (raster & vector) vs flutter_svg (SVG, .vec, ColorFilter)
vs jovial_svg on real macOS Impeller/Metal across scenarios S1..S6.
"""

from __future__ import annotations

import argparse
import datetime
import json
import os
import platform
import re
import shutil
import statistics
import subprocess
import sys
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
WORK_DIR = ROOT / "build/bench/fastsvg_macos_work"
APP_BINARY = (
    APP_DIR
    / "build/macos/Build/Products/Release/fastsvg_onscreen_bench.app"
    / "Contents/MacOS/fastsvg_onscreen_bench"
)


def detect_macos_hardware() -> tuple[str, float]:
    chip = platform.machine()
    try:
        out = subprocess.check_output(
            ["sysctl", "-n", "machdep.cpu.brand_string"], text=True
        ).strip()
        if out:
            chip = out
    except Exception:
        pass
    refresh_hz = 60.0
    try:
        disp = subprocess.check_output(
            ["system_profiler", "SPDisplaysDataType"], text=True
        )
        m = re.search(r"@\s*(\d+(?:\.\d+)?)\s*Hz", disp)
        if m:
            refresh_hz = float(m.group(1))
        elif "Liquid Retina XDR" in disp or "ProMotion" in disp:
            refresh_hz = 120.0
    except Exception:
        pass
    os_ver = platform.mac_ver()[0]
    return f"{chip} (macOS {os_ver})", refresh_hz


def build_macos_release() -> None:
    print("[build] flutter build macos --release ...", flush=True)
    proc = subprocess.run(
        ["flutter", "build", "macos", "--release"],
        cwd=str(APP_DIR),
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout + "\n" + proc.stderr + "\n")
        raise SystemExit(proc.returncode)
    if not APP_BINARY.exists():
        raise RuntimeError(f"Release binary not found at {APP_BINARY}")
    print(f"[build] ready: {APP_BINARY}", flush=True)


def sample_ps(pid: int) -> tuple[float, float] | None:
    proc = subprocess.run(
        ["ps", "-o", "%cpu=,rss=", "-p", str(pid)],
        capture_output=True,
        text=True,
    )
    if proc.returncode != 0:
        return None
    parts = proc.stdout.strip().split()
    if len(parts) < 2:
        return None
    try:
        cpu = float(parts[0])
        rss_mb = float(parts[1]) / 1024.0
        return cpu, rss_mb
    except ValueError:
        return None


def run_single(
    scenario: str,
    engine: str,
    warmup_sec: int,
    measure_sec: int,
    refresh_hz: float,
    corpus_dir: Path,
    screenshot_path: Path | None = None,
) -> dict[str, Any]:
    WORK_DIR.mkdir(parents=True, exist_ok=True)
    corpus_link = WORK_DIR / "corpus"
    if corpus_link.is_symlink() or corpus_link.exists():
        if corpus_link.is_symlink():
            corpus_link.unlink()
        else:
            shutil.rmtree(corpus_link)
    corpus_link.symlink_to(corpus_dir.resolve())

    for marker in ("WARMUP_DONE", "BENCH_DONE", "bench_result.json"):
        p = WORK_DIR / marker
        if p.exists():
            p.unlink()

    cfg = {
        "engine": engine,
        "scenario": scenario,
        "warmup_sec": warmup_sec,
        "measure_sec": measure_sec,
        "target_refresh_hz": refresh_hz,
    }
    (WORK_DIR / "bench_config.json").write_text(
        json.dumps(cfg, indent=2), encoding="utf-8"
    )

    env = os.environ.copy()
    env["FASTSVG_BENCH_DIR"] = str(WORK_DIR)

    proc = subprocess.Popen(
        [str(APP_BINARY)],
        env=env,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
    )

    warmup_marker = WORK_DIR / "WARMUP_DONE"
    done_marker = WORK_DIR / "BENCH_DONE"
    result_file = WORK_DIR / "bench_result.json"

    timeout = warmup_sec + measure_sec + 45
    t0 = time.monotonic()
    warmed = False
    cpu_samples: list[float] = []
    rss_samples: list[float] = []
    screenshot_taken = False

    try:
        while time.monotonic() - t0 < timeout:
            if not warmed and warmup_marker.exists():
                warmed = True
            if warmed and proc.poll() is None:
                s = sample_ps(proc.pid)
                if s is not None:
                    cpu_samples.append(s[0])
                    rss_samples.append(s[1])
                if screenshot_path and not screenshot_taken and scenario != "S6":
                    screenshot_taken = True
                    subprocess.run(
                        ["screencapture", "-x", "-R80,80,1024,768", str(screenshot_path)],
                        capture_output=True,
                    )
            if done_marker.exists() and result_file.exists():
                if screenshot_path and not screenshot_taken:
                    screenshot_taken = True
                    subprocess.run(
                        ["screencapture", "-x", "-R80,80,1024,768", str(screenshot_path)],
                        capture_output=True,
                    )
                break
            if proc.poll() is not None and not done_marker.exists():
                err = proc.stderr.read().decode("utf-8", errors="replace") if proc.stderr else ""
                raise RuntimeError(
                    f"App exited early (code={proc.returncode}) on {scenario}/{engine}: {err}"
                )
            time.sleep(0.25 if warmed else 0.05)

        if not result_file.exists():
            raise TimeoutError(f"Timed out waiting for {scenario}/{engine}")

        data = json.loads(result_file.read_text(encoding="utf-8"))
        if cpu_samples:
            data["os_cpu_pct_mean"] = round(statistics.mean(cpu_samples), 1)
            data["os_cpu_pct_peak"] = round(max(cpu_samples), 1)
        if rss_samples:
            data["os_mem_mb"] = round(max(rss_samples), 1)
        return data
    finally:
        try:
            proc.wait(timeout=3)
        except subprocess.TimeoutExpired:
            proc.terminate()
            try:
                proc.wait(timeout=2)
            except subprocess.TimeoutExpired:
                proc.kill()
        if proc.stderr:
            proc.stderr.close()


def main() -> None:
    parser = argparse.ArgumentParser(description="Run FastSVG on-screen Flutter benchmark on macOS.")
    parser.add_argument("--scenarios", default="S1,S2,S3,S4,S5,S6,S7", help="Comma-separated scenario IDs")
    parser.add_argument("--engines", default="", help="Optional comma-separated engine filter")
    parser.add_argument("--warmup", type=int, default=3)
    parser.add_argument("--measure", type=int, default=8)
    parser.add_argument("--cold-repeats", type=int, default=3)
    parser.add_argument("--skip-build", action="store_true")
    parser.add_argument("--screenshots", action="store_true")
    args = parser.parse_args()

    selected_scenarios = {s.strip() for s in args.scenarios.split(",") if s.strip()}
    engine_filter = {e.strip() for e in args.engines.split(",") if e.strip()}

    corpus_dir = prepare_corpus(DEFAULT_CORPUS)
    if not args.skip_build:
        build_macos_release()
    elif not APP_BINARY.exists():
        raise SystemExit(f"Missing release binary {APP_BINARY}; run without --skip-build")

    device_name, refresh_hz = detect_macos_hardware()
    print(f"[macos] device={device_name}, refresh={refresh_hz} Hz", flush=True)

    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    shot_dir = ROOT / "build/bench/fastsvg_macos_screenshots" / ts
    if args.screenshots:
        shot_dir.mkdir(parents=True, exist_ok=True)

    # Keep display awake and prevent App Nap during the run.
    caff = subprocess.Popen(["caffeinate", "-d", "-i"])
    results: dict[str, dict[str, Any]] = {}
    try:
        for sc_id, sc_name, engines in SCENARIO_SPECS:
            if sc_id not in selected_scenarios:
                continue
            print(f"\n=== {sc_id}: {sc_name} ===", flush=True)
            results[sc_id] = {}
            for eng in engines:
                if engine_filter and eng not in engine_filter:
                    continue
                shot = (shot_dir / f"{sc_id}_{eng}.png") if args.screenshots else None
                if sc_id == "S6":
                    cold_runs = []
                    for r_idx in range(args.cold_repeats):
                        res = run_single(
                            sc_id,
                            eng,
                            0,
                            0,
                            refresh_hz,
                            corpus_dir,
                            shot if r_idx == 0 else None,
                        )
                        cold_runs.append(res)
                        time.sleep(0.6)
                    agg = aggregate_cold_runs(cold_runs)
                    results[sc_id][eng] = agg
                    print(
                        f"  {eng:24s} TTFF p50={agg['ttff_ms_p50']:7.2f} ms "
                        f"(runs={agg['ttff_ms_all']}) RSS={agg.get('os_mem_mb_p50', agg['process_rss_mb_p50']):.1f} MB",
                        flush=True,
                    )
                else:
                    res = run_single(
                        sc_id,
                        eng,
                        args.warmup,
                        args.measure,
                        refresh_hz,
                        corpus_dir,
                        shot,
                    )
                    results[sc_id][eng] = res
                    if res.get("target_refresh_hz", 0) > 10:
                        refresh_hz = float(res["target_refresh_hz"])
                    ui = res["ui_build_ms"]
                    ra = res["raster_gpu_ms"]
                    tot = res["total_frame_ms"]
                    print(
                        f"  {eng:24s} FPS={res['effective_fps']:5.1f}  "
                        f"UI={ui['p50']:5.2f}/{ui['p95']:5.2f}ms  "
                        f"Raster={ra['p50']:5.2f}/{ra['p95']:5.2f}ms  "
                        f"Tot={tot['p50']:5.2f}/{tot['p95']:5.2f}ms  "
                        f"Jank={res['jank_1x_pct']:4.1f}%  "
                        f"CPU={res.get('os_cpu_pct_mean', 0):5.1f}%  "
                        f"RSS={res.get('os_mem_mb', res['process_rss_mb']):5.1f}MB",
                        flush=True,
                    )
                    time.sleep(1.0)
    finally:
        caff.terminate()

    report = {
        "meta": {
            "platform": "macos",
            "platform_label": "macOS (Impeller/Metal)",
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
    json_path = RESULTS_DIR / f"fastsvg_onscreen_macos_{ts}.json"
    md_path = RESULTS_DIR / f"fastsvg_onscreen_macos_{ts}.md"
    json_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    md_text = format_markdown_report(report)
    md_path.write_text(md_text, encoding="utf-8")
    print(f"\n[done] saved:\n  {json_path}\n  {md_path}\n", flush=True)
    print(md_text)


if __name__ == "__main__":
    main()
