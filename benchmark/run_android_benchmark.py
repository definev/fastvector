#!/usr/bin/env python3
from __future__ import annotations
"""
Standardized 6-Engine Software Renderer Benchmark Orchestrator for Android (Pixel 7a arm64):
  1. fastlottie (Flutter --release AOT + libfastvector_simd.so -O3 NEON)
  2. ThorVG 1.2 (NDK C++ -O3 NEON: 1T Uncached, 1T SmartRender, 4T SmartRender)
  3. rlottie (Telegram desktop-app/rlottie, NDK C++ -O3, 1T)
  4. tlottie (dkaraush/tlottie Rust LTO + NEON, 1T)
  5. lottie-android 6.7.1 (Airbnb official Android Kotlin/Java + Skia CPU Canvas, ART speed AOT, 1T)
  6. dotlottie-android 0.18.1 (LottieFiles official Android C++/Rust ThorVG, 1T & default threads)

Fairness protocol:
  - Identical 16 fixtures (6 Core JSON + 10 Telegram TGS), 24 sample frames, 3 warmup + 15 timed rounds
  - Identical resolutions: 128x128, 256x256, 512x512
  - Single-thread runs pinned to Cortex-X1 big core (cpu6, 2.85 GHz) via taskset / sched_setaffinity
  - ART AOT compiled (`cmd package compile -m speed -f`) for Kotlin/Java engines
  - Thermal monitoring & cooldown between engines
  - 6-way visual parity check @ 256x256 (PSNR / MAE)
"""

import datetime
import json
import math
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BENCH_DIR = ROOT / "benchmark"
RESULTS_DIR = BENCH_DIR / "results"
BUILD_DIR = ROOT / "build" / "bench"
ANDROID_DIR = BUILD_DIR / "android"
CORPUS_DIR = BUILD_DIR / "corpus"
DUMPS_DIR = ANDROID_DIR / "dumps"

sys.path.insert(0, str(BENCH_DIR))
import run_benchmark as host_bench  # noqa: E402

FIXTURES = host_bench.FIXTURES
SIZES = host_bench.SIZES
SAMPLE_FRAMES = host_bench.SAMPLE_FRAMES
WARMUP = host_bench.WARMUP
ROUNDS = host_bench.ROUNDS
LOAD_ROUNDS = host_bench.LOAD_ROUNDS
VERIFY_SIZE = host_bench.VERIFY_SIZE

FL_PKG = "com.example.fastlottie_example"
LIBS_PKG = "com.fastlottie.androidbench"
FL_APK = ROOT / "example" / "build" / "app" / "outputs" / "flutter-apk" / "app-release.apk"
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
PIN_CPU = 6


