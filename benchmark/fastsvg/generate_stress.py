#!/usr/bin/env python3
"""Deterministically generates complex stress-test SVGs for FastSVG real-world
and stress rendering benchmarks.

Each fixture exercises a distinct production bottleneck:
  1. stress_dense_map_512.svg          (~1,600 paths, dashes, arcs, markers, clip)
  2. stress_glass_ui_filters_512.svg   (6 multi-primitive filters, masks, blends, non-scaling-stroke)
  3. stress_particle_chart_512.svg     (~2,200 shapes, <use> instancing, currentColor, paint-order)
  4. stress_nested_clips_masks_512.svg (deep clips, nested masks, group opacity, evenodd)
  5. stress_hero_illustration_512.svg  (end-to-end mixed illustration: gradients, filters, masks, blends)
  6. stress_patterns_and_images_512.svg (embedded PNG/SVG <image>, Figma image fills, rotated <pattern> tiles)
"""

from __future__ import annotations

import base64
import math
import os
import random
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT_DIR = ROOT / "stress"


def gen_dense_map() -> str:
    rng = random.Random(42)
    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">',
        "<defs>",
        '<linearGradient id="ocean" x1="0%" y1="0%" x2="100%" y2="100%">',
        '<stop offset="0%" stop-color="#0B2545"/>',
        '<stop offset="50%" stop-color="#134074"/>',
        '<stop offset="100%" stop-color="#1E6091"/>',
        "</linearGradient>",
        '<linearGradient id="land" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#DCE8D5"/>',
        '<stop offset="45%" stop-color="#B8D4A8"/>',
        '<stop offset="100%" stop-color="#8AB17D"/>',
        "</linearGradient>",
        '<clipPath id="map-frame"><rect x="12" y="12" width="488" height="488" rx="18"/></clipPath>',
        '<marker id="road-arrow" viewBox="0 0 10 10" refX="7" refY="5" markerWidth="4" markerHeight="4" orient="auto">',
        '<path d="M0 1 L9 5 L0 9 Z" fill="#F4A261"/>',
        "</marker>",
        "</defs>",
        '<g clip-path="url(#map-frame)">',
        '<rect width="512" height="512" fill="url(#ocean)"/>',
    ]

    # 180 layered contour / island Bezier polygons
    contour_colors = ["#2A6F97", "#468FAF", "#89C2D9", "#B8D4A8", "#95B88B", "#6F9B66", "#E9D8A6"]
    for i in range(180):
        cx = rng.uniform(40, 472)
        cy = rng.uniform(40, 472)
        r0 = rng.uniform(14, 72)
        segs = 8
        pts = []
        for s in range(segs):
            ang = 2 * math.pi * s / segs
            rad = r0 * rng.uniform(0.65, 1.35)
            pts.append((cx + math.cos(ang) * rad, cy + math.sin(ang) * rad))
        d = [f"M{pts[0][0]:.1f} {pts[0][1]:.1f}"]
        for s in range(segs):
            p0 = pts[s]
            p1 = pts[(s + 1) % segs]
            mx = (p0[0] + p1[0]) * 0.5 + rng.uniform(-10, 10)
            my = (p0[1] + p1[1]) * 0.5 + rng.uniform(-10, 10)
            d.append(f"C{p0[0]+4:.1f} {p0[1]-4:.1f} {mx:.1f} {my:.1f} {p1[0]:.1f} {p1[1]:.1f}")
        d.append("Z")
        col = contour_colors[i % len(contour_colors)]
        op = 0.28 + (i % 5) * 0.11
        parts.append(f'<path d="{" ".join(d)}" fill="{col}" fill-opacity="{op:.2f}"/>')

    # 300 dashed topographic & rail strokes + curved rivers using arcs
    for i in range(300):
        x0 = rng.uniform(16, 496)
        y0 = rng.uniform(16, 496)
        x1 = (x0 + rng.uniform(-140, 140))
        y1 = (y0 + rng.uniform(-140, 140))
        cx1 = (x0 + x1) * 0.5 + rng.uniform(-45, 45)
        cy1 = (y0 + y1) * 0.5 + rng.uniform(-45, 45)
        if i % 4 == 0:
            # Elliptical arc river segment
            rx = rng.uniform(18, 65)
            ry = rng.uniform(12, 48)
            rot = rng.uniform(-35, 35)
            parts.append(
                f'<path d="M{x0:.1f} {y0:.1f} A{rx:.1f} {ry:.1f} {rot:.1f} 0 {i%2} {x1:.1f} {y1:.1f}" '
                f'fill="none" stroke="#48CAE4" stroke-width="1.6" stroke-opacity="0.65" stroke-linecap="round"/>'
            )
        elif i % 3 == 0:
            # Dashed highway/rail
            parts.append(
                f'<path d="M{x0:.1f} {y0:.1f} Q{cx1:.1f} {cy1:.1f} {x1:.1f} {y1:.1f}" '
                f'fill="none" stroke="#E76F51" stroke-width="1.4" stroke-dasharray="6 3 2 3" '
                f'stroke-linecap="round" stroke-linejoin="round"/>'
            )
        else:
            marker = ' marker-end="url(#road-arrow)"' if i % 15 == 1 else ""
            parts.append(
                f'<path d="M{x0:.1f} {y0:.1f} Q{cx1:.1f} {cy1:.1f} {x1:.1f} {y1:.1f}" '
                f'fill="none" stroke="#264653" stroke-width="0.9" stroke-opacity="0.55"{marker}/>'
            )

    # 1,100 dense CAD building footprints & city grid ticks in nested transforms
    for block in range(22):
        bx = 28 + (block % 5) * 96
        by = 28 + (block // 5) * 96
        rot = (block * 7) % 25 - 12
        parts.append(f'<g transform="translate({bx},{by}) rotate({rot})">')
        for j in range(50):
            x = (j % 10) * 8.2 + rng.uniform(-0.8, 0.8)
            y = (j // 10) * 14.5 + rng.uniform(-0.8, 0.8)
            w = rng.uniform(3.5, 6.8)
            h = rng.uniform(4.0, 10.5)
            col = "#F4F1DE" if (j + block) % 3 else "#E07A5F"
            parts.append(
                f'<path d="M{x:.1f} {y:.1f} h{w:.1f} v{h:.1f} h-{w:.1f} Z" '
                f'fill="{col}" fill-opacity="0.72" stroke="#1D3557" stroke-width="0.4"/>'
            )
        parts.append("</g>")

    parts.append("</g></svg>")
    return "\n".join(parts)


def gen_glass_ui_filters() -> str:
    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">',
        "<defs>",
        '<linearGradient id="bg-mesh" x1="0%" y1="0%" x2="100%" y2="100%">',
        '<stop offset="0%" stop-color="#0F172A"/>',
        '<stop offset="45%" stop-color="#1E1B4B"/>',
        '<stop offset="100%" stop-color="#0C4A6E"/>',
        "</linearGradient>",
        '<radialGradient id="orb-cyan" cx="35%" cy="35%" r="65%" gradientTransform="rotate(20 0.5 0.5)">',
        '<stop offset="0%" stop-color="#38BDF8" stop-opacity="0.95"/>',
        '<stop offset="55%" stop-color="#0284C7" stop-opacity="0.55"/>',
        '<stop offset="100%" stop-color="#0284C7" stop-opacity="0"/>',
        "</radialGradient>",
        '<radialGradient id="orb-pink" cx="50%" cy="50%" r="55%">',
        '<stop offset="0%" stop-color="#F472B6" stop-opacity="0.9"/>',
        '<stop offset="60%" stop-color="#A855F7" stop-opacity="0.45"/>',
        '<stop offset="100%" stop-color="#6B21A8" stop-opacity="0"/>',
        "</radialGradient>",
        '<linearGradient id="card-grad" x1="0%" y1="0%" x2="100%" y2="100%">',
        '<stop offset="0%" stop-color="#FFFFFF" stop-opacity="0.28"/>',
        '<stop offset="100%" stop-color="#94A3B8" stop-opacity="0.08"/>',
        "</linearGradient>",
        '<linearGradient id="mask-fade" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#FFFFFF"/>',
        '<stop offset="70%" stop-color="#CCCCCC"/>',
        '<stop offset="100%" stop-color="#222222"/>',
        "</linearGradient>",
        '<mask id="card-luma-mask" maskUnits="objectBoundingBox" x="0" y="0" width="1" height="1">',
        '<rect x="0" y="0" width="512" height="512" fill="url(#mask-fade)"/>',
        "</mask>",
        # 4 distinct filters of increasing blur sigma & complexity
        '<filter id="soft-shadow-sm" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB">',
        '<feDropShadow dx="0" dy="6" stdDeviation="4" flood-color="#020617" flood-opacity="0.45"/>',
        "</filter>",
        '<filter id="soft-shadow-lg" x="-25%" y="-25%" width="150%" height="150%" color-interpolation-filters="sRGB">',
        '<feGaussianBlur in="SourceAlpha" stdDeviation="10" result="blur"/>',
        '<feOffset in="blur" dx="0" dy="14" result="off"/>',
        '<feFlood flood-color="#020617" flood-opacity="0.55" result="clr"/>',
        '<feComposite in="clr" in2="off" operator="in" result="sh"/>',
        '<feMerge><feMergeNode in="sh"/><feMergeNode in="SourceGraphic"/></feMerge>',
        "</filter>",
        '<filter id="glow-orb" x="-40%" y="-40%" width="180%" height="180%" color-interpolation-filters="sRGB">',
        '<feGaussianBlur stdDeviation="16"/>',
        "</filter>",
        '<filter id="inner-rim" x="-15%" y="-15%" width="130%" height="130%" color-interpolation-filters="sRGB">',
        '<feGaussianBlur in="SourceAlpha" stdDeviation="5" result="b"/>',
        '<feOffset dx="-2" dy="6" in="b" result="o"/>',
        '<feComposite in="o" in2="SourceAlpha" operator="out" result="cut"/>',
        '<feFlood flood-color="#38BDF8" flood-opacity="0.45" result="f"/>',
        '<feComposite in="f" in2="cut" operator="in" result="glow"/>',
        '<feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="glow"/></feMerge>',
        "</filter>",
        "</defs>",
        '<rect width="512" height="512" fill="url(#bg-mesh)"/>',
        # Blurred atmospheric orbs
        '<g filter="url(#glow-orb)">',
        '<circle cx="130" cy="140" r="110" fill="url(#orb-cyan)"/>',
        '<circle cx="385" cy="340" r="125" fill="url(#orb-pink)"/>',
        "</g>",
    ]

    # 6 overlapping glass cards with drop shadows, blend modes, luminance masks, sparklines
    cards = [
        (28, 32, 220, 145, "soft-shadow-lg", "screen"),
        (264, 32, 220, 145, "soft-shadow-sm", "overlay"),
        (28, 196, 290, 138, "inner-rim", "normal"),
        (334, 196, 150, 138, "soft-shadow-sm", "multiply"),
        (28, 352, 215, 132, "soft-shadow-lg", "hard-light"),
        (259, 352, 225, 132, "soft-shadow-sm", "screen"),
    ]
    for idx, (x, y, w, h, flt, blend) in enumerate(cards):
        parts.append(f'<g filter="url(#{flt})">')
        parts.append(
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="18" '
            f'fill="url(#card-grad)" stroke="#E2E8F0" stroke-opacity="0.45" '
            f'stroke-width="1.2" vector-effect="non-scaling-stroke"/>'
        )
        # Masked sparkline wave inside card
        d = [f"M{x+16} {y+h-26}"]
        steps = 12
        for s in range(1, steps + 1):
            px = x + 16 + (w - 32) * s / steps
            py = y + h * 0.55 + math.sin(s * 0.8 + idx) * (h * 0.18)
            d.append(f"L{px:.1f} {py:.1f}")
        area = " ".join(d) + f" L{x+w-16} {y+h-16} L{x+16} {y+h-16} Z"
        accent = ["#38BDF8", "#F472B6", "#34D399", "#FBBF24", "#A78BFA", "#FB7185"][idx]
        parts.append(
            f'<g mask="url(#card-luma-mask)" style="mix-blend-mode:{blend}">'
            f'<path d="{area}" fill="{accent}" fill-opacity="0.45"/>'
            f'<path d="{" ".join(d)}" fill="none" stroke="{accent}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'
            f"</g>"
        )
        # Pill badges
        for b in range(3):
            bx = x + 16 + b * 46
            parts.append(
                f'<rect x="{bx}" y="{y+16}" width="36" height="10" rx="5" fill="#F8FAFC" fill-opacity="{0.22 + b*0.12:.2f}"/>'
            )
        parts.append("</g>")

    parts.append("</svg>")
    return "\n".join(parts)


def gen_particle_chart() -> str:
    rng = random.Random(1337)
    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512" color="#2563EB">',
        "<defs>",
        '<g id="node-badge">',
        '<circle cx="0" cy="0" r="3.6" fill="currentColor" fill-opacity="0.85" stroke="#FFFFFF" stroke-width="1.2" paint-order="stroke fill"/>',
        '<circle cx="0" cy="0" r="1.2" fill="#FFFFFF"/>',
        "</g>",
        '<linearGradient id="chart-bg" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#F8FAFC"/>',
        '<stop offset="100%" stop-color="#E2E8F0"/>',
        "</linearGradient>",
        "</defs>",
        '<rect width="512" height="512" fill="url(#chart-bg)"/>',
    ]

    # Gridlines themed by currentColor
    parts.append('<g stroke="currentColor" stroke-opacity="0.14" stroke-width="1">')
    for g in range(16):
        pos = 24 + g * 30.5
        parts.append(f'<line x1="24" y1="{pos:.1f}" x2="488" y2="{pos:.1f}"/>')
        parts.append(f'<line x1="{pos:.1f}" y1="24" x2="{pos:.1f}" y2="488"/>')
    parts.append("</g>")

    # 350 quadratic/cubic sparkline curves
    palette = ["#2563EB", "#7C3AED", "#059669", "#D97706", "#DC2626", "currentColor"]
    for i in range(350):
        x0 = rng.uniform(28, 380)
        y0 = rng.uniform(36, 476)
        dx = rng.uniform(25, 110)
        y1 = max(32.0, min(480.0, y0 + rng.uniform(-35, 35)))
        cy = max(28.0, min(484.0, (y0 + y1) * 0.5 + rng.uniform(-24, 24)))
        col = palette[i % len(palette)]
        dash = ' stroke-dasharray="4 2"' if i % 7 == 0 else ""
        parts.append(
            f'<path d="M{x0:.1f} {y0:.1f} Q{x0+dx*0.5:.1f} {cy:.1f} {x0+dx:.1f} {y1:.1f}" '
            f'fill="none" stroke="{col}" stroke-width="1.1" stroke-opacity="0.38"{dash}/>'
        )

    # 1,500 scatter data points (circles + rects)
    for i in range(1500):
        x = rng.uniform(28, 484)
        y = rng.uniform(28, 484)
        col = palette[i % len(palette)]
        op = 0.25 + (i % 6) * 0.12
        if i % 3 == 0:
            r = rng.uniform(1.5, 5.2)
            parts.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{col}" fill-opacity="{op:.2f}"/>')
        else:
            w = rng.uniform(2.5, 7.5)
            h = rng.uniform(2.5, 7.5)
            parts.append(
                f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="1.2" '
                f'fill="{col}" fill-opacity="{op:.2f}"/>'
            )

    # 300 <use> badge instances
    for i in range(300):
        x = rng.uniform(32, 480)
        y = rng.uniform(32, 480)
        sc = rng.uniform(0.75, 1.45)
        parts.append(f'<use href="#node-badge" transform="translate({x:.1f},{y:.1f}) scale({sc:.2f})"/>')

    parts.append("</svg>")
    return "\n".join(parts)


