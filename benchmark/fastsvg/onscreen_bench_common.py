"""Shared scenario definitions, statistics, and Markdown report rendering for
FastSVG on-screen Flutter benchmarks (macOS & Android)."""

from __future__ import annotations

import statistics
from typing import Any

ENGINE_LABELS: dict[str, str] = {
    "fastsvg_raster": "FastSVG (raster/default)",
    "fastsvg_vector": "FastSVG (vector)",
    "flutter_svg": "flutter_svg (SVG)",
    "flutter_svg_vec": "flutter_svg (.vec)",
    "flutter_svg_colorfilter": "flutter_svg (ColorFilter)",
    "jovial_svg": "jovial_svg (SI)",
}

SCENARIO_SPECS: list[tuple[str, str, list[str]]] = [
    (
        "S1",
        "Animated 100-Icon Wall",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
    (
        "S2",
        "Infinite Scroll Feed (240 icons, 700 dp/s)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
    (
        "S3",
        "Dynamic currentColor / Theme Switch (2,180+ shapes)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "jovial_svg",
            "flutter_svg",
            "flutter_svg_colorfilter",
        ],
    ),
    (
        "S4",
        "Complex Stress Pan & Zoom (6 stress SVGs)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
    (
        "S5",
        "Heavy Real-World Showcase (5 wikimedia/app SVGs)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
    (
        "S6",
        "Cold Launch Storm TTFF (70 cold SVGs)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
    (
        "S7",
        "Pattern & Image Stress Pan & Zoom (patterns, Figma fills, nested SVG)",
        [
            "fastsvg_raster",
            "fastsvg_vector",
            "flutter_svg",
            "flutter_svg_vec",
            "jovial_svg",
        ],
    ),
]


def aggregate_cold_runs(runs: list[dict[str, Any]]) -> dict[str, Any]:
    if not runs:
        return {}
    ttffs = [r["ttff_ms"] for r in runs]
    loads = [r.get("load_complete_ms", r["ttff_ms"]) for r in runs]
    rss_vals = [r.get("process_rss_mb", 0.0) for r in runs]
    os_mem = [r.get("os_mem_mb", 0.0) for r in runs if r.get("os_mem_mb") is not None]
    out: dict[str, Any] = {
        "engine": runs[0]["engine"],
        "scenario": "S6",
        "item_count": runs[0].get("item_count", 69),
        "cold_runs": len(runs),
        "ttff_ms_all": [round(x, 2) for x in ttffs],
        "ttff_ms_p50": round(statistics.median(ttffs), 2),
        "ttff_ms_min": round(min(ttffs), 2),
        "ttff_ms_max": round(max(ttffs), 2),
        "load_complete_ms_p50": round(statistics.median(loads), 2),
        "process_rss_mb_p50": round(statistics.median(rss_vals), 1),
    }
    if os_mem:
        out["os_mem_mb_p50"] = round(statistics.median(os_mem), 1)
    return out


def format_markdown_report(report: dict[str, Any]) -> str:
    meta = report["meta"]
    results = report["results"]
    lines: list[str] = [
        f"# FastSVG On-Screen Flutter Benchmark — {meta['platform_label']}",
        "",
        f"- **Date:** {meta['timestamp']}",
        f"- **Device:** {meta['device']}",
        f"- **Target Refresh Rate:** {meta['target_refresh_hz']} Hz (frame budget {1000.0 / meta['target_refresh_hz']:.2f} ms)",
        f"- **Warmup / Measure:** {meta['warmup_sec']}s / {meta['measure_sec']}s (S6: {meta['cold_repeats']} cold processes/engine)",
        f"- **Packages:** `fastsvg 0.1.0` vs `flutter_svg 2.6.0` (`vector_graphics 1.3.2`) vs `jovial_svg 1.1.29`",
        "",
    ]

    for sc_id, sc_name, engines in SCENARIO_SPECS:
        sc_data = results.get(sc_id)
        if not sc_data:
            continue
        lines.append(f"## {sc_id}: {sc_name}")
        lines.append("")
        if sc_id == "S6":
            lines.append(
                "| Engine | TTFF p50 (ms) | TTFF min–max (ms) | Load Done p50 (ms) | RSS / PSS (MB) |"
            )
            lines.append("|---|---:|---:|---:|---:|")
            for eng in engines:
                r = sc_data.get(eng)
                if not r:
                    continue
                mem = r.get("os_mem_mb_p50", r.get("process_rss_mb_p50", 0.0))
                lines.append(
                    f"| {ENGINE_LABELS[eng]} | **{r['ttff_ms_p50']:.2f}** | "
                    f"{r['ttff_ms_min']:.1f}–{r['ttff_ms_max']:.1f} | "
                    f"{r['load_complete_ms_p50']:.2f} | {mem:.1f} |"
                )
        else:
            has_sf = any(
                isinstance(sc_data.get(e, {}).get("surfaceflinger"), dict)
                and sc_data[e]["surfaceflinger"].get("sf_fps", 0) > 0
                for e in engines
            )
            mem_label = (
                "PSS (MB)" if meta.get("platform") == "android" else "RSS (MB)"
            )
            if has_sf:
                lines.append(
                    f"| Engine | FPS | SF FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | {mem_label} |"
                )
                lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|")
            else:
                lines.append(
                    f"| Engine | FPS | UI p50 / p95 (ms) | Raster p50 / p95 (ms) | Total p50 / p95 (ms) | Jank >1× / >2× (%) | CPU % | {mem_label} |"
                )
                lines.append("|---|---:|---:|---:|---:|---:|---:|---:|")

            for eng in engines:
                r = sc_data.get(eng)
                if not r:
                    continue
                ui = r["ui_build_ms"]
                ra = r["raster_gpu_ms"]
                tot = r["total_frame_ms"]
                cpu = r.get("os_cpu_pct_mean", 0.0)
                mem = r.get("os_mem_mb", r.get("process_rss_mb", 0.0))
                if has_sf:
                    sf_fps = r.get("surfaceflinger", {}).get("sf_fps", 0.0)
                    lines.append(
                        f"| {ENGINE_LABELS[eng]} | **{r['effective_fps']:.1f}** | {sf_fps:.1f} | "
                        f"{ui['p50']:.2f} / {ui['p95']:.2f} | "
                        f"{ra['p50']:.2f} / {ra['p95']:.2f} | "
                        f"{tot['p50']:.2f} / {tot['p95']:.2f} | "
                        f"{r['jank_1x_pct']:.1f}% / {r['jank_2x_pct']:.1f}% | "
                        f"{cpu:.1f}% | {mem:.1f} |"
                    )
                else:
                    lines.append(
                        f"| {ENGINE_LABELS[eng]} | **{r['effective_fps']:.1f}** | "
                        f"{ui['p50']:.2f} / {ui['p95']:.2f} | "
                        f"{ra['p50']:.2f} / {ra['p95']:.2f} | "
                        f"{tot['p50']:.2f} / {tot['p95']:.2f} | "
                        f"{r['jank_1x_pct']:.1f}% / {r['jank_2x_pct']:.1f}% | "
                        f"{cpu:.1f}% | {mem:.1f} |"
                    )
        lines.append("")

    return "\n".join(lines) + "\n"
