#!/usr/bin/env python3
from __future__ import annotations
"""
End-to-End On-Screen Display Stress Benchmark Orchestrator for iOS (iPhone 16, 60 Hz, A18).

Compares 4 Release AOT on-screen stacks across 5 real-world stress scenarios (S1..S5):
  1. fastlottie_raster : Flutter --release (Impeller/Metal) + FastLottieRenderMode.raster()
  2. fastlottie_vector : Flutter --release (Impeller/Metal) + FastLottieRenderMode.vector()
  3. dotlottie_ios     : Native iOS Release (Swift -O WMO) + dotlottie-ios 0.18.0 (ThorVG)
  4. lottie_ios        : Native iOS Release (Swift -O WMO) + lottie-spm 4.6.1 (automatic: CA/MainThread)

Metrics are collected identically inside both processes via Mach task_info(TASK_VM_INFO)
(phys_footprint = exact Xcode Memory Gauge & iOS Jetsam metric), task_info(MACH_TASK_BASIC_INFO +
TASK_THREAD_TIMES_INFO) (all-thread CPU%, 100% = 1 full core), and ProcessInfo.thermalState.
"""

import argparse
import datetime
import json
import select
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BENCH_DIR = ROOT / "benchmark"
RESULTS_DIR = BENCH_DIR / "results"
BUILD_DIR = ROOT / "build" / "bench"
CORPUS_SRC = BUILD_DIR / "corpus"
IOS_DIR = BUILD_DIR / "ios"
CACHE_DIR = IOS_DIR / "onscreen_cache"
DERIVED_DATA = IOS_DIR / "DerivedData"

DEFAULT_DEVICE = "00008140-001171A81468401C"  # iPhone 16 (USB)
FL_BUNDLE = "com.example.fastlottieExample"
LIBS_BUNDLE = "com.fastlottie.iosbench"
FL_APP = ROOT / "example" / "build" / "ios" / "iphoneos" / "Runner.app"
LIBS_APP = DERIVED_DATA / "Build" / "Products" / "Release-iphoneos" / "IosLottieBench.app"
LIBS_PROJ_DIR = BENCH_DIR / "ios_lottie_bench"

WARMUP_SEC = 3
MEASURE_SEC = 10

ALL_ENGINES = [
    ("fastlottie_raster", "FastLottie Raster"),
    ("fastlottie_vector", "FastLottie Vector (GPU)"),
    ("dotlottie_ios", "dotlottie-ios 0.18.0"),
    ("lottie_ios", "lottie-ios 4.6.1"),
]

ALL_SCENARIOS = [
    ("S1", "Chat Sticker Grid (16 unique, 4×4, 88pt)"),
    ("S2", "Emoji Wall (24× shared tg_vicat_1, 80pt)"),
    ("S3", "Full-Screen Hero (1× 380×380pt = 1140×1140px)"),
    ("S4", "Continuous Scroll Feed (240 stickers, 600pt/s)"),
    ("S5", "Cold Launch Storm (16 unique TTFF)"),
]

THERMAL_NAMES = {0: "nominal", 1: "fair", 2: "serious", 3: "critical"}


def run(cmd: list[str], *, cwd: Path | None = None, check: bool = True, capture: bool = False) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=capture)


