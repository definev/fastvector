#!/usr/bin/env python3
"""Prepares and validates the shared on-screen Flutter SVG + precompiled .vec corpus."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
APP_DIR = ROOT / "benchmark/fastsvg/onscreen_app"
DEFAULT_OUT = ROOT / "build/bench/fastsvg_onscreen_corpus"


def prepare_corpus(out_dir: Path = DEFAULT_OUT) -> Path:
    out_dir.mkdir(parents=True, exist_ok=True)
    cmd = [
        "dart",
        "run",
        "tool/prepare_corpus.dart",
        str(ROOT),
        str(out_dir),
    ]
    proc = subprocess.run(cmd, cwd=str(APP_DIR), capture_output=True, text=True)
    if proc.returncode != 0:
        sys.stderr.write(proc.stdout + "\n" + proc.stderr + "\n")
        raise SystemExit(proc.returncode)
    manifest = out_dir / "corpus_manifest.json"
    if not manifest.exists():
        raise RuntimeError(f"Expected manifest at {manifest}")
    counts = json.loads(manifest.read_text(encoding="utf-8"))["counts"]
    print(f"[corpus] prepared at {out_dir}: {counts}", flush=True)
    return out_dir


if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_OUT
    prepare_corpus(target)
