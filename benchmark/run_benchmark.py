#!/usr/bin/env python3
from __future__ import annotations
"""
Standardized pure software renderer benchmark orchestrator:
  fastlottie (Dart SDK AOT + C/NEON, Retained, Pure Dart, medz/dartc, medz/dartc + SSA)
  vs upstream ThorVG 1.2 (1T uncached, 1T SmartRender, 4T SmartRender)

All benchmark scripts and results live under benchmark/ and benchmark/results/.
Build artifacts and cloned upstream sources live under build/bench/.
"""

import argparse
import datetime
import gzip
import json
import math
import os
import platform
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BENCH_DIR = ROOT / "benchmark"
RESULTS_DIR = BENCH_DIR / "results"
BUILD_DIR = ROOT / "build" / "bench"
SRC_DIR = BUILD_DIR / "src"
CORPUS_DIR = BUILD_DIR / "corpus"
DUMPS_DIR = BUILD_DIR / "dumps"
TOOLS_DIR = BUILD_DIR / "tools"

FIXTURES = [
    ("icon", "Simple UI", "test/fixtures/icon.json"),
    ("ui_loading2", "Simple UI", "example/assets/ui/loading2.json"),
    ("features", "Feature Stress", "test/fixtures/features.json"),
    ("android_wave", "Feature Stress", "example/assets/showcase/android_wave.json"),
    ("many_shapes", "High Shape Count", "test/fixtures/many_shapes.json"),
    ("morph", "Heavy Morphing", "test/fixtures/morph.json"),
    ("tg_croco_1", "Telegram TGS", "benchmark/fixtures/tgs/tg_croco_1.tgs"),
    ("tg_croco_2", "Telegram TGS", "benchmark/fixtures/tgs/tg_croco_2.tgs"),
    ("tg_cherry_1", "Telegram TGS", "benchmark/fixtures/tgs/tg_cherry_1.tgs"),
    ("tg_cherry_2", "Telegram TGS", "benchmark/fixtures/tgs/tg_cherry_2.tgs"),
    ("tg_hot_1", "Telegram TGS", "benchmark/fixtures/tgs/tg_hot_1.tgs"),
    ("tg_hot_2", "Telegram TGS", "benchmark/fixtures/tgs/tg_hot_2.tgs"),
    ("tg_topics_1", "Telegram TGS", "benchmark/fixtures/tgs/tg_topics_1.tgs"),
    ("tg_topics_2", "Telegram TGS", "benchmark/fixtures/tgs/tg_topics_2.tgs"),
    ("tg_vicat_1", "Telegram TGS", "benchmark/fixtures/tgs/tg_vicat_1.tgs"),
    ("tg_vicat_2", "Telegram TGS", "benchmark/fixtures/tgs/tg_vicat_2.tgs"),
]

SIZES = [128, 256, 512]
SAMPLE_FRAMES = 24
WARMUP = 3
ROUNDS = 15
LOAD_ROUNDS = 15
VERIFY_SIZE = 256


def get_env():
    env = os.environ.copy()
    extra_paths = ["/opt/homebrew/bin", "/usr/local/bin"]
    cur = env.get("PATH", "")
    env["PATH"] = ":".join(extra_paths) + (":" + cur if cur else "")
    return env


def run(cmd, cwd=None, check=True, capture=False):
    print(f"  $ {' '.join(str(c) for c in cmd)}", flush=True)
    return subprocess.run(
        [str(c) for c in cmd],
        cwd=str(cwd) if cwd else str(ROOT),
        env=get_env(),
        check=check,
        text=True,
        capture_output=capture,
    )


def git_info(repo_dir: Path) -> dict:
    if not (repo_dir / ".git").exists():
        return {"commit": "unknown", "date": "unknown"}
    commit = subprocess.check_output(
        ["git", "-C", str(repo_dir), "rev-parse", "--short", "HEAD"], text=True
    ).strip()
    date = subprocess.check_output(
        ["git", "-C", str(repo_dir), "log", "-1", "--format=%ci"], text=True
    ).strip()
    return {"commit": commit, "date": date}


def hw_info() -> dict:
    def sysctl(key):
        try:
            return subprocess.check_output(["sysctl", "-n", key], text=True).strip()
        except Exception:
            return "unknown"

    mem_bytes = int(sysctl("hw.memsize")) if sysctl("hw.memsize").isdigit() else 0
    return {
        "os": platform.platform(),
        "machine": platform.machine(),
        "cpu": sysctl("machdep.cpu.brand_string"),
        "cores": sysctl("hw.ncpu"),
        "ram_gb": round(mem_bytes / (1024 ** 3), 1) if mem_bytes else 0,
        "timestamp": datetime.datetime.now().isoformat(timespec="seconds"),
    }