def devicectl(device: str, *args: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    return run(["xcrun", "devicectl", "device", *args, "--device", device], check=check, capture=capture)


def copy_to_app(device: str, bundle_id: str, src: Path, dst_rel: str, *, remove_existing: bool = False) -> None:
    cmd = [
        "xcrun", "devicectl", "device", "copy", "to",
        "--device", device,
        "--domain-type", "appDataContainer",
        "--domain-identifier", bundle_id,
        "--source", str(src),
        "--destination", dst_rel,
    ]
    if remove_existing and src.is_dir():
        cmd.extend(["--remove-existing-content", "true"])
    run(cmd, capture=True)


def copy_from_app(device: str, bundle_id: str, src_rel: str, dst: Path) -> bool:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists():
        dst.unlink()
    res = run(
        [
            "xcrun", "devicectl", "device", "copy", "from",
            "--device", device,
            "--domain-type", "appDataContainer",
            "--domain-identifier", bundle_id,
            "--source", src_rel,
            "--destination", str(dst),
        ],
        check=False,
        capture=True,
    )
    return res.returncode == 0 and dst.exists()


def prepare_relative_corpus() -> Path:
    src_manifest = CORPUS_SRC / "manifest.tsv"
    if not src_manifest.exists():
        raise FileNotFoundError(
            f"Missing {src_manifest}. Run benchmark/run_benchmark.py first to materialize the 16-fixture corpus."
        )
    out_dir = IOS_DIR / "corpus_stage"
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.mkdir(parents=True)

    rel_lines: list[str] = []
    for raw in src_manifest.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            rel_lines.append(raw)
            continue
        cols = line.split("\t")
        if len(cols) < 3:
            continue
        src_file = Path(cols[2])
        if not src_file.exists():
            src_file = CORPUS_SRC / src_file.name
        shutil.copy2(src_file, out_dir / src_file.name)
        cols[2] = f"corpus/{src_file.name}"
        rel_lines.append("\t".join(cols))
    (out_dir / "manifest.tsv").write_text("\n".join(rel_lines) + "\n", encoding="utf-8")
    return out_dir


def build_flutter() -> None:
    print("\n[Build] Flutter iOS --release (bench_onscreen_flutter.dart)...", flush=True)
    run(
        ["flutter", "build", "ios", "--release", "-t", "../benchmark/bench_onscreen_flutter.dart"],
        cwd=ROOT / "example",
    )


def build_native_ios() -> None:
    print("\n[Build] Native iOS Release (xcodegen + xcodebuild)...", flush=True)
    dot_dir = IOS_DIR / "deps" / "dotlottie-ios"
    if not dot_dir.exists():
        dot_dir.parent.mkdir(parents=True, exist_ok=True)
        print("  -> Shallow-cloning dotlottie-ios v0.18.0...", flush=True)
        run([
            "git", "clone", "--depth", "1", "--branch", "v0.18.0",
            "https://github.com/LottieFiles/dotlottie-ios.git", str(dot_dir),
        ])
    run(["xcodegen", "generate"], cwd=LIBS_PROJ_DIR)
    DERIVED_DATA.mkdir(parents=True, exist_ok=True)
    run(
        [
            "xcodebuild",
            "-project", str(LIBS_PROJ_DIR / "IosLottieBench.xcodeproj"),
            "-scheme", "IosLottieBench",
            "-configuration", "Release",
            "-destination", "generic/platform=iOS",
            "-derivedDataPath", str(DERIVED_DATA),
            "-allowProvisioningUpdates",
            "build",
        ],
        cwd=LIBS_PROJ_DIR,
    )


def install_apps(device: str, need_flutter: bool, need_native: bool) -> None:
    print("\n[Install] Installing Release apps on iPhone...", flush=True)
    if need_flutter:
        if not FL_APP.exists():
            raise FileNotFoundError(f"Missing {FL_APP}; run without --skip-build.")
        run(["xcrun", "devicectl", "device", "install", "app", "--device", device, str(FL_APP)])
    if need_native:
        if not LIBS_APP.exists():
            raise FileNotFoundError(f"Missing {LIBS_APP}; run without --skip-build.")
        run(["xcrun", "devicectl", "device", "install", "app", "--device", device, str(LIBS_APP)])


def push_corpus(device: str, need_flutter: bool, need_native: bool) -> None:
    print("\n[Corpus] Staging & copying 16-fixture corpus into app containers...", flush=True)
    stage = prepare_relative_corpus()
    if need_flutter:
        copy_to_app(device, FL_BUNDLE, stage, "Documents/corpus")
        print(f"  -> Copied corpus to {FL_BUNDLE}/Documents/corpus", flush=True)
    if need_native:
        copy_to_app(device, LIBS_BUNDLE, stage, "Documents/corpus")
        print(f"  -> Copied corpus to {LIBS_BUNDLE}/Documents/corpus", flush=True)


def run_one(
    device: str,
    engine_key: str,
    scenario: str,
    *,
    warmup_sec: int,
    measure_sec: int,
    lottie_engine: str,
) -> dict:
    is_flutter = engine_key.startswith("fastlottie_")
    bundle_id = FL_BUNDLE if is_flutter else LIBS_BUNDLE

    time.sleep(3.5)  # brief cooldown between runs
    print(f"\n>>> [{engine_key}] Scenario {scenario}...", flush=True)

    cfg: dict[str, object] = {
        "scenario": scenario,
        "warmup_sec": warmup_sec,
        "measure_sec": measure_sec,
    }
    if is_flutter:
        cfg["mode"] = "vector" if engine_key == "fastlottie_vector" else "raster"
    else:
        cfg["engine"] = engine_key
        cfg["rendering_engine"] = lottie_engine

    cfg_local = IOS_DIR / "stress_config.json"
    cfg_local.parent.mkdir(parents=True, exist_ok=True)
    cfg_local.write_text(json.dumps(cfg), encoding="utf-8")
    copy_to_app(device, bundle_id, cfg_local, "Documents/stress_config.json")

    # Clear stale STRESS_DONE / STRESS_ERROR via launching (the app deletes them on boot)
    # Wait at least 3s before polling STRESS_DONE so we never read a previous run's marker.
    launch_cmd = [
        "xcrun", "devicectl", "device", "process", "launch",
        "--device", device,
        "--terminate-existing",
        "--environment-variables", json.dumps({
            "MTL_HUD_ENABLED": "0",
            "MTL_DEBUG_LAYER": "0",
            "MTL_SHADER_VALIDATION": "0",
        }),
        "--console",
        bundle_id,
    ]
    proc = subprocess.Popen(
        launch_cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
    )

    timeout_s = (15 if scenario == "S5" else warmup_sec + measure_sec + 40)
    t0 = time.monotonic()
    last_poll = t0
    done_ok = False
    err_msg: str | None = None
    console_tail: list[str] = []

    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        while time.monotonic() - t0 < timeout_s:
            if proc.stdout is not None:
                rlist, _, _ = select.select([proc.stdout], [], [], 0.25)
                if rlist:
                    line = proc.stdout.readline()
                    if line:
                        s = line.strip()
                        console_tail.append(s)
                        if len(console_tail) > 40:
                            console_tail.pop(0)
                        if "FASTLOTTIE_STRESS_DONE:" in s:
                            done_ok = True
                            break
                        if "FASTLOTTIE_STRESS_ERROR:" in s:
                            err_msg = s
                            break
                        if "The operation couldn’t be completed" in s or "Locked" in s or "locked" in s:
                            if "lock" in s.lower() and ("device" in s.lower() or "passcode" in s.lower()):
                                err_msg = f"Device appears locked: {s}"
                                break
            else:
                time.sleep(0.25)

            elapsed = time.monotonic() - t0
            min_poll = 2.0 if scenario == "S5" else (warmup_sec + measure_sec + 1.0)
            if elapsed >= min_poll and (time.monotonic() - last_poll) >= 3.0:
                last_poll = time.monotonic()
                if copy_from_app(device, bundle_id, "Documents/STRESS_ERROR", td_path / "err"):
                    err_msg = (td_path / "err").read_text(encoding="utf-8", errors="replace")
                    break
                if copy_from_app(device, bundle_id, "Documents/STRESS_DONE", td_path / "done"):
                    done_ok = True
                    break

            if proc.poll() is not None and not done_ok:
                # Process ended; check if result was written right before exit
                if copy_from_app(device, bundle_id, "Documents/STRESS_ERROR", td_path / "err"):
                    err_msg = (td_path / "err").read_text(encoding="utf-8", errors="replace")
                elif copy_from_app(device, bundle_id, "Documents/STRESS_DONE", td_path / "done"):
                    done_ok = True
                break

    # Stop console watcher and app cleanly
    try:
        if proc.poll() is None:
            proc.terminate()
            proc.wait(timeout=3)
    except Exception:
        try:
            proc.kill()
        except Exception:
            pass

    if err_msg:
        raise RuntimeError(f"{engine_key} {scenario} failed: {err_msg}\nTail:\n" + "\n".join(console_tail[-12:]))
    if not done_ok:
        raise TimeoutError(f"Timed out waiting for {engine_key} {scenario}.\nTail:\n" + "\n".join(console_tail[-12:]))

    local_res = CACHE_DIR / f"{engine_key}_{scenario}.json"
    if not copy_from_app(device, bundle_id, "Documents/stress_result.json", local_res):
        raise RuntimeError(f"Failed to pull stress_result.json for {engine_key} {scenario}")

    data = json.loads(local_res.read_text(encoding="utf-8"))
    os_m = data.get("os_metrics") or {}
    th = THERMAL_NAMES.get(os_m.get("thermal_state", -1), str(os_m.get("thermal_state")))
    extra = ""
    if is_flutter and engine_key == "fastlottie_raster":
        ct = data.get("cache_telemetry") or {}
        extra = f" | hw={os_m.get('hardware_surface_active')} surf_pres={ct.get('surface_presents_window', 0)} gpu={ct.get('gpu_mib', 0):.1f}M"
    elif engine_key == "lottie_ios":
        extra = f" | CA={data.get('lottie_core_animation_views', 0)} MT={data.get('lottie_main_thread_views', 0)}"
    print(
        f"  => FPS={os_m.get('delivered_fps', 0)} | UI p50/p95={data.get('ui_p50_ms', 0)}/{data.get('ui_p95_ms', 0)}ms | "
        f"Total p50/p95={data.get('total_p50_ms', 0)}/{data.get('total_p95_ms', 0)}ms | "
        f"jank={data.get('jank_pct_total', 0)}% | CPU={os_m.get('cpu_pct_all_threads', 0)}% | "
        f"FP={os_m.get('phys_footprint_mib', 0)}MiB (pk {os_m.get('phys_footprint_peak_mib', 0)}) | "
        f"TTFF={data.get('ttff_ms', 0)}ms | th={th}{extra}",
        flush=True,
    )
    return data


def format_report(full: dict, engines: list[tuple[str, str]], scenarios: list[tuple[str, str]]) -> str:
    results = full["results"]
    lines: list[str] = []
    lines.append("# End-to-End On-Screen Display Stress Test Report — iPhone 16 (60 Hz, A18)\n")
    lines.append("## 1. Environment & Measurement Protocol\n")
    lines.append(f"- **Device:** {full['device']}")
    lines.append(f"- **Timestamp:** {full['timestamp']}")
    lines.append("- **4 On-Screen Configurations (Release AOT):**")
    lines.append("  1. `FastLottie Raster`: Flutter `--release` (Impeller/Metal) · `FastLottieRenderMode.raster()`")
    lines.append("  2. `FastLottie Vector (GPU)`: Flutter `--release` (Impeller/Metal) · `FastLottieRenderMode.vector()`")
    lines.append("  3. `dotlottie-ios 0.18.0`: Native iOS Release (Swift `-O -wholemodule`) · `DotLottieAnimation.view()` (ThorVG)")
    lines.append("  4. `lottie-ios 4.6.1`: Native iOS Release (Swift `-O -wholemodule`) · `LottieAnimationView` (`renderingEngine: .automatic`)")
    lines.append(f"- **Measurement window:** {full['warmup_sec']}s warmup + {full['measure_sec']}s steady-state (~600 frames @ 60 Hz, budget `16.67 ms`).")
    lines.append("- **Synchronized metrics (identical in both apps):**")
    lines.append("  - **RAM (`phys_footprint`):** `task_info(TASK_VM_INFO).phys_footprint` — matches Xcode Memory Gauge & iOS Jetsam (includes dirty heap, compressed memory, `IOSurface`, and process-owned Metal GPU buffers).")
    lines.append("  - **CPU%:** `task_info(MACH_TASK_BASIC_INFO + TASK_THREAD_TIMES_INFO)` — total user + system time across all threads (`100%` = 1 full core).")
    lines.append("  - **FPS / Frame timing:** Flutter uses `FrameTiming` (`UI`, `Raster`, `Total` + `rasterFinish` delta); native iOS uses `CADisplayLink` (`.common` mode) for delivered FPS & vsync gaps `> 25 ms`, and `CFRunLoopObserver` for main-thread busy time (`UI p50/p95`). Note that `lottie-ios` in `CoreAnimation` mode offloads part of rendering/VRAM to `backboardd`.\n")

    lines.append("## 2. Results by Stress Scenario\n")
    for sc_id, sc_title in scenarios:
        if sc_id not in results:
            continue
        lines.append(f"### {sc_id} — {sc_title}\n")
        if sc_id == "S5":
            lines.append("| Configuration | Load/Parse 16 files (ms) | Cold TTFF (ms) | phys_footprint (MiB) | Internal / Compressed (MiB) | Notes |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | :--- |")
            for ek, elabel in engines:
                if ek not in results[sc_id]:
                    continue
                r = results[sc_id][ek]
                os_m = r["os_metrics"]
                note = ""
                if ek == "fastlottie_raster":
                    note = f"hw={os_m.get('hardware_surface_active', False)}"
                elif ek == "lottie_ios":
                    note = f"CA={r.get('lottie_core_animation_views', 0)}, MT={r.get('lottie_main_thread_views', 0)}"
                elif ek == "dotlottie_ios":
                    note = "Reads JSON only; DotLottie initializes lazily on view mount"
                lines.append(
                    f"| **{elabel}** | **{r['load_ms']:.1f}** | {r['ttff_ms']:.1f} | "
                    f"**{os_m['phys_footprint_mib']:.1f}** | "
                    f"{os_m.get('internal_mib', 0):.1f} / {os_m.get('compressed_mib', 0):.1f} | {note} |"
                )
            lines.append("")
        else:
            lines.append(
                "| Configuration | **Delivered FPS** | **UI p50 / p95 (ms)** | **Raster p95 (ms)** | "
                "**Total p50 / p95 (ms)** | **Jank (%)** | **CPU% (all)** | **Footprint end / peak (MiB)** | Thermal |"
            )
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | :--- |")
            for ek, elabel in engines:
                if ek not in results[sc_id]:
                    continue
                r = results[sc_id][ek]
                os_m = r["os_metrics"]
                th = THERMAL_NAMES.get(os_m.get("thermal_state", -1), "?")
                raster_col = f"{r['raster_p95_ms']:.2f}" if ek.startswith("fastlottie_") else "—"
                lines.append(
                    f"| **{elabel}** | **{os_m.get('delivered_fps', 0):.1f}** | "
                    f"{r['ui_p50_ms']:.2f} / {r['ui_p95_ms']:.2f} | {raster_col} | "
                    f"**{r['total_p50_ms']:.2f} / {r['total_p95_ms']:.2f}** | "
                    f"**{r['jank_pct_total']:.1f}%** | **{os_m.get('cpu_pct_all_threads', 0):.1f}%** | "
                    f"**{os_m.get('phys_footprint_mib', 0):.1f}** / {os_m.get('phys_footprint_peak_mib', 0):.1f} | {th} |"
                )
            lines.append("")

    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description="Run iOS on-screen Lottie stress benchmarks.")
    parser.add_argument("--device", default=DEFAULT_DEVICE, help="iOS device UDID or CoreDevice ID")
    parser.add_argument("--engines", default=",".join(k for k, _ in ALL_ENGINES))
    parser.add_argument("--scenarios", default=",".join(k for k, _ in ALL_SCENARIOS))
    parser.add_argument("--warmup", type=int, default=WARMUP_SEC)
    parser.add_argument("--measure", type=int, default=MEASURE_SEC)
    parser.add_argument("--lottie-engine", default="automatic", choices=["automatic", "coreAnimation", "mainThread"])
    parser.add_argument("--skip-build", action="store_true")
    parser.add_argument("--skip-install", action="store_true")
    parser.add_argument("--skip-corpus", action="store_true")
    parser.add_argument("--resume", action="store_true")
    parser.add_argument("--tag", default="", help="Optional suffix for backup JSON in build/bench/ios/")
    args = parser.parse_args()

    wanted_engines = set(args.engines.split(","))
    wanted_scenarios = set(args.scenarios.split(","))
    engines = [e for e in ALL_ENGINES if e[0] in wanted_engines]
    scenarios = [s for s in ALL_SCENARIOS if s[0] in wanted_scenarios]

    need_flutter = any(k.startswith("fastlottie_") for k, _ in engines)
    need_native = any(not k.startswith("fastlottie_") for k, _ in engines)

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    if not args.skip_build:
        if need_flutter:
            build_flutter()
        if need_native:
            build_native_ios()
    if not args.skip_install:
        install_apps(args.device, need_flutter, need_native)
    if not args.skip_corpus:
        push_corpus(args.device, need_flutter, need_native)

    results: dict[str, dict[str, dict]] = {}
    for sc_id, _ in ALL_SCENARIOS:
        results[sc_id] = {}
        for ek, _ in ALL_ENGINES:
            cached = CACHE_DIR / f"{ek}_{sc_id}.json"
            if sc_id in wanted_scenarios and ek in wanted_engines:
                if args.resume and cached.exists():
                    print(f">>> Reusing cached {ek} {sc_id}", flush=True)
                    results[sc_id][ek] = json.loads(cached.read_text(encoding="utf-8"))
                else:
                    results[sc_id][ek] = run_one(
                        args.device, ek, sc_id,
                        warmup_sec=args.warmup,
                        measure_sec=args.measure,
                        lottie_engine=args.lottie_engine,
                    )
            elif cached.exists():
                results[sc_id][ek] = json.loads(cached.read_text(encoding="utf-8"))
        if not results[sc_id]:
            del results[sc_id]

    full = {
        "timestamp": datetime.datetime.now().isoformat(timespec="seconds"),
        "device": "iPhone 16 (iPhone17,3, Apple A18, iOS 27.2.1, 1179×2556, DPR 3.0, 60 Hz)",
        "warmup_sec": args.warmup,
        "measure_sec": args.measure,
        "lottie_rendering_engine": args.lottie_engine,
        "results": results,
    }

    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    out_json = RESULTS_DIR / "results_onscreen_iphone16.json"
    out_md = RESULTS_DIR / "report_onscreen_iphone16.md"
    out_json.write_text(json.dumps(full, indent=2), encoding="utf-8")
    out_md.write_text(format_report(full, ALL_ENGINES, ALL_SCENARIOS), encoding="utf-8")
    if args.tag:
        backup = IOS_DIR / f"results_onscreen_iphone16_{args.tag}.json"
        shutil.copy2(out_json, backup)
        print(f"Backup saved to {backup}", flush=True)
    print(f"\nDone! Results saved to:\n  - {out_json}\n  - {out_md}", flush=True)


if __name__ == "__main__":
    main()