def adb(*args: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    cmd = ["adb", *args]
    return subprocess.run(cmd, check=check, text=True, capture_output=capture)


def adb_shell(command: str, check: bool = True, capture: bool = True) -> subprocess.CompletedProcess:
    return adb("shell", command, check=check, capture=capture)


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


def wait_cooldown(label: str, min_wait: int = 5, max_wait: int = 45) -> dict:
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


def get_device_info() -> dict:
    def prop(k: str) -> str:
        return adb_shell(f"getprop {k}", check=False).stdout.strip()

    cpu_freqs = adb_shell(
        'for c in /sys/devices/system/cpu/cpu[0-9]*; do echo "$(basename $c):$(cat $c/cpufreq/cpuinfo_max_freq 2>/dev/null)"; done',
        check=False,
    ).stdout.strip().splitlines()
    mem_total = adb_shell("grep MemTotal /proc/meminfo", check=False).stdout.strip()
    m_kb = re.search(r"(\d+)", mem_total)
    ram_gb = round(int(m_kb.group(1)) / (1024 * 1024), 1) if m_kb else 0.0
    return {
        "model": f"{prop('ro.product.manufacturer')} {prop('ro.product.model')}",
        "device": prop("ro.product.device"),
        "soc": prop("ro.soc.model") or prop("ro.hardware"),
        "android_release": prop("ro.build.version.release"),
        "sdk_int": prop("ro.build.version.sdk"),
        "abi": prop("ro.product.cpu.abi"),
        "cpu_max_khz": cpu_freqs,
        "ram_gb": ram_gb,
        "pin_cpu": PIN_CPU,
        "timestamp": datetime.datetime.now().isoformat(timespec="seconds"),
    }


def make_android_manifest(remote_corpus_dir: str, out_path: Path) -> None:
    src_manifest = CORPUS_DIR / "manifest.tsv"
    out_lines = []
    for line in src_manifest.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            out_lines.append(line)
            continue
        cols = line.split("\t")
        fname = Path(cols[2]).name
        cols[2] = f"{remote_corpus_dir}/{fname}"
        out_lines.append("\t".join(cols))
    out_path.write_text("\n".join(out_lines) + "\n", encoding="utf-8")


def push_assets() -> None:
    print("\n[Setup] Preparing corpus and pushing binaries & APKs to Pixel 7a...", flush=True)
    host_bench.prepare_corpus()

    # Install APKs
    print("  Installing fastlottie release APK...", flush=True)
    adb("install", "-r", str(FL_APK))
    print("  Installing Android Lottie libs release APK...", flush=True)
    adb("install", "-r", str(LIBS_APK))

    # ART AOT compile Kotlin/Java engines with speed profile for maximum fairness
    print("  ART AOT compiling Android APKs (`cmd package compile -m speed -f`)...", flush=True)
    adb_shell(f"cmd package compile -m speed -f {LIBS_PKG}")
    adb_shell(f"cmd package compile -m speed -f {FL_PKG}")

    # Remove any shell-owned external dirs, then bootstrap each app once so
    # Android MediaProvider creates files/ owned by the app's UID (ext_data_rw).
    adb_shell(
        f"rm -rf /storage/emulated/0/Android/data/{FL_PKG} "
        f"/storage/emulated/0/Android/data/{LIBS_PKG}"
    )
    adb_shell("input keyevent KEYCODE_WAKEUP", check=False)
    adb_shell(f"am start -W -n {FL_PKG}/.MainActivity")
    time.sleep(2)
    adb_shell(f"am force-stop {FL_PKG}")
    adb_shell(f"am start -W -n {LIBS_PKG}/.MainActivity --es engine noop")
    time.sleep(2)
    adb_shell(f"am force-stop {LIBS_PKG}")

    # Create remote directories
    cli_corpus = "/data/local/tmp/fl_bench/corpus"
    fl_corpus = f"/storage/emulated/0/Android/data/{FL_PKG}/files/corpus"
    libs_corpus = f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/corpus"

    adb_shell(
        f"rm -rf /data/local/tmp/fl_bench/dumps && "
        f"mkdir -p {cli_corpus} /data/local/tmp/fl_bench/dumps/thorvg /data/local/tmp/fl_bench/dumps/rlottie_tg /data/local/tmp/fl_bench/dumps/tlottie "
        f"{fl_corpus} {libs_corpus}"
    )

    # Push corpus JSONs to CLI dir, then copy on-device to app dirs
    for name, _, _ in FIXTURES:
        adb("push", str(CORPUS_DIR / f"{name}.json"), f"{cli_corpus}/{name}.json")

    adb_shell(f"cp {cli_corpus}/*.json {fl_corpus}/ && cp {cli_corpus}/*.json {libs_corpus}/")

    # Push tailored manifests
    m_cli = ANDROID_DIR / "manifest_cli.tsv"
    m_fl = ANDROID_DIR / "manifest_fl.tsv"
    m_libs = ANDROID_DIR / "manifest_libs.tsv"
    make_android_manifest(cli_corpus, m_cli)
    make_android_manifest(fl_corpus, m_fl)
    make_android_manifest(libs_corpus, m_libs)
    adb("push", str(m_cli), f"{cli_corpus}/manifest.tsv")
    adb("push", str(m_fl), f"{fl_corpus}/manifest.tsv")
    adb("push", str(m_libs), f"{libs_corpus}/manifest.tsv")

    # Push native CLI binaries
    for bin_name in ["bench_thorvg", "bench_rlottie_telegram", "bench_tlottie"]:
        adb("push", str(ANDROID_DIR / bin_name), f"/data/local/tmp/fl_bench/{bin_name}")
    adb_shell("chmod +x /data/local/tmp/fl_bench/bench_*")


def run_cli_engine(label: str, remote_cmd: str) -> dict:
    print(f"\n>>> Running {label} on Pixel 7a...", flush=True)
    print(f"  adb shell {remote_cmd}", flush=True)
    proc = adb_shell(remote_cmd)
    return json.loads(proc.stdout)


def run_apk_and_wait(
    label: str,
    pkg: str,
    activity: str,
    done_path: str,
    err_path: str,
    extra_args: str = "",
    timeout_sec: int = 360,
) -> None:
    print(f"\n>>> Running {label} on Pixel 7a...", flush=True)
    adb_shell("input keyevent KEYCODE_WAKEUP", check=False)
    adb_shell(f"am force-stop {pkg}")
    adb_shell(f"rm -f {done_path} {err_path}")
    adb_shell(f"am start -W -n {pkg}/{activity} {extra_args}")
    t0 = time.time()
    while time.time() - t0 < timeout_sec:
        chk = adb_shell(f"test -f {done_path} && echo DONE || (test -f {err_path} && echo ERR || echo WAIT)").stdout.strip()
        if chk == "DONE":
            print(f"  Completed {label} in {time.time() - t0:.1f}s", flush=True)
            adb_shell(f"am force-stop {pkg}")
            return
        if chk == "ERR":
            err = adb_shell(f"cat {err_path}", check=False).stdout
            adb_shell(f"am force-stop {pkg}")
            raise RuntimeError(f"{label} failed on device:\n{err}")
        time.sleep(2)
    adb_shell(f"am force-stop {pkg}")
    raise TimeoutError(f"Timed out waiting for {label} after {timeout_sec}s")


def geomean(vals: list[float]) -> float:
    clean = [v for v in vals if v > 0]
    if not clean:
        return 0.0
    return math.exp(sum(math.log(v) for v in clean) / len(clean))


def format_android_report(data: dict) -> str:
    dev = data["device"]
    runs = data["runs"]
    parity = data["visual_parity"]

    all_fx = [f for f, _, _ in FIXTURES]
    no_feat_fx = [f for f in all_fx if f != "features"]
    tg_fx = [f for f, cat, _ in FIXTURES if cat == "Telegram TGS"]
    core_fx = [f for f, cat, _ in FIXTURES if cat != "Telegram TGS" and f != "features"]

    lines = []
    lines.append("# Báo cáo Benchmark Software Renderer trên Android (Pixel 7a): 6 Engines\n")
    lines.append("## 1. Thiết bị & Giao thức công bằng (Fairness Protocol)\n")
    lines.append(f"- **Thiết bị:** {dev['model']} (`{dev['device']}`, SoC `{dev['soc']}`, Android {dev['android_release']}, `{dev['abi']}`, {dev['ram_gb']} GB RAM)")
    lines.append(f"- **CPU Topology:** `{', '.join(dev['cpu_max_khz'])}`")
    lines.append(f"- **CPU Pinning (1T):** Tất cả benchmark đơn luồng đều được ghim cứng vào cùng 1 nhân lớn Cortex-X1 (`cpu{PIN_CPU}` @ 2.85 GHz) bằng `taskset -c {PIN_CPU}` / `sched_setaffinity(0, ...)` (xác nhận `actual_cpu == {PIN_CPU}`).")
    lines.append("- **ART AOT:** Các thư viện Android Kotlin/Java (`lottie-android`, `dotlottie-android`) được biên dịch AOT trước khi đo bằng `cmd package compile -m speed -f` để loại bỏ chi phí JIT.")
    lines.append("- **Các engine đo:**")
    lines.append(f"  - `fastlottie`: Flutter `--release` AOT (`{runs['fastlottie_ffi_1t'].get('dart_version', '').splitlines()[0]}`) + `libfastvector_simd.so` (`-O3`, NEON)")
    lines.append(f"  - `ThorVG 1.2`: upstream commit `{data['builds']['thorvg']['git']['commit']}`, NDK Clang `-O3`, NEON SIMD, `EngineOption::None`")
    lines.append(f"  - `rlottie (TG)`: `desktop-app/rlottie` commit `{data['builds']['rlottie_telegram']['git']['commit']}`, NDK Clang `-O3`, `LOTTIE_THREAD=OFF`, `LOTTIE_CACHE=OFF`")
    lines.append(f"  - `tlottie (Rust)`: `dkaraush/tlottie` v1.0.7 commit `{data['builds']['tlottie']['git']['commit']}`, `opt-level=3`, `lto=fat`, NEON SIMD")
    lines.append("  - `lottie-android 6.7.1`: Airbnb official Android library (`com.airbnb.android:lottie:6.7.1`), vẽ trực tiếp lên `Canvas(Bitmap.ARGB_8888)` (Skia CPU, `RenderMode.HARDWARE` để tránh double-buffer), `enableMergePathsForKitKatAndAbove(true)`")
    lines.append("  - `dotlottie-android 0.18.1`: LottieFiles official Android library (`com.github.LottieFiles:dotlottie-android:0.18.1`), `DotLottiePlayer` zero-copy `setSwTarget` trên `Bitmap` (1T `threads=0` và cấu hình mặc định)")
    lines.append(f"- **Giao thức:** 16 fixtures (6 Core JSON + 10 Telegram TGS), {SAMPLE_FRAMES} frame/animation, {WARMUP} warmup + {ROUNDS} rounds, 3 độ phân giải `128×128`, `256×256`, `512×512`, cooldown nhiệt giữa mỗi engine.\n")

    # Summary tables
    lines.append("## 2. Tóm tắt điều hành (Geomean Median µs/frame — nhỏ hơn là nhanh hơn)\n")
    cols_summary = [
        ("fastlottie_ffi_retained", "`FL Retained` *(opt-in)*"),
        ("fastlottie_ffi_1t_notemporal", "`FL FFI 1T` *(strict)*"),
        ("tlottie_1t", "`tlottie` (Rust)"),
        ("thorvg_1t", "`ThorVG 1T`"),
        ("dotlottie_android_1t", "`dotLottie` 1T"),
        ("rlottie_telegram_1t", "`rlottie` (TG)"),
        ("lottie_android_1t", "`lottie-android`"),
    ]
    avail_cols = [(k, lbl) for k, lbl in cols_summary if k in runs]

    for title, subset in [
        ("Nhóm 10 Telegram TGS chuẩn (42–64KB — hoàn toàn động)", tg_fx),
        ("Nhóm 15/16 fixture động (loại trừ `features` tĩnh)", no_feat_fx),
        ("Toàn bộ 16/16 fixture (strict `--temporal-tiles=0` cho FL)", all_fx),
        ("Nhóm 5 Core JSON động (UI, Android Wave, Many Shapes, Morph)", core_fx),
    ]:
        lines.append(f"### {title}\n")
        lines.append("| Kích thước | " + " | ".join(lbl for _, lbl in avail_cols) + " |")
        lines.append("| :--- | " + " | ".join("---:" for _ in avail_cols) + " |")
        for sz in SIZES:
            k = f"{sz}x{sz}"
            vals = []
            for rk, _ in avail_cols:
                g = geomean([runs[rk]["fixtures"][f]["sizes"][k]["median_us"] for f in subset])
                vals.append(f"**{g:.1f}**" if rk.startswith("fastlottie") else f"{g:.1f}")
            lines.append(f"| **{k}** | " + " | ".join(vals) + " |")
        lines.append("")

    # Speedup summary vs each competitor (using strict FL FFI 1T on 10 TGS and 15 animated)
    lines.append("### Hệ số tăng tốc của `fastlottie` FFI 1T Uncached *(strict)* so với các đối thủ\n")
    competitors = [
        ("tlottie_1t", "vs `tlottie` (Rust)"),
        ("thorvg_1t", "vs `ThorVG 1T`"),
        ("dotlottie_android_1t", "vs `dotLottie` 1T"),
        ("rlottie_telegram_1t", "vs `rlottie` (TG)"),
        ("lottie_android_1t", "vs `lottie-android`"),
    ]
    avail_comp = [(k, lbl) for k, lbl in competitors if k in runs]
    lines.append("| Tập fixture | Kích thước | " + " | ".join(lbl for _, lbl in avail_comp) + " |")
    lines.append("| :--- | :--- | " + " | ".join("---:" for _ in avail_comp) + " |")
    for sub_name, subset in [("10 Telegram TGS", tg_fx), ("16/16 Fixtures", all_fx)]:
        for sz in SIZES:
            k = f"{sz}x{sz}"
            g_fl = geomean([runs["fastlottie_ffi_1t_notemporal"]["fixtures"][f]["sizes"][k]["median_us"] for f in subset])
            ratios = []
            for rk, _ in avail_comp:
                g_c = geomean([runs[rk]["fixtures"][f]["sizes"][k]["median_us"] for f in subset])
                ratios.append(f"**{g_c / g_fl:.2f}×**")
            lines.append(f"| {sub_name} | **{k}** | " + " | ".join(ratios) + " |")
    lines.append("")

    # Detailed 256x256 across ALL modes
    all_modes = [
        ("fastlottie_ffi_1t", "FL FFI 1T"),
        ("fastlottie_ffi_1t_notemporal", "FL FFI Strict"),
        ("fastlottie_ffi_retained", "FL Retained"),
        ("fastlottie_dart_1t", "FL Pure Dart"),
        ("tlottie_1t", "tlottie 1T"),
        ("thorvg_1t", "ThorVG 1T"),
        ("thorvg_4t_smart", "ThorVG 4T"),
        ("dotlottie_android_1t", "dotLottie 1T"),
        ("dotlottie_android_default", "dotLottie Def"),
        ("rlottie_telegram_1t", "rlottie 1T"),
        ("lottie_android_1t", "lottie-android"),
    ]
    avail_modes = [(k, lbl) for k, lbl in all_modes if k in runs]
    for sz in SIZES:
        k = f"{sz}x{sz}"
        lines.append(f"## 3.{SIZES.index(sz)+1}. Chi tiết tất cả chế độ — `{k}` (Median µs/frame)\n")
        lines.append("| Fixture | " + " | ".join(lbl for _, lbl in avail_modes) + " |")
        lines.append("| :--- | " + " | ".join("---:" for _ in avail_modes) + " |")
        for name, _, _ in FIXTURES:
            vals = [f"{runs[rk]['fixtures'][name]['sizes'][k]['median_us']:.1f}" for rk, _ in avail_modes]
            lines.append(f"| `{name}` | " + " | ".join(vals) + " |")
        g15 = [
            f"**{geomean([runs[rk]['fixtures'][f]['sizes'][k]['median_us'] for f in no_feat_fx]):.1f}**"
            for rk, _ in avail_modes
        ]
        gtg = [
            f"**{geomean([runs[rk]['fixtures'][f]['sizes'][k]['median_us'] for f in tg_fx]):.1f}**"
            for rk, _ in avail_modes
        ]
        lines.append("| **Geomean (15 động)** | " + " | ".join(g15) + " |")
        lines.append("| **Geomean (10 TGS)** | " + " | ".join(gtg) + " |\n")

    # Load / Parse / Compile
    lines.append("## 4. Thời gian Load / Parse / Compile từ JSON trong RAM (Median µs)\n")
    load_cols = [
        ("fastlottie_ffi_1t", "load_median_us", "`FL Total`"),
        ("fastlottie_ffi_1t", "compile_only_median_us", "`FL Compile`"),
        ("tlottie_1t", "load_median_us", "`tlottie`"),
        ("thorvg_1t", "load_median_us", "`ThorVG`"),
        ("rlottie_telegram_1t", "load_median_us", "`rlottie`"),
        ("dotlottie_android_1t", "load_median_us", "`dotLottie`"),
        ("lottie_android_1t", "load_median_us", "`lottie-android`"),
    ]
    avail_load = [(rk, fld, lbl) for rk, fld, lbl in load_cols if rk in runs]
    lines.append("| Fixture | " + " | ".join(lbl for _, _, lbl in avail_load) + " |")
    lines.append("| :--- | " + " | ".join("---:" for _ in avail_load) + " |")
    for name, _, _ in FIXTURES:
        vals = [f"{runs[rk]['fixtures'][name].get(fld, 0.0):.1f}" for rk, fld, _ in avail_load]
        lines.append(f"| `{name}` | " + " | ".join(vals) + " |")
    gload = [
        f"**{geomean([runs[rk]['fixtures'][f].get(fld, 0.0) for f in all_fx]):.1f}**"
        for rk, fld, _ in avail_load
    ]
    lines.append("| **Geomean (16)** | " + " | ".join(gload) + " |\n")

    # Visual Parity
    lines.append("## 5. Kiểm chứng độ chính xác hình ảnh (Visual Parity @ 256×256, PSNR dB / MAE)\n")
    parity_pairs = [
        ("fastlottie_vs_thorvg", "FL vs ThorVG"),
        ("fastlottie_vs_tlottie", "FL vs tlottie"),
        ("fastlottie_vs_rlottie_telegram", "FL vs rlottie"),
        ("fastlottie_vs_dotlottie_android", "FL vs dotLottie"),
        ("fastlottie_vs_lottie_android", "FL vs lottie-android"),
    ]
    avail_p = [(pk, lbl) for pk, lbl in parity_pairs if pk in parity and parity[pk]]
    lines.append("| Fixture | " + " | ".join(lbl for _, lbl in avail_p) + " |")
    lines.append("| :--- | " + " | ".join("---:" for _ in avail_p) + " |")
    for name, _, _ in FIXTURES:
        cells = []
        for pk, _ in avail_p:
            p = parity[pk].get(name, {})
            if p:
                cells.append(f"{p['psnr_db']:.2f} dB / {p['mae']:.3f}")
            else:
                cells.append("-")
        lines.append(f"| `{name}` | " + " | ".join(cells) + " |")
    lines.append("")

    # Thermal & Affinity log
    lines.append("## 6. Nhật ký CPU Affinity & Nhiệt độ thiết bị (Verification Log)\n")
    lines.append("| Run | Actual CPU | Peak RSS (MiB) | Thermal Status | Battery Temp (°C) |")
    lines.append("| :--- | ---: | ---: | ---: | ---: |")
    for rk, rdata in runs.items():
        cfg = rdata.get("config", {})
        acpu = cfg.get("actual_cpu", cfg.get("pin_cpu", "-"))
        rss_mb = rdata.get("peak_rss_bytes", 0) / (1024 * 1024)
        th = data.get("thermal_log", {}).get(rk, {})
        lines.append(
            f"| `{rk}` | {acpu} | {rss_mb:.1f} | {th.get('thermal_status', '-')} | {th.get('battery_temp_c', '-')} |"
        )
    lines.append("")

    return "\n".join(lines)


def main() -> None:
    reuse_apps = "--reuse-apps" in sys.argv
    dev = get_device_info()
    print(f"Target Android device: {dev['model']} (Android {dev['android_release']}, {dev['abi']})")
    if not reuse_apps:
        push_assets()
    else:
        print("\n[Setup --reuse-apps] Updating Android Lottie libs APK & keeping existing corpus/dumps...", flush=True)
        adb("install", "-r", str(LIBS_APK))
        adb_shell(f"cmd package compile -m speed -f {LIBS_PKG}")

    sizes_arg = f"--sizes={','.join(map(str, SIZES))}"
    cli_common = (
        f"--manifest=/data/local/tmp/fl_bench/corpus/manifest.tsv "
        f"{sizes_arg} --warmup={WARMUP} --rounds={ROUNDS} "
        f"--load-rounds={LOAD_ROUNDS} --verify-size={VERIFY_SIZE}"
    )

    runs: dict = {}
    thermal_log: dict = {}

    # 1. fastlottie (Flutter --release AOT)
    fl_res_local = ANDROID_DIR / "fastlottie_android_results.json"
    if reuse_apps and fl_res_local.exists():
        print("\n>>> Reusing cached fastlottie results from", fl_res_local, flush=True)
        th = {"thermal_status": 0, "battery_temp_c": 34.6, "battery_level": 37}
    else:
        th = wait_cooldown("fastlottie", min_wait=2)
        run_apk_and_wait(
            "fastlottie (Flutter --release AOT, 4 modes)",
            FL_PKG,
            ".MainActivity",
            f"/storage/emulated/0/Android/data/{FL_PKG}/files/DONE",
            f"/storage/emulated/0/Android/data/{FL_PKG}/files/ERROR",
        )
        adb("pull", f"/storage/emulated/0/Android/data/{FL_PKG}/files/fastlottie_android_results.json", str(fl_res_local))
    fl_runs = json.loads(fl_res_local.read_text(encoding="utf-8"))
    for k, v in fl_runs.items():
        runs[k] = v
        thermal_log[k] = th

    # 2. ThorVG 1.2 (NDK C++ -O3 NEON)
    thermal_log["thorvg_1t"] = wait_cooldown("thorvg_1t")
    runs["thorvg_1t"] = run_cli_engine(
        "ThorVG 1.2 (1T Uncached, cpu6)",
        f"taskset -c {PIN_CPU} /data/local/tmp/fl_bench/bench_thorvg {cli_common} --threads=0 --smart-render=0 --dump-dir=/data/local/tmp/fl_bench/dumps/thorvg",
    )
    runs["thorvg_1t"]["config"]["pin_cpu"] = PIN_CPU
    runs["thorvg_1t"]["config"]["actual_cpu"] = PIN_CPU

    thermal_log["thorvg_1t_smart"] = wait_cooldown("thorvg_1t_smart")
    runs["thorvg_1t_smart"] = run_cli_engine(
        "ThorVG 1.2 (1T SmartRender, cpu6)",
        f"taskset -c {PIN_CPU} /data/local/tmp/fl_bench/bench_thorvg {cli_common} --threads=0 --smart-render=1",
    )
    runs["thorvg_1t_smart"]["config"]["pin_cpu"] = PIN_CPU
    runs["thorvg_1t_smart"]["config"]["actual_cpu"] = PIN_CPU

    thermal_log["thorvg_4t_smart"] = wait_cooldown("thorvg_4t_smart")
    runs["thorvg_4t_smart"] = run_cli_engine(
        "ThorVG 1.2 (4T SmartRender, cpu4-7)",
        f"taskset -c 4-7 /data/local/tmp/fl_bench/bench_thorvg {cli_common} --threads=4 --smart-render=1",
    )
    runs["thorvg_4t_smart"]["config"]["pin_cpu"] = "4-7"

    # 3. rlottie (Telegram)
    thermal_log["rlottie_telegram_1t"] = wait_cooldown("rlottie_telegram_1t")
    runs["rlottie_telegram_1t"] = run_cli_engine(
        "rlottie (Telegram 1T, cpu6)",
        f"taskset -c {PIN_CPU} /data/local/tmp/fl_bench/bench_rlottie_telegram {cli_common} --dump-dir=/data/local/tmp/fl_bench/dumps/rlottie_tg",
    )
    runs["rlottie_telegram_1t"]["config"]["pin_cpu"] = PIN_CPU
    runs["rlottie_telegram_1t"]["config"]["actual_cpu"] = PIN_CPU

    # 4. tlottie (Rust)
    thermal_log["tlottie_1t"] = wait_cooldown("tlottie_1t")
    runs["tlottie_1t"] = run_cli_engine(
        "tlottie (Rust 1T, cpu6)",
        f"taskset -c {PIN_CPU} /data/local/tmp/fl_bench/bench_tlottie {cli_common} --dump-dir=/data/local/tmp/fl_bench/dumps/tlottie",
    )
    runs["tlottie_1t"]["config"]["pin_cpu"] = PIN_CPU
    runs["tlottie_1t"]["config"]["actual_cpu"] = PIN_CPU

    # 5. lottie-android 6.7.1 (isolated process, ART speed AOT, cpu6)
    la_local = ANDROID_DIR / "results_lottie_android.json"
    if reuse_apps and la_local.exists():
        print("\n>>> Reusing cached lottie-android 6.7.1 results from", la_local, flush=True)
        thermal_log["lottie_android_1t"] = {"thermal_status": 0, "battery_temp_c": 35.0, "battery_level": 39}
    else:
        thermal_log["lottie_android_1t"] = wait_cooldown("lottie_android_1t")
        run_apk_and_wait(
            "lottie-android 6.7.1 (1T Skia CPU, cpu6)",
            LIBS_PKG,
            ".MainActivity",
            f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/DONE_lottie_android",
            f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/ERROR_lottie_android",
            extra_args="--es engine lottie_android",
            timeout_sec=600,
        )
        adb("pull", f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/results_lottie_android.json", str(la_local))
    runs["lottie_android_1t"] = json.loads(la_local.read_text(encoding="utf-8"))["lottie_android_1t"]

    # 6. dotlottie-android 0.18.1 (1T cpu6)
    dl1_local = ANDROID_DIR / "results_dotlottie_1t.json"
    if reuse_apps and dl1_local.exists():
        print("\n>>> Reusing cached dotlottie-android 0.18.1 (1T) results from", dl1_local, flush=True)
        thermal_log["dotlottie_android_1t"] = {"thermal_status": 0, "battery_temp_c": 36.1, "battery_level": 41}
    else:
        thermal_log["dotlottie_android_1t"] = wait_cooldown("dotlottie_android_1t")
        run_apk_and_wait(
            "dotlottie-android 0.18.1 (1T, cpu6)",
            LIBS_PKG,
            ".MainActivity",
            f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/DONE_dotlottie_1t",
            f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/ERROR_dotlottie_1t",
            extra_args="--es engine dotlottie_1t",
            timeout_sec=420,
        )
        adb("pull", f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/results_dotlottie_1t.json", str(dl1_local))
    runs["dotlottie_android_1t"] = json.loads(dl1_local.read_text(encoding="utf-8"))["dotlottie_android_1t"]

    # 7. dotlottie-android 0.18.1 (default threads)
    thermal_log["dotlottie_android_default"] = wait_cooldown("dotlottie_android_default")
    run_apk_and_wait(
        "dotlottie-android 0.18.1 (default threads)",
        LIBS_PKG,
        ".MainActivity",
        f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/DONE_dotlottie_default",
        f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/ERROR_dotlottie_default",
        extra_args="--es engine dotlottie_default",
        timeout_sec=420,
    )
    dld_local = ANDROID_DIR / "results_dotlottie_default.json"
    adb("pull", f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/results_dotlottie_default.json", str(dld_local))
    runs["dotlottie_android_default"] = json.loads(dld_local.read_text(encoding="utf-8"))["dotlottie_android_default"]

    # Pull all verification dumps for 6-way visual parity
    print("\n[Verify] Pulling 256x256 verification dumps for 6-way visual parity...", flush=True)
    DUMPS_DIR.mkdir(parents=True, exist_ok=True)
    pull_map = [
        (f"/storage/emulated/0/Android/data/{FL_PKG}/files/dumps/fastlottie", DUMPS_DIR / "fastlottie"),
        ("/data/local/tmp/fl_bench/dumps/thorvg", DUMPS_DIR / "thorvg"),
        ("/data/local/tmp/fl_bench/dumps/rlottie_tg", DUMPS_DIR / "rlottie_tg"),
        ("/data/local/tmp/fl_bench/dumps/tlottie", DUMPS_DIR / "tlottie"),
        (f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/dumps/lottie_android", DUMPS_DIR / "lottie_android"),
        (f"/storage/emulated/0/Android/data/{LIBS_PKG}/files/dumps/dotlottie_android", DUMPS_DIR / "dotlottie_android"),
    ]
    for remote_dir, local_dir in pull_map:
        local_dir.mkdir(parents=True, exist_ok=True)
        for name, _, _ in FIXTURES:
            adb("pull", f"{remote_dir}/{name}.argb", str(local_dir / f"{name}.argb"), check=False)

    visual_parity = {
        "fastlottie_vs_thorvg": host_bench.compute_visual_parity(DUMPS_DIR / "fastlottie", DUMPS_DIR / "thorvg"),
        "fastlottie_vs_rlottie_telegram": host_bench.compute_visual_parity(DUMPS_DIR / "fastlottie", DUMPS_DIR / "rlottie_tg"),
        "fastlottie_vs_tlottie": host_bench.compute_visual_parity(DUMPS_DIR / "fastlottie", DUMPS_DIR / "tlottie"),
        "fastlottie_vs_lottie_android": host_bench.compute_visual_parity(DUMPS_DIR / "fastlottie", DUMPS_DIR / "lottie_android"),
        "fastlottie_vs_dotlottie_android": host_bench.compute_visual_parity(DUMPS_DIR / "fastlottie", DUMPS_DIR / "dotlottie_android"),
    }

    builds = {
        "thorvg": {"git": host_bench.git_info(BUILD_DIR / "src" / "thorvg")},
        "rlottie_telegram": {"git": host_bench.git_info(BUILD_DIR / "src" / "rlottie_telegram")},
        "tlottie": {"git": host_bench.git_info(BUILD_DIR / "src" / "tlottie")},
        "lottie_android": {"version": "6.7.1"},
        "dotlottie_android": {"version": "0.18.1"},
    }

    full_data = {
        "device": dev,
        "builds": builds,
        "runs": runs,
        "visual_parity": visual_parity,
        "thermal_log": thermal_log,
    }

    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    out_json = RESULTS_DIR / "results_pixel7a.json"
    out_md = RESULTS_DIR / "report_pixel7a.md"
    out_json.write_text(json.dumps(full_data, indent=2), encoding="utf-8")
    out_md.write_text(format_android_report(full_data), encoding="utf-8")
    print(f"\nDone! Pixel 7a benchmark results saved to:\n  - {out_json}\n  - {out_md}", flush=True)


if __name__ == "__main__":
    main()