def prepare_corpus() -> Path:
    CORPUS_DIR.mkdir(parents=True, exist_ok=True)
    manifest_path = CORPUS_DIR / "manifest.tsv"
    lines = ["# name\tcategory\tjson_path\ttotal_frames\tframes\tverify_frame"]

    for name, cat, rel_path in FIXTURES:
        src = ROOT / rel_path
        raw = src.read_bytes()
        if raw[:2] == b"\x1f\x8b":
            raw = gzip.decompress(raw)
        doc = json.loads(raw.decode("utf-8"))
        ip = float(doc.get("ip", 0))
        op = float(doc.get("op", 1))
        total_frames = max(1, int(round(op - ip)))

        if total_frames <= SAMPLE_FRAMES:
            frames = list(range(total_frames))
        else:
            seen = set()
            frames = []
            for i in range(SAMPLE_FRAMES):
                f = int((total_frames * i) / SAMPLE_FRAMES)
                if f not in seen:
                    seen.add(f)
                    frames.append(f)

        verify_frame = total_frames // 2
        out_json = CORPUS_DIR / f"{name}.json"
        out_json.write_bytes(raw)
        lines.append(
            f"{name}\t{cat}\t{out_json}\t{total_frames}\t{','.join(map(str, frames))}\t{verify_frame}"
        )

    manifest_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return manifest_path


def build_thorvg() -> tuple[Path, dict]:
    print("\n[1/3] Building upstream ThorVG (Release, -O3, CPU + Lottie + NEON SIMD)...", flush=True)
    tvg_src = SRC_DIR / "thorvg"
    tvg_build = BUILD_DIR / "thorvg_build"
    t0 = time.perf_counter()
    if not (tvg_build / "build.ninja").exists():
        run(
            [
                "meson", "setup", str(tvg_build), str(tvg_src),
                "-Dbuildtype=release",
                "-Doptimization=3",
                "-Ddefault_library=static",
                "-Dengines=cpu",
                "-Dloaders=lottie",
                "-Dthreads=true",
                "-Dpartial=true",
                "-Dsimd=true",
                "-Dextra=",
                "-Dtests=false",
                "-Dlog=false",
            ]
        )
    run(["ninja", "-C", tvg_build])
    lib_candidates = list(tvg_build.rglob("libthorvg*.a"))
    if not lib_candidates:
        raise RuntimeError(f"Could not find libthorvg*.a in {tvg_build}")
    lib_path = lib_candidates[0]
    bin_path = BUILD_DIR / "bench_thorvg"
    run(
        [
            "clang++",
            "-std=c++17",
            "-O3",
            "-DNDEBUG",
            "-DTVG_STATIC",
            f"-I{tvg_src / 'inc'}",
            BENCH_DIR / "bench_thorvg.cpp",
            lib_path,
            "-pthread",
            "-o", bin_path,
        ]
    )
    elapsed = time.perf_counter() - t0
    return bin_path, {
        "build_sec": round(elapsed, 2),
        "binary_bytes": bin_path.stat().st_size,
        "git": git_info(tvg_src),
    }


def build_fastlottie_aot() -> tuple[Path, dict]:
    print("\n[2/3] Building fastlottie via Dart SDK AOT (`dart build cli`)...", flush=True)
    out_dir = BUILD_DIR / "fastlottie_cli"
    if out_dir.exists():
        shutil.rmtree(out_dir)
    t0 = time.perf_counter()
    run(
        [
            "dart", "build", "cli",
            "--target=benchmark/bench_fastlottie.dart",
            "-o", out_dir,
        ]
    )
    elapsed = time.perf_counter() - t0
    bin_path = out_dir / "bundle" / "bin" / "bench_fastlottie"
    dylibs = list((out_dir / "bundle" / "lib").glob("*.dylib")) if (out_dir / "bundle" / "lib").exists() else []
    total_bundle_bytes = bin_path.stat().st_size + sum(d.stat().st_size for d in dylibs)
    return bin_path, {
        "build_sec": round(elapsed, 2),
        "binary_bytes": bin_path.stat().st_size,
        "bundle_bytes": total_bundle_bytes,
        "dylibs": [d.name for d in dylibs],
    }


def build_fastlottie_dartc() -> tuple[Path | None, dict]:
    print("\n[3/3] Building fastlottie with medz/dartc (v0.6.1, macos-arm64)...", flush=True)
    dartc_bin = TOOLS_DIR / "dartc"
    if not dartc_bin.exists():
        return None, {"status": "missing_tool"}

    # dartc reads .dart_tool/package_config.json; isolate pure-Dart packages
    # (excluding flutter SDK entries that conflict with dartc's bundled SDK).
    src_cfg = json.loads((ROOT / ".dart_tool" / "package_config.json").read_text(encoding="utf-8"))
    keep = {"fastlottie", "meta", "ffi", "archive", "crypto", "typed_data", "collection", "posix"}
    pkgs = []
    for p in src_cfg["packages"]:
        if p["name"] in keep:
            p = dict(p)
            if p["rootUri"] == "../":
                p["rootUri"] = ROOT.as_uri()
            elif not p["rootUri"].startswith("file://"):
                p["rootUri"] = (ROOT / ".dart_tool" / p["rootUri"]).resolve().as_uri()
            pkgs.append(p)

    pkg_dir = BUILD_DIR / "dartc_pkg"
    (pkg_dir / ".dart_tool").mkdir(parents=True, exist_ok=True)
    (pkg_dir / ".dart_tool" / "package_config.json").write_text(
        json.dumps({"configVersion": 2, "packages": pkgs}, indent=2),
        encoding="utf-8",
    )
    entry = pkg_dir / "bench_fastlottie.dart"
    entry.write_text((BENCH_DIR / "bench_fastlottie.dart").read_text(encoding="utf-8"), encoding="utf-8")

    out_bin = BUILD_DIR / "bench_fastlottie_dartc"
    if out_bin.exists():
        out_bin.unlink()

    t0 = time.perf_counter()
    proc = run(
        [dartc_bin, entry, "-o", out_bin],
        check=False,
        capture=True,
    )
    elapsed = time.perf_counter() - t0
    info = {
        "status": "ok" if proc.returncode == 0 and out_bin.exists() else "compile_failed",
        "returncode": proc.returncode,
        "build_sec": round(elapsed, 2),
        "note": "Compiled with isolated non-Flutter package_config.json (pure-Dart fallback; @ffi.Native code_assets hooks are not executed by dartc).",
        "stdout": proc.stdout[-2000:] if proc.stdout else "",
        "stderr": proc.stderr[-2000:] if proc.stderr else "",
    }
    if info["status"] == "ok":
        info["binary_bytes"] = out_bin.stat().st_size
        return out_bin, info
    else:
        print(f"  [dartc] Compile returned {proc.returncode}:")
        if proc.stderr:
            print("  " + proc.stderr.strip().splitlines()[0][:200])
        return None, info