def gen_nested_clips_masks() -> str:
    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">',
        "<defs>",
        '<linearGradient id="prism" x1="0%" y1="0%" x2="100%" y2="100%">',
        '<stop offset="0%" stop-color="#FF006E"/>',
        '<stop offset="33%" stop-color="#FB5607"/>',
        '<stop offset="66%" stop-color="#FFBE0B"/>',
        '<stop offset="100%" stop-color="#3A86FF"/>',
        "</linearGradient>",
        '<radialGradient id="radial-luma" cx="50%" cy="50%" r="50%">',
        '<stop offset="0%" stop-color="#FFFFFF"/>',
        '<stop offset="70%" stop-color="#999999"/>',
        '<stop offset="100%" stop-color="#000000"/>',
        "</radialGradient>",
        '<clipPath id="clip-outer"><circle cx="256" cy="256" r="236"/></clipPath>',
        '<clipPath id="clip-multi">',
        '<rect x="44" y="44" width="200" height="424" rx="24"/>',
        '<rect x="268" y="44" width="200" height="424" rx="24"/>',
        "</clipPath>",
        '<clipPath id="clip-bbox" clipPathUnits="objectBoundingBox">',
        '<polygon points="0.5,0.03 0.97,0.5 0.5,0.97 0.03,0.5"/>',
        "</clipPath>",
        '<mask id="mask-luma" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="512">',
        '<rect width="512" height="512" fill="url(#radial-luma)"/>',
        '<circle cx="256" cy="256" r="64" fill="#222222"/>',
        "</mask>",
        '<mask id="mask-alpha" mask-type="alpha" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="512">',
        '<circle cx="190" cy="256" r="150" fill="#000000" fill-opacity="0.85"/>',
        '<circle cx="322" cy="256" r="150" fill="#000000" fill-opacity="0.85"/>',
        "</mask>",
        "</defs>",
        '<rect width="512" height="512" fill="#111827"/>',
    ]

    # Build concentric evenodd star path
    def star_d(cx: float, cy: float, r_out: float, r_in: float, pts: int) -> str:
        coords = []
        for i in range(pts * 2):
            ang = math.pi * i / pts - math.pi / 2
            r = r_out if i % 2 == 0 else r_in
            coords.append(f"{cx + math.cos(ang)*r:.1f} {cy + math.sin(ang)*r:.1f}")
        return "M" + " L".join(coords) + " Z"

    parts.append('<g clip-path="url(#clip-outer)">')
    parts.append('<g mask="url(#mask-luma)">')
    # 10 nested opacity & blend groups
    blends = ["normal", "multiply", "screen", "overlay", "difference", "hard-light"]
    for i in range(10):
        op = 0.88 - i * 0.03
        rot = i * 9
        bm = blends[i % len(blends)]
        parts.append(
            f'<g opacity="{op:.2f}" style="mix-blend-mode:{bm};isolation:isolate" '
            f'transform="rotate({rot} 256 256)">'
        )
        d = (
            star_d(256, 256, 220 - i * 16, 110 - i * 8, 9)
            + " "
            + star_d(256, 256, 150 - i * 11, 72 - i * 5, 9)
        )
        parts.append(
            f'<path d="{d}" fill="url(#prism)" fill-rule="evenodd" '
            f'stroke="#F8FAFC" stroke-width="1.2" stroke-opacity="0.4"/>'
        )
    parts.append("</g>" * 10)
    parts.append("</g>")  # mask-luma

    # Second nested masked + multi-clipped overlay
    parts.append('<g clip-path="url(#clip-multi)" mask="url(#mask-alpha)">')
    parts.append('<rect x="40" y="40" width="432" height="432" clip-path="url(#clip-bbox)" fill="url(#prism)" fill-opacity="0.65"/>')
    parts.append("</g>")
    parts.append("</g></svg>")
    return "\n".join(parts)


