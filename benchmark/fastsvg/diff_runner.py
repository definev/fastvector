#!/usr/bin/env python3
"""Premultiplied RGBA pixel-diff runner for FastSVG conformance testing.

Compares candidate premultiplied BGRA8888 (`.bgra`) or PNG (`.png`) images
against golden PNGs from `benchmark/fastsvg/manifest.json`.
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FASTSVG_BENCH = ROOT / "benchmark" / "fastsvg"
MANIFEST_PATH = FASTSVG_BENCH / "manifest.json"


def _png_to_premul_rgba(png_path: Path, width: int, height: int) -> bytes:
    raw = subprocess.check_output(
        [
            "ffmpeg",
            "-loglevel",
            "error",
            "-i",
            str(png_path),
            "-pix_fmt",
            "rgba",
            "-f",
            "rawvideo",
            "-",
        ]
    )
    expected = width * height * 4
    if len(raw) != expected:
        raise ValueError(f"{png_path}: expected {expected} bytes, got {len(raw)}")
    out = bytearray(expected)
    for i in range(0, expected, 4):
        a = raw[i + 3]
        if a == 0:
            continue
        if a == 255:
            out[i : i + 4] = raw[i : i + 4]
        else:
            out[i] = (raw[i] * a + 127) // 255
            out[i + 1] = (raw[i + 1] * a + 127) // 255
            out[i + 2] = (raw[i + 2] * a + 127) // 255
            out[i + 3] = a
    return bytes(out)


def _bgra_to_premul_rgba(bgra_path: Path, width: int, height: int) -> bytes:
    raw = bgra_path.read_bytes()
    expected = width * height * 4
    if len(raw) != expected:
        raise ValueError(f"{bgra_path}: expected {expected} bytes, got {len(raw)}")
    out = bytearray(expected)
    for i in range(0, expected, 4):
        a = raw[i + 3]
        if a == 0:
            continue
        out[i] = raw[i + 2]  # R
        out[i + 1] = raw[i + 1]  # G
        out[i + 2] = raw[i]  # B
        out[i + 3] = a  # A
    return bytes(out)


def compare_buffers(
    actual: bytes, golden: bytes, width: int, height: int
) -> dict[str, float | int]:
    """Compare premultiplied RGBA buffers, separating interior and AA edges."""
    total_px = width * height
    diff_px = 0
    max_diff = 0
    sum_abs = 0
    interior_px = 0
    interior_max_diff = 0
    edge_px = 0
    edge_sum_abs = 0

    for i in range(0, len(actual), 4):
        ar, ag, ab, aa = actual[i], actual[i + 1], actual[i + 2], actual[i + 3]
        gr, gg, gb, ga = golden[i], golden[i + 1], golden[i + 2], golden[i + 3]
        if aa == 0 and ga == 0:
            continue
        dr = abs(ar - gr)
        dg = abs(ag - gg)
        db = abs(ab - gb)
        da = abs(aa - ga)
        px_max = max(dr, dg, db, da)
        if px_max > 0:
            diff_px += 1
        if px_max > max_diff:
            max_diff = px_max
        sum_abs += dr + dg + db + da

        # Heuristic: both opaque => interior; otherwise AA edge or translucent.
        if aa == 255 and ga == 255:
            interior_px += 1
            if px_max > interior_max_diff:
                interior_max_diff = px_max
        else:
            edge_px += 1
            edge_sum_abs += dr + dg + db + da

    return {
        "total_pixels": total_px,
        "diff_pixels": diff_px,
        "diff_ratio": diff_px / total_px if total_px else 0.0,
        "max_channel_diff": max_diff,
        "mean_channel_diff": sum_abs / (total_px * 4) if total_px else 0.0,
        "interior_pixels": interior_px,
        "interior_max_diff": interior_max_diff,
        "edge_pixels": edge_px,
        "edge_mean_diff": edge_sum_abs / (edge_px * 4) if edge_px else 0.0,
    }


def _write_diff_png(
    actual: bytes, golden: bytes, width: int, height: int, out_png: Path
) -> None:
    out_png.parent.mkdir(parents=True, exist_ok=True)
    heat = bytearray(width * height * 4)
    for i in range(0, len(actual), 4):
        d = max(
            abs(actual[i] - golden[i]),
            abs(actual[i + 1] - golden[i + 1]),
            abs(actual[i + 2] - golden[i + 2]),
            abs(actual[i + 3] - golden[i + 3]),
        )
        if d > 0:
            boosted = min(255, d * 8)
            heat[i] = boosted
            heat[i + 1] = 0
            heat[i + 2] = 255 - boosted
            heat[i + 3] = 255
        else:
            # Faint grayscale preview of golden image for context.
            heat[i] = golden[i] // 4
            heat[i + 1] = golden[i + 1] // 4
            heat[i + 2] = golden[i + 2] // 4
            heat[i + 3] = 255
    subprocess.run(
        [
            "ffmpeg",
            "-loglevel",
            "error",
            "-y",
            "-f",
            "rawvideo",
            "-pix_fmt",
            "rgba",
            "-s",
            f"{width}x{height}",
            "-i",
            "-",
            str(out_png),
        ],
        input=bytes(heat),
        check=True,
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--actual-dir",
        type=Path,
        required=True,
        help="Directory containing <fixture_id>.bgra or <fixture_id>.png renders",
    )
    parser.add_argument(
        "--tier",
        default="P0",
        help="Filter by tier (P0, P1, all)",
    )
    parser.add_argument(
        "--diff-dir",
        type=Path,
        default=None,
        help="Optional directory to emit visual diff heatmaps",
    )
    parser.add_argument(
        "--max-mean-diff",
        type=float,
        default=2.0,
        help="Fail threshold for mean channel diff (0..255)",
    )
    parser.add_argument(
        "--json-out",
        type=Path,
        default=None,
        help="Optional JSON report path",
    )
    args = parser.parse_args()

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    results = []
    failed = 0

    for entry in manifest["fixtures"]:
        if entry["expected"] != "pass" or not entry.get("golden"):
            continue
        if args.tier != "all" and entry["tier"] != args.tier:
            continue
        fid = entry["id"]
        w, h = entry["width"], entry["height"]
        golden_path = FASTSVG_BENCH / entry["golden"]
        bgra = args.actual_dir / f"{fid}.bgra"
        png = args.actual_dir / f"{fid}.png"
        if bgra.exists():
            actual_rgba = _bgra_to_premul_rgba(bgra, w, h)
        elif png.exists():
            actual_rgba = _png_to_premul_rgba(png, w, h)
        else:
            results.append({"id": fid, "tier": entry["tier"], "status": "missing"})
            failed += 1
            continue

        golden_rgba = _png_to_premul_rgba(golden_path, w, h)
        metrics = compare_buffers(actual_rgba, golden_rgba, w, h)
        passed = metrics["mean_channel_diff"] <= args.max_mean_diff
        if not passed:
            failed += 1
            if args.diff_dir is not None:
                _write_diff_png(
                    actual_rgba, golden_rgba, w, h, args.diff_dir / f"{fid}_diff.png"
                )
        results.append(
            {
                "id": fid,
                "tier": entry["tier"],
                "group": entry["group"],
                "status": "pass" if passed else "fail",
                **metrics,
            }
        )

    for r in results:
        if r["status"] == "missing":
            print(f"[MISS] {r['id']}")
        else:
            tag = "PASS" if r["status"] == "pass" else "FAIL"
            print(
                f"[{tag}] {r['id']:32s} mean={r['mean_channel_diff']:5.2f} "
                f"max={r['max_channel_diff']:3d} interior_max={r['interior_max_diff']:3d} "
                f"diff_px={r['diff_pixels']:5d} ({r['diff_ratio']*100:5.2f}%)"
            )

    if args.json_out is not None:
        args.json_out.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")

    print(f"\nSummary: {len(results) - failed}/{len(results)} passed.")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