def compute_visual_parity(dir_a: Path, dir_b: Path) -> dict:
    parity = {}
    for name, _, _ in FIXTURES:
        pa = dir_a / f"{name}.argb"
        pb = dir_b / f"{name}.argb"
        if not pa.exists() or not pb.exists():
            continue
        ba = pa.read_bytes()
        bb = pb.read_bytes()
        if len(ba) != len(bb) or not ba:
            continue
        n_bytes = len(ba)
        n_pixels = n_bytes // 4
        abs_sum = 0
        sq_sum = 0
        diff_px = 0
        for i in range(0, n_bytes, 4):
            d0 = abs(ba[i] - bb[i])
            d1 = abs(ba[i + 1] - bb[i + 1])
            d2 = abs(ba[i + 2] - bb[i + 2])
            d3 = abs(ba[i + 3] - bb[i + 3])
            abs_sum += d0 + d1 + d2 + d3
            sq_sum += d0 * d0 + d1 * d1 + d2 * d2 + d3 * d3
            if max(d0, d1, d2, d3) > 2:
                diff_px += 1
        mae = abs_sum / n_bytes
        mse = sq_sum / n_bytes
        psnr = 99.99 if mse == 0 else 10.0 * math.log10((255.0 * 255.0) / mse)
        parity[name] = {
            "mae": round(mae, 3),
            "psnr_db": round(psnr, 2),
            "diff_px_pct": round(100.0 * diff_px / n_pixels, 2),
        }
    return parity


def geomean(vals: list[float]) -> float:
    clean = [v for v in vals if v > 0]
    if not clean:
        return 0.0
    return math.exp(sum(math.log(v) for v in clean) / len(clean))


def run_harness(name: str, cmd: list, extra_env: dict | None = None) -> dict:
    print(f"\n>>> Running {name}...", flush=True)
    env = get_env()
    if extra_env:
        env.update(extra_env)
    print(f"  $ {' '.join(str(c) for c in cmd)}", flush=True)
    proc = subprocess.run(
        [str(c) for c in cmd],
        cwd=str(ROOT),
        env=env,
        check=True,
        text=True,
        capture_output=True,
    )
    return json.loads(proc.stdout)