def gen_hero_illustration() -> str:
    rng = random.Random(2026)
    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">',
        "<defs>",
        '<linearGradient id="sky" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#0F172A"/>',
        '<stop offset="42%" stop-color="#312E81"/>',
        '<stop offset="76%" stop-color="#DB2777"/>',
        '<stop offset="100%" stop-color="#FB923C"/>',
        "</linearGradient>",
        '<radialGradient id="sun" cx="50%" cy="50%" r="50%">',
        '<stop offset="0%" stop-color="#FEF08A"/>',
        '<stop offset="55%" stop-color="#F97316"/>',
        '<stop offset="100%" stop-color="#F97316" stop-opacity="0"/>',
        "</radialGradient>",
        '<linearGradient id="water" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#4C1D95"/>',
        '<stop offset="50%" stop-color="#1E1B4B"/>',
        '<stop offset="100%" stop-color="#020617"/>',
        "</linearGradient>",
        '<linearGradient id="reflect-mask-grad" x1="0%" y1="0%" x2="0%" y2="100%">',
        '<stop offset="0%" stop-color="#FFFFFF"/>',
        '<stop offset="100%" stop-color="#111111"/>',
        "</linearGradient>",
        '<mask id="water-reflect-mask" maskUnits="userSpaceOnUse" x="0" y="330" width="512" height="182">',
        '<rect x="0" y="330" width="512" height="182" fill="url(#reflect-mask-grad)"/>',
        "</mask>",
        '<filter id="sun-bloom" x="-30%" y="-30%" width="160%" height="160%" color-interpolation-filters="sRGB">',
        '<feGaussianBlur stdDeviation="12"/>',
        "</filter>",
        '<filter id="mountain-shadow" x="-15%" y="-15%" width="130%" height="130%" color-interpolation-filters="sRGB">',
        '<feDropShadow dx="0" dy="8" stdDeviation="6" flood-color="#090D1F" flood-opacity="0.5"/>',
        "</filter>",
        '<g id="pine-tree">',
        '<path d="M0 -24 L10 -6 L4 -6 L13 10 L-13 10 L-4 -6 L-10 -6 Z" fill="#0F172A"/>',
        '<rect x="-2" y="10" width="4" height="6" fill="#020617"/>',
        "</g>",
        '<clipPath id="horizon-clip"><rect x="0" y="0" width="512" height="334"/></clipPath>',
        "</defs>",
        '<rect width="512" height="334" fill="url(#sky)"/>',
        # Stars
    ]
    for i in range(120):
        sx = rng.uniform(6, 506)
        sy = rng.uniform(6, 175)
        sr = rng.uniform(0.6, 2.0)
        parts.append(f'<circle cx="{sx:.1f}" cy="{sy:.1f}" r="{sr:.1f}" fill="#FFFBEB" fill-opacity="{rng.uniform(0.35, 0.95):.2f}"/>')

    # Sun + bloom + screen sunbeams
    parts.append('<circle cx="256" cy="242" r="96" fill="url(#sun)" filter="url(#sun-bloom)"/>')
    parts.append('<circle cx="256" cy="242" r="52" fill="#FEF08A"/>')
    parts.append('<g style="mix-blend-mode:screen" opacity="0.24" clip-path="url(#horizon-clip)">')
    for r in range(12):
        ang = -75 + r * 14
        parts.append(
            f'<polygon points="256,242 232,-40 280,-40" fill="#FDE68A" transform="rotate({ang} 256 242)"/>'
        )
    parts.append("</g>")

    # 5 layered mountain ranges with cubic ridges + cast shadow filter
    ridge_colors = ["#4C1D95", "#3B0764", "#1E1B4B", "#172554", "#0F172A"]
    for layer in range(5):
        base_y = 215 + layer * 24
        d = [f"M-10 340 L-10 {base_y}"]
        x = -10.0
        while x < 525:
            nx = x + rng.uniform(32, 68)
            peak_y = base_y - rng.uniform(18, 65 - layer * 7)
            d.append(f"C{x+14:.1f} {peak_y:.1f} {nx-14:.1f} {peak_y:.1f} {nx:.1f} {base_y + rng.uniform(-8, 12):.1f}")
            x = nx
        d.append("L525 340 Z")
        flt = ' filter="url(#mountain-shadow)"' if layer in (1, 3) else ""
        parts.append(f'<path d="{" ".join(d)}" fill="{ridge_colors[layer]}"{flt}/>')

    # 80 instanced pine trees along foreground silhouette
    for i in range(80):
        tx = rng.uniform(8, 504)
        ty = 322 + rng.uniform(-6, 6)
        sc = rng.uniform(0.55, 1.35)
        parts.append(f'<use href="#pine-tree" transform="translate({tx:.1f},{ty:.1f}) scale({sc:.2f})"/>')

    # Water + luminance-masked reflection ripples
    parts.append('<rect x="0" y="330" width="512" height="182" fill="url(#water)"/>')
    parts.append('<g mask="url(#water-reflect-mask)">')
    for i in range(65):
        ry = 336 + i * 2.6
        rw = max(14.0, 145 - i * 1.7 + math.sin(i * 0.9) * 24)
        rx = 256 - rw * 0.5 + math.cos(i * 1.3) * 14
        col = "#FDE047" if i < 22 else ("#FB923C" if i < 45 else "#F472B6")
        parts.append(
            f'<rect x="{rx:.1f}" y="{ry:.1f}" width="{rw:.1f}" height="1.8" rx="0.9" '
            f'fill="{col}" fill-opacity="{0.75 - i*0.009:.2f}"/>'
        )
    parts.append("</g>")
    parts.append("</svg>")
    return "\n".join(parts)


def _encode_png_uri(width: int, height: int, rgba: bytes) -> str:
    raw = bytearray()
    row_bytes = width * 4
    for y in range(height):
        raw.append(0)
        raw.extend(rgba[y * row_bytes : (y + 1) * row_bytes])
    compressed = zlib.compress(bytes(raw), level=6)

    def chunk(tag: bytes, payload: bytes) -> bytes:
        crc = zlib.crc32(tag + payload) & 0xFFFFFFFF
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    return "data:image/png;base64," + base64.b64encode(png).decode("ascii")


def gen_patterns_and_images() -> str:
    # Procedural 64x64 sunset media card PNG
    w1, h1 = 64, 64
    rgba1 = bytearray(w1 * h1 * 4)
    for y in range(h1):
        v = y / (h1 - 1)
        for x in range(w1):
            u = x / (w1 - 1)
            o = (y * w1 + x) * 4
            r = int(24 + 215 * (0.4 + 0.6 * u) * (1.0 - 0.35 * v))
            g = int(40 + 140 * math.sin(u * math.pi) * (1.0 - 0.5 * v))
            b = int(95 + 150 * v)
            # Mountain silhouette band
            ridge = 0.62 + 0.12 * math.sin(u * 9.0) + 0.06 * math.cos(u * 17.0)
            if v > ridge:
                r, g, b = int(r * 0.28), int(g * 0.32), int(b * 0.45)
            rgba1[o : o + 4] = bytes((min(255, r), min(255, g), min(255, b), 255))
    photo_uri = _encode_png_uri(w1, h1, bytes(rgba1))

    # Procedural 48x48 geometric jewel avatar PNG
    w2, h2 = 48, 48
    rgba2 = bytearray(w2 * h2 * 4)
    for y in range(h2):
        for x in range(w2):
            o = (y * w2 + x) * 4
            dx = (x - 23.5) / 24.0
            dy = (y - 23.5) / 24.0
            rad = math.sqrt(dx * dx + dy * dy)
            ang = math.atan2(dy, dx)
            r = int(128 + 110 * math.cos(ang * 3.0 + rad * 4.0))
            g = int(128 + 100 * math.sin(ang * 2.0 - rad * 5.0))
            b = int(185 + 65 * (1.0 - min(1.0, rad)))
            rgba2[o : o + 4] = bytes((max(0, min(255, r)), max(0, min(255, g)), max(0, min(255, b)), 255))
    avatar_uri = _encode_png_uri(w2, h2, bytes(rgba2))

    # Embedded vector SVG badge (data:image/svg+xml)
    badge_uri = "data:image/svg+xml;base64," + base64.b64encode(
        b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">'
        b'<rect width="32" height="32" rx="10" fill="#10B981"/>'
        b'<path d="M9 16.5 L14 21.5 L23 11.5" fill="none" stroke="#FFFFFF" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>'
        b"</svg>"
    ).decode("ascii")

    parts: list[str] = [
        '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 512 512" width="512" height="512">',
        "<defs>",
        f'<image id="hero-photo" width="64" height="64" xlink:href="{photo_uri}"/>',
        f'<image id="avatar-img" width="48" height="48" xlink:href="{avatar_uri}"/>',
        # 1. Blueprint dot-grid vector pattern covering full canvas
        '<pattern id="dot-grid" width="16" height="16" patternUnits="userSpaceOnUse">',
        '<rect width="16" height="16" fill="#0F172A"/>',
        '<circle cx="8" cy="8" r="1.4" fill="#334155"/>',
        "</pattern>",
        # 2. Diagonal 45-deg hatch pattern
        '<pattern id="diag-hatch" width="12" height="12" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">',
        '<rect width="12" height="12" fill="#1E293B"/>',
        '<rect width="5" height="12" fill="#38BDF8" fill-opacity="0.35"/>',
        "</pattern>",
        # 3. Rotated diamond accent pattern
        '<pattern id="diamond-pat" width="18" height="18" patternUnits="userSpaceOnUse" patternTransform="rotate(30)">',
        '<rect width="18" height="18" fill="#172554"/>',
        '<polygon points="9,2 16,9 9,16 2,9" fill="#60A5FA" fill-opacity="0.55"/>',
        "</pattern>",
        # 4. Figma Image Fill patterns (objectBoundingBox 1x1 + <use href="#img">)
        '<pattern id="figma-hero-fill" patternContentUnits="objectBoundingBox" width="1" height="1">',
        f'<use xlink:href="#hero-photo" transform="scale({1.0 / 64.0:.8f})"/>',
        "</pattern>",
        '<pattern id="figma-avatar-fill" patternContentUnits="objectBoundingBox" width="1" height="1">',
        f'<use xlink:href="#avatar-img" transform="scale({1.0 / 48.0:.8f})"/>',
        "</pattern>",
        # 5. Pattern containing embedded image + vector overlay
        '<pattern id="tiled-badge" width="32" height="32" patternUnits="userSpaceOnUse">',
        f'<image x="4" y="4" width="24" height="24" href="{avatar_uri}" opacity="0.85"/>',
        '<rect x="4" y="4" width="24" height="24" rx="6" fill="none" stroke="#F8FAFC" stroke-opacity="0.4" stroke-width="1.2"/>',
        "</pattern>",
        '<clipPath id="thumb-clip"><rect x="0" y="0" width="96" height="72" rx="12"/></clipPath>',
        "</defs>",
        # Full backdrop with vector dot-grid pattern
        '<rect width="512" height="512" fill="url(#dot-grid)"/>',
        # Top diagonal hatch banner
        '<rect x="20" y="18" width="472" height="44" rx="12" fill="url(#diag-hatch)" stroke="#38BDF8" stroke-opacity="0.45" stroke-width="1.5"/>',
        # 2 large Figma Image Fill media cards
        '<rect x="20" y="78" width="226" height="168" rx="18" fill="url(#figma-hero-fill)" stroke="#94A3B8" stroke-opacity="0.35" stroke-width="2"/>',
        '<rect x="266" y="78" width="226" height="168" rx="18" fill="url(#diamond-pat)" stroke="#60A5FA" stroke-opacity="0.5" stroke-width="2"/>',
        # 4 Figma circular avatars overlapping media cards
        '<circle cx="62" cy="212" r="26" fill="url(#figma-avatar-fill)" stroke="#FFFFFF" stroke-width="3"/>',
        '<circle cx="122" cy="212" r="26" fill="url(#figma-avatar-fill)" stroke="#38BDF8" stroke-width="3"/>',
        '<circle cx="308" cy="212" r="26" fill="url(#figma-avatar-fill)" stroke="#F59E0B" stroke-width="3"/>',
        '<circle cx="368" cy="212" r="26" fill="url(#figma-avatar-fill)" stroke="#10B981" stroke-width="3"/>',
        # Middle tiled image-in-pattern strip
        '<rect x="20" y="262" width="472" height="96" rx="16" fill="url(#tiled-badge)" stroke="url(#diag-hatch)" stroke-width="5"/>',
    ]

    # Bottom row: 4 clipped <image> thumbnails (slice & meet) + embedded SVG status badges
    for i in range(4):
        tx = 20 + i * 124
        par = "xMidYMid slice" if i % 2 == 0 else "xMidYMid meet"
        src = photo_uri if i % 2 == 0 else avatar_uri
        parts.append(f'<g transform="translate({tx}, 376)">')
        parts.append('<rect width="100" height="116" rx="14" fill="#1E293B" stroke="#334155" stroke-width="1.2"/>')
        parts.append('<g transform="translate(2, 2)" clip-path="url(#thumb-clip)">')
        parts.append(f'<image x="0" y="0" width="96" height="72" href="{src}" preserveAspectRatio="{par}"/>')
        parts.append("</g>")
        parts.append(f'<image x="70" y="82" width="24" height="24" href="{badge_uri}"/>')
        parts.append('<rect x="10" y="86" width="48" height="6" rx="3" fill="#CBD5E1"/>')
        parts.append('<rect x="10" y="98" width="32" height="5" rx="2.5" fill="#64748B"/>')
        parts.append("</g>")

    parts.append("</svg>")
    return "\n".join(parts)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    specs = {
        "stress_dense_map_512.svg": gen_dense_map(),
        "stress_glass_ui_filters_512.svg": gen_glass_ui_filters(),
        "stress_particle_chart_512.svg": gen_particle_chart(),
        "stress_nested_clips_masks_512.svg": gen_nested_clips_masks(),
        "stress_hero_illustration_512.svg": gen_hero_illustration(),
        "stress_patterns_and_images_512.svg": gen_patterns_and_images(),
    }
    for name, content in specs.items():
        path = OUT_DIR / name
        path.write_text(content, encoding="utf-8")
        print(f"Wrote {path.name:36s} {len(content):8d} bytes")


if __name__ == "__main__":
    main()