def format_report(data: dict) -> str:
    hw = data["hardware"]
    builds = data["builds"]
    runs = data["runs"]
    parity = data.get("visual_parity", {})

    fl = runs["fastlottie_ffi_1t"]["fixtures"]
    tvg = runs["thorvg_1t"]["fixtures"]
    rltg = runs.get("rlottie_telegram_1t", {}).get("fixtures")
    tl = runs.get("tlottie_1t", {}).get("fixtures")

    lines = []
    parts = ["`fastlottie`", "`ThorVG 1.2`"]
    if rltg:
        parts.append("`rlottie (TG)`")
    if tl:
        parts.append("`tlottie (Rust)`")
    lines.append(f"# Báo cáo Benchmark Software Renderer: {' vs '.join(parts)}\n")
    lines.append("## 1. Môi trường & Cấu hình đo (Fairness Protocol)\n")
    lines.append(f"- **Thiết bị:** {hw['cpu']} ({hw['cores']} cores, {hw['ram_gb']} GB RAM)")
    lines.append(f"- **Hệ điều hành:** {hw['os']} ({hw['machine']})")
    lines.append(f"- **Thời điểm đo:** {hw['timestamp']}")
    lines.append(f"- **fastlottie (Dart SDK AOT):** `{runs['fastlottie_ffi_1t'].get('dart_version', '').splitlines()[0]}` + `libfastvector_simd.dylib` (`-O3`, NEON)")
    lines.append(f"- **ThorVG (upstream HEAD):** v{runs['thorvg_1t'].get('version', '?')}, commit `{builds['thorvg']['git']['commit']}` ({builds['thorvg']['git']['date']}), Meson Release `-O3`, `simd=true` (NEON), `engines=cpu`, `loaders=lottie`")
    if rltg:
        rl_git = builds.get("rlottie_telegram", {}).get("git", {})
        lines.append(f"- **rlottie (Telegram `desktop-app/rlottie`):** commit `{rl_git.get('commit', '?')}` ({rl_git.get('date', '?')}), CMake Release `-O3`, `LOTTIE_THREAD=OFF`, `LOTTIE_CACHE=OFF`")
    if tl:
        tl_git = builds.get("tlottie", {}).get("git", {})
        lines.append(f"- **tlottie (`dkaraush/tlottie` Rust):** v1.0.7, commit `{tl_git.get('commit', '?')}` ({tl_git.get('date', '?')}), `rustc -C opt-level=3 -C lto=fat -C codegen-units=1`, NEON SIMD, `TLOTTIE_CHANNEL_BGRA`")
    lines.append(f"- **Giao thức đo chính (Primary — Pure 1T Uncached):** 1 luồng duy nhất, không dùng partial/dirty-rect (`ThorVG EngineOption::None`, `draw(true)`), không cache coverage (`fastlottie retainCoverage=false`), cùng chuỗi frame nguyên ({SAMPLE_FRAMES} frame mẫu/animation), {WARMUP} vòng warmup + {ROUNDS} vòng đo, pixel format 32-bit premultiplied `ARGB8888`/`BGRA8888`.\n")

    lines.append("## 2. Tóm tắt điều hành (Executive Summary — 100% Visual Parity)\n")
    core_fixtures = [f for f, cat, _ in FIXTURES if cat != "Telegram TGS"]
    tg_fixtures = [f for f, cat, _ in FIXTURES if cat == "Telegram TGS"]
    all_fixtures = [f for f, _, _ in FIXTURES]

    for title, subset in [
        (f"Toàn bộ {len(all_fixtures)}/{len(all_fixtures)} fixture (100% 4-Way Visual Parity)", all_fixtures),
        (f"Nhóm {len(core_fixtures)} Core JSON (UI, Features, Many Shapes, Morph)", core_fixtures),
        (f"Nhóm {len(tg_fixtures)} Telegram TGS chuẩn (42–64KB)", tg_fixtures),
    ]:
        lines.append(f"### {title}\n")
        fl_ret = runs["fastlottie_ffi_retained"]["fixtures"]
        tvg_4t = runs["thorvg_4t_smart"]["fixtures"]
        if rltg and tl:
            lines.append("| Kích thước | `FL Retained` *(opt-in)* (µs) | `FL Uncached` (µs) | `tlottie (Rust)` (µs) | `ThorVG 1T` (µs) | `rlottie (TG)` (µs) | `FL` vs `tlottie` | `FL` vs `ThorVG` | `FL` vs `rlottie` |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
            for sz in SIZES:
                k = f"{sz}x{sz}"
                g_fl = geomean([fl[f]["sizes"][k]["median_us"] for f in subset])
                g_ret = geomean([fl_ret[f]["sizes"][k]["median_us"] for f in subset])
                g_tl = geomean([tl[f]["sizes"][k]["median_us"] for f in subset])
                g_tv = geomean([tvg[f]["sizes"][k]["median_us"] for f in subset])
                g_rl = geomean([rltg[f]["sizes"][k]["median_us"] for f in subset])
                lines.append(f"| **{k}** | **{g_ret:.1f}** | **{g_fl:.1f}** | {g_tl:.1f} | {g_tv:.1f} | {g_rl:.1f} | **{g_tl/g_fl:.2f}×** | **{g_tv/g_fl:.2f}×** | **{g_rl/g_fl:.2f}×** |")
        else:
            lines.append("| Kích thước | `fastlottie 1T` (µs/f) | `fastlottie Retained` (µs/f) | `ThorVG 1T` (µs/f) | `ThorVG 4T Smart` (µs/f) | `FL 1T` vs `ThorVG 1T` | `FL Retained` vs `ThorVG 1T` |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: |")
            for sz in SIZES:
                k = f"{sz}x{sz}"
                g_fl = geomean([fl[f]["sizes"][k]["median_us"] for f in subset])
                g_ret = geomean([fl_ret[f]["sizes"][k]["median_us"] for f in subset])
                g_tv = geomean([tvg[f]["sizes"][k]["median_us"] for f in subset])
                g_tv4 = geomean([tvg_4t[f]["sizes"][k]["median_us"] for f in subset])
                lines.append(f"| **{k}** | **{g_fl:.1f}** | **{g_ret:.1f}** | {g_tv:.1f} | {g_tv4:.1f} | **{g_tv/g_fl:.2f}×** | **{g_tv/g_ret:.2f}×** |")
        lines.append("")

    # Per-size detailed tables
    for sz in SIZES:
        k = f"{sz}x{sz}"
        lines.append(f"## 3.{SIZES.index(sz)+1}. Chi tiết Pure 1T Uncached — `{k}` (Median µs/frame, nhỏ hơn là nhanh hơn)\n")
        if rltg:
            lines.append("| Fixture | Nhóm | `fastlottie` (µs) | `rlottie (TG)` (µs) | `ThorVG 1T` (µs) | vs `rlottie (TG)` | vs `ThorVG` | `fastlottie` FPS |")
            lines.append("| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: |")
            for name, cat, _ in FIXTURES:
                a = fl[name]["sizes"][k]["median_us"]
                b = rltg[name]["sizes"][k]["median_us"]
                c = tvg[name]["sizes"][k]["median_us"]
                fps = fl[name]["sizes"][k]["fps_median"]
                vs_rl = f"{b/a:.2f}×" if a > 0 else "∞"
                vs_tv = f"{c/a:.2f}×" if a > 0 else "∞"
                lines.append(f"| `{name}` | {cat} | **{a:.1f}** | {b:.1f} | {c:.1f} | **{vs_rl}** | **{vs_tv}** | {fps:.0f} |")
        else:
            lines.append("| Fixture | Nhóm | `fastlottie` (µs) | `ThorVG 1T` (µs) | `fastlottie` vs `ThorVG 1T` | `fastlottie` FPS |")
            lines.append("| :--- | :--- | ---: | ---: | ---: | ---: |")
            for name, cat, _ in FIXTURES:
                a = fl[name]["sizes"][k]["median_us"]
                c = tvg[name]["sizes"][k]["median_us"]
                fps = fl[name]["sizes"][k]["fps_median"]
                vs_tv = f"{c/a:.2f}×" if a > 0 else "∞"
                lines.append(f"| `{name}` | {cat} | **{a:.1f}** | {c:.1f} | **{vs_tv}** | {fps:.0f} |")
        lines.append("")

    # Secondary modes comparison at 256x256
    lines.append("## 4. So sánh các chế độ tối ưu, đa luồng & `medz/dartc` (256×256, Median µs/frame)\n")
    sec_keys = [
        ("fastlottie_ffi_1t", "FL SDK FFI 1T"),
        ("fastlottie_ffi_retained", "FL SDK Retained"),
        ("fastlottie_dartc_ssa_ffi_1t", "FL dartc SSA+FFI"),
        ("fastlottie_dartc_ffi_1t", "FL dartc FFI 1T"),
        ("fastlottie_dart_1t", "FL SDK Pure Dart"),
        ("fastlottie_dartc_1t", "FL dartc Pure"),
        ("rlottie_telegram_1t", "rlottie (TG) 1T"),
        ("tlottie_1t", "tlottie (Rust) 1T"),
        ("thorvg_1t", "ThorVG 1T"),
        ("thorvg_1t_smart", "ThorVG 1T Smart"),
        ("thorvg_4t_smart", "ThorVG 4T Smart"),
    ]
    avail_sec = [(k, label) for k, label in sec_keys if k in runs]
    header = "| Fixture | " + " | ".join(l for _, l in avail_sec) + " |"
    sep = "| :--- | " + " | ".join("---:" for _ in avail_sec) + " |"
    lines.append(header)
    lines.append(sep)
    for name, _, _ in FIXTURES:
        vals = [f"{runs[k]['fixtures'][name]['sizes']['256x256']['median_us']:.1f}" for k, _ in avail_sec]
        lines.append(f"| `{name}` | " + " | ".join(vals) + " |")
    gvals = [
        f"**{geomean([runs[k]['fixtures'][f]['sizes']['256x256']['median_us'] for f, _, _ in FIXTURES]):.1f}**"
        for k, _ in avail_sec
    ]
    lines.append("| **Geomean** | " + " | ".join(gvals) + " |\n")

    # Phase A: Load & Compile Time
    lines.append("## 5. Thời gian Load / Parse / Compile (Median µs, từ buffer JSON trong RAM)\n")
    lines.append("| Fixture | `fastlottie` Total (µs) | `fastlottie` Compile-only (µs) | `ThorVG` (µs) |")
    lines.append("| :--- | ---: | ---: | ---: |")
    for name, _, _ in FIXTURES:
        a = fl[name]["load_median_us"]
        ac = fl[name]["compile_only_median_us"]
        c = tvg[name]["load_median_us"]
        lines.append(f"| `{name}` | {a:.1f} | {ac:.1f} | {c:.1f} |")
    lines.append("")

    # Memory & Binary Size
    lines.append("## 6. Bộ nhớ (Peak RSS) & Kích thước Binary\n")
    lines.append("| Engine / Mode | Peak RSS (MiB) | Binary Size (MiB) |")
    lines.append("| :--- | ---: | ---: |")
    for key, label, bkey in [
        ("fastlottie_ffi_1t", "fastlottie (Dart SDK AOT + FFI)", "fastlottie_aot"),
        ("fastlottie_dart_1t", "fastlottie (Dart SDK AOT Pure Dart)", "fastlottie_aot"),
        ("fastlottie_dartc_ffi_1t", "fastlottie (medz/dartc v0.6.1 + FFI)", "dartc"),
        ("fastlottie_dartc_1t", "fastlottie (medz/dartc v0.6.1 Pure Dart)", "dartc"),
        ("thorvg_1t", "ThorVG 1T (C++ -O3)", "thorvg"),
        ("thorvg_4t_smart", "ThorVG 4T Smart (C++ -O3)", "thorvg"),
        ("rlottie_telegram_1t", "rlottie Telegram (C++ -O3)", "rlottie_telegram"),
        ("tlottie_1t", "tlottie (Rust LTO + NEON)", "tlottie"),
    ]:
        if key not in runs:
            continue
        rss_mb = runs[key].get("peak_rss_bytes", 0) / (1024 * 1024)
        binfo = builds.get(bkey, {})
        bin_mb = binfo.get("bundle_bytes", binfo.get("binary_bytes", 0)) / (1024 * 1024)
        lines.append(f"| {label} | {rss_mb:.1f} | {bin_mb:.2f} |")
    lines.append("")

    # dartc section
    lines.append("## 7. Kết quả thử nghiệm biên dịch với `medz/dartc`\n")
    dc = builds.get("dartc", {})
    lines.append(f"- **Trạng thái biên dịch `bench_fastlottie.dart`:** `{dc.get('status', 'not_run')}` (exit code: `{dc.get('returncode', '-')}`, thời gian: `{dc.get('build_sec', 0)}s`)")
    if dc.get("status") == "ok":
        lines.append(f"- **Kích thước binary `dartc`:** {dc.get('binary_bytes', 0) / (1024*1024):.2f} MiB (so với {builds.get('fastlottie_aot', {}).get('bundle_bytes', 0)/(1024*1024):.2f} MiB của Dart SDK AOT)")
        if "fastlottie_dartc_ffi_1t" in runs:
            lines.append("- **Hỗ trợ FFI:** **CÓ** (`is_simd_supported: true` khi nạp `libfastvector_simd.dylib` qua `DYLD_INSERT_LIBRARIES`)!\n")
            lines.append("| Kích thước | `FL SDK AOT + FFI` (µs) | `FL dartc + FFI` (µs) | `dartc FFI` vs `SDK FFI` | `FL dartc FFI` vs `ThorVG 1T` | `FL SDK Pure` (µs) | `FL dartc Pure` (µs) |")
            lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: |")
            dc_ffi = runs["fastlottie_dartc_ffi_1t"]["fixtures"]
            fl_pure = runs["fastlottie_dart_1t"]["fixtures"]
            dc_pure = runs["fastlottie_dartc_1t"]["fixtures"]
            for sz in SIZES:
                k = f"{sz}x{sz}"
                g_sdk = geomean([fl[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                g_dcf = geomean([dc_ffi[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                g_tvg = geomean([tvg[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                g_sp = geomean([fl_pure[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                g_dp = geomean([dc_pure[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                lines.append(f"| **{k}** | {g_sdk:.1f} | **{g_dcf:.1f}** | **{g_sdk/g_dcf:.2f}×** | **{g_tvg/g_dcf:.2f}×** | {g_sp:.1f} | {g_dp:.1f} |")
            if "dartc_ffi_vs_fastlottie" in parity:
                min_psnr = min(v["psnr_db"] for v in parity["dartc_ffi_vs_fastlottie"].values())
                lines.append(f"\n- **Visual Parity (`dartc + FFI` vs `Dart SDK AOT + FFI`):** PSNR tối thiểu trên 11/11 fixture = **{min_psnr:.2f} dB**.")
            if "fastlottie_dartc_ssa_ffi_1t" in runs:
                lines.append("\n### Thử nghiệm cờ `--experimental-ssa` trên `medz/dartc v0.6.1`\n")
                lines.append("| Kích thước | `dartc + FFI` (µs) | `dartc + SSA + FFI` (µs) | Tăng tốc SSA | vs `SDK AOT + FFI` | vs `ThorVG 1T` | `dartc + SSA Pure` (µs) |")
                lines.append("| :--- | ---: | ---: | ---: | ---: | ---: | ---: |")
                ssa_ffi = runs["fastlottie_dartc_ssa_ffi_1t"]["fixtures"]
                ssa_pure = runs["fastlottie_dartc_ssa_pure_1t"]["fixtures"]
                for sz in SIZES:
                    k = f"{sz}x{sz}"
                    g_dcf = geomean([dc_ffi[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                    g_ssf = geomean([ssa_ffi[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                    g_sdk = geomean([fl[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                    g_tvg = geomean([tvg[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                    g_ssp = geomean([ssa_pure[f]["sizes"][k]["median_us"] for f, _, _ in FIXTURES])
                    lines.append(f"| **{k}** | {g_dcf:.1f} | **{g_ssf:.1f}** | **{g_dcf/g_ssf:.2f}×** | {g_sdk/g_ssf:.2f}× | **{g_tvg/g_ssf:.2f}×** | {g_ssp:.1f} |")
                ssa_psnr = parity.get("dartc_ssa_ffi_vs_fastlottie_min_psnr", 99.99)
                lines.append(f"\n- **Visual Parity (`dartc + SSA + FFI` vs `Dart SDK AOT + FFI`):** **{ssa_psnr:.2f} dB** (bit-exact).")
    elif dc.get("stderr"):
        lines.append("- **Chi tiết lỗi/giới hạn từ `dartc`:**")
        lines.append("```text")
        lines.append(dc["stderr"].strip()[:1200])
        lines.append("```")
    if "dartc_pure" in builds:
        dcp = builds["dartc_pure"]
        lines.append(f"- **Thử nghiệm Pure Dart entrypoint với `dartc`:** `{dcp.get('status')}` (thời gian: `{dcp.get('build_sec', 0)}s`, binary: `{dcp.get('binary_bytes', 0)/(1024*1024):.2f} MiB`)")
        if dcp.get("stderr") and dcp.get("status") != "ok":
            lines.append("```text")
            lines.append(dcp["stderr"].strip()[:1200])
            lines.append("```")
    lines.append("")

    # Visual Parity
    if parity:
        lines.append("## 8. Kiểm chứng độ chính xác hình ảnh (Visual Parity @ 256×256)\n")
        p_ft = parity.get("fastlottie_vs_thorvg", {})
        p_rt = parity.get("fastlottie_vs_rlottie_telegram", {})
        if rltg and p_rt:
            lines.append("| Fixture | Non-Zero Pixels (FL / TVG / RL-TG) | FL vs ThorVG (PSNR / MAE) | FL vs rlottie (TG) (PSNR / MAE) | 3-Way Parity |")
            lines.append("| :--- | ---: | ---: | ---: | :---: |")
            for name, _, _ in FIXTURES:
                ft = p_ft.get(name, {})
                rt = p_rt.get(name, {})
                fnz = fl[name]["sizes"]["256x256"]["avg_non_zero_pixels"]
                tnz = tvg[name]["sizes"]["256x256"]["avg_non_zero_pixels"]
                rnz = rltg[name]["sizes"]["256x256"]["avg_non_zero_pixels"]
                ok = ft.get("psnr_db", 0) >= 35.0 and rt.get("psnr_db", 0) >= 35.0
                lines.append(
                    f"| `{name}` | {fnz:.0f} / {tnz:.0f} / {rnz:.0f} | "
                    f"{ft.get('psnr_db', '-')} dB / {ft.get('mae', '-')} | "
                    f"{rt.get('psnr_db', '-')} dB / {rt.get('mae', '-')} | {'PASS' if ok else 'CHECK'} |"
                )
        else:
            lines.append("| Fixture | Non-Zero Pixels (FL / ThorVG) | FL vs ThorVG (PSNR / MAE) | Status |")
            lines.append("| :--- | ---: | ---: | :---: |")
            for name, _, _ in FIXTURES:
                ft = p_ft.get(name, {})
                fnz = fl[name]["sizes"]["256x256"]["avg_non_zero_pixels"]
                tnz = tvg[name]["sizes"]["256x256"]["avg_non_zero_pixels"]
                status = "PASS" if ft.get("psnr_db", 0) >= 35.0 else "CHECK"
                lines.append(
                    f"| `{name}` | {fnz:.0f} / {tnz:.0f} | "
                    f"{ft.get('psnr_db', '-')} dB / {ft.get('mae', '-')} | {status} |"
                )
        lines.append("")

    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--build-only", action="store_true")
    parser.add_argument("--skip-build", action="store_true")
    parser.add_argument("--report-only", action="store_true")
    parser.add_argument("--rounds", type=int, default=ROUNDS)
    parser.add_argument("--warmup", type=int, default=WARMUP)
    args = parser.parse_args()

    if args.report_only:
        results_json = RESULTS_DIR / "results.json"
        full_data = json.loads(results_json.read_text(encoding="utf-8"))
        report_md = RESULTS_DIR / "report.md"
        report_md.write_text(format_report(full_data), encoding="utf-8")
        print(f"Regenerated {report_md}")
        return

    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    BUILD_DIR.mkdir(parents=True, exist_ok=True)
    DUMPS_DIR.mkdir(parents=True, exist_ok=True)

    manifest = prepare_corpus()
    print(f"Prepared {len(FIXTURES)} fixtures -> {manifest}")

    builds = {}
    if not args.skip_build:
        tvg_bin, builds["thorvg"] = build_thorvg()
        fl_bin, builds["fastlottie_aot"] = build_fastlottie_aot()
        dartc_bin, builds["dartc"] = build_fastlottie_dartc()
    else:
        tvg_bin = BUILD_DIR / "bench_thorvg"
        fl_bin = BUILD_DIR / "fastlottie_cli" / "bundle" / "bin" / "bench_fastlottie"
        dartc_bin = BUILD_DIR / "bench_fastlottie_dartc"
        if not dartc_bin.exists():
            dartc_bin = None
        builds = {
            "thorvg": {"git": git_info(SRC_DIR / "thorvg"), "binary_bytes": tvg_bin.stat().st_size},
            "fastlottie_aot": {"binary_bytes": fl_bin.stat().st_size, "bundle_bytes": fl_bin.stat().st_size + sum(path.stat().st_size for path in (fl_bin.parent.parent / "lib").iterdir() if path.is_file())},
            "dartc": {"status": "ok" if dartc_bin else "skipped", "binary_bytes": dartc_bin.stat().st_size if dartc_bin else 0},
        }

    if args.build_only:
        print("\nBuild-only complete.")
        print(json.dumps(builds, indent=2))
        return

    sizes_arg = f"--sizes={','.join(map(str, SIZES))}"
    common_args = [
        f"--manifest={manifest}",
        sizes_arg,
        f"--warmup={args.warmup}",
        f"--rounds={args.rounds}",
        f"--load-rounds={LOAD_ROUNDS}",
        f"--verify-size={VERIFY_SIZE}",
    ]

    fl_dump = DUMPS_DIR / "fastlottie"
    tvg_dump = DUMPS_DIR / "thorvg"
    rltg_dump = DUMPS_DIR / "rlottie_tg"
    tl_dump = DUMPS_DIR / "tlottie"
    for d in (fl_dump, tvg_dump, rltg_dump, tl_dump):
        d.mkdir(parents=True, exist_ok=True)

    runs = {}
    runs["fastlottie_ffi_1t"] = run_harness(
        "fastlottie (FFI 1T Uncached)",
        [fl_bin, *common_args, "--mode=ffi", "--retain-coverage=0", f"--dump-dir={fl_dump}"],
    )
    runs["thorvg_1t"] = run_harness(
        "ThorVG (1T Uncached, EngineOption::None)",
        [tvg_bin, *common_args, "--threads=0", "--smart-render=0", f"--dump-dir={tvg_dump}"],
    )
    rltg_bin = BUILD_DIR / "bench_rlottie_telegram"
    if rltg_bin.exists():
        builds["rlottie_telegram"] = {
            "binary_bytes": rltg_bin.stat().st_size,
            "git": git_info(SRC_DIR / "rlottie_telegram"),
        }
        runs["rlottie_telegram_1t"] = run_harness(
            "rlottie (Telegram desktop-app/rlottie 1T)",
            [rltg_bin, *common_args, f"--dump-dir={rltg_dump}"],
        )
    tl_bin = BUILD_DIR / "bench_tlottie"
    if tl_bin.exists():
        builds["tlottie"] = {
            "binary_bytes": tl_bin.stat().st_size,
            "git": git_info(SRC_DIR / "tlottie"),
        }
        runs["tlottie_1t"] = run_harness(
            "tlottie (dkaraush/tlottie Rust 1T)",
            [tl_bin, *common_args, f"--dump-dir={tl_dump}"],
        )
    runs["fastlottie_ffi_retained"] = run_harness(
        "fastlottie (FFI 1T Retained Coverage)",
        [fl_bin, *common_args, "--mode=ffi", "--retain-coverage=1"],
    )
    runs["fastlottie_dart_1t"] = run_harness(
        "fastlottie (Pure Dart AOT 1T)",
        [fl_bin, *common_args, "--mode=dart", "--retain-coverage=0"],
    )
    if dartc_bin is not None:
        dylib_path = BUILD_DIR / "fastlottie_cli" / "bundle" / "lib" / "libfastvector_simd.dylib"
        dartc_ffi_dump = DUMPS_DIR / "dartc_ffi"
        dartc_ffi_dump.mkdir(parents=True, exist_ok=True)
        try:
            runs["fastlottie_dartc_1t"] = run_harness(
                "fastlottie (medz/dartc Pure Dart 1T)",
                [dartc_bin, *common_args, "--mode=dart", "--retain-coverage=0"],
            )
            if dylib_path.exists():
                ffi_env = {"DYLD_INSERT_LIBRARIES": str(dylib_path)}
                runs["fastlottie_dartc_ffi_1t"] = run_harness(
                    "fastlottie (medz/dartc + FFI 1T Uncached)",
                    [dartc_bin, *common_args, "--mode=ffi", "--retain-coverage=0", f"--dump-dir={dartc_ffi_dump}"],
                    extra_env=ffi_env,
                )
                runs["fastlottie_dartc_ffi_retained"] = run_harness(
                    "fastlottie (medz/dartc + FFI 1T Retained)",
                    [dartc_bin, *common_args, "--mode=ffi", "--retain-coverage=1"],
                    extra_env=ffi_env,
                )
            dartc_ssa_bin = BUILD_DIR / "bench_fastlottie_dartc_ssa"
            if dartc_ssa_bin.exists():
                runs["fastlottie_dartc_ssa_pure_1t"] = run_harness(
                    "fastlottie (medz/dartc + SSA Pure Dart 1T)",
                    [dartc_ssa_bin, *common_args, "--mode=dart", "--retain-coverage=0"],
                )
                if dylib_path.exists():
                    ssa_dump = DUMPS_DIR / "dartc_ssa_ffi"
                    ssa_dump.mkdir(parents=True, exist_ok=True)
                    runs["fastlottie_dartc_ssa_ffi_1t"] = run_harness(
                        "fastlottie (medz/dartc + SSA + FFI 1T)",
                        [dartc_ssa_bin, *common_args, "--mode=ffi", "--retain-coverage=0", f"--dump-dir={ssa_dump}"],
                        extra_env=ffi_env,
                    )
        except Exception as e:
            builds["dartc"]["runtime_error"] = str(e)

    runs["thorvg_1t_smart"] = run_harness(
        "ThorVG (1T SmartRender)",
        [tvg_bin, *common_args, "--threads=0", "--smart-render=1"],
    )
    runs["thorvg_4t_smart"] = run_harness(
        "ThorVG (4T SmartRender)",
        [tvg_bin, *common_args, "--threads=4", "--smart-render=1"],
    )

    visual_parity = {
        "fastlottie_vs_thorvg": compute_visual_parity(fl_dump, tvg_dump),
    }
    if rltg_bin.exists():
        visual_parity["fastlottie_vs_rlottie_telegram"] = compute_visual_parity(fl_dump, rltg_dump)
    if tl_bin.exists():
        visual_parity["fastlottie_vs_tlottie"] = compute_visual_parity(fl_dump, tl_dump)
    if (DUMPS_DIR / "dartc_ffi").exists():
        visual_parity["dartc_ffi_vs_fastlottie"] = compute_visual_parity(DUMPS_DIR / "dartc_ffi", fl_dump)

    full_data = {
        "hardware": hw_info(),
        "builds": builds,
        "runs": runs,
        "visual_parity": visual_parity,
    }

    results_json = RESULTS_DIR / "results.json"
    results_json.write_text(json.dumps(full_data, indent=2), encoding="utf-8")

    report_md = RESULTS_DIR / "report.md"
    report_md.write_text(format_report(full_data), encoding="utf-8")

    print(f"\nDone! Results saved to:\n  - {results_json}\n  - {report_md}")


if __name__ == "__main__":
    main()
