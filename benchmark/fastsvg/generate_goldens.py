#!/usr/bin/env python3
"""Generate golden PNGs via rsvg-convert and write benchmark/fastsvg/manifest.json."""

from __future__ import annotations

import base64
import hashlib
import json
import struct
import subprocess
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FASTSVG_BENCH = ROOT / "benchmark" / "fastsvg"
FIXTURES_DIR = FASTSVG_BENCH / "fixtures"
GOLDENS_DIR = FASTSVG_BENCH / "goldens"
MANIFEST_PATH = FASTSVG_BENCH / "manifest.json"


def _encode_png_data_uri(width: int, height: int, rgba: bytes) -> str:
    raw = bytearray()
    row_bytes = width * 4
    for y in range(height):
        raw.append(0)
        raw.extend(rgba[y * row_bytes : (y + 1) * row_bytes])
    compressed = zlib.compress(bytes(raw), level=9)

    def chunk(tag: bytes, payload: bytes) -> bytes:
        crc = zlib.crc32(tag + payload) & 0xFFFFFFFF
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", crc)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", compressed) + chunk(b"IEND", b"")
    return "data:image/png;base64," + base64.b64encode(png).decode("ascii")


def _quadrant_png_uri(size: int = 16) -> str:
    rgba = bytearray(size * size * 4)
    half = size // 2
    for y in range(size):
        for x in range(size):
            o = (y * size + x) * 4
            if y < half and x < half:
                rgba[o : o + 4] = b"\xe5\x39\x35\xff"  # red
            elif y < half and x >= half:
                rgba[o : o + 4] = b"\x43\xa0\x47\xff"  # green
            elif y >= half and x < half:
                rgba[o : o + 4] = b"\x1e\x88\xe5\xff"  # blue
            else:
                rgba[o : o + 4] = b"\xfd\xd8\x35\xff"  # yellow
    return _encode_png_data_uri(size, size, bytes(rgba))


def _gradient_photo_png_uri(size: int = 32) -> str:
    rgba = bytearray(size * size * 4)
    for y in range(size):
        for x in range(size):
            o = (y * size + x) * 4
            u = x / max(1, size - 1)
            v = y / max(1, size - 1)
            r = int(20 + 220 * u)
            g = int(45 + 165 * (1.0 - v))
            b = int(110 + 135 * v)
            # Soft glowing sun disc in upper-left quadrant
            dx = u - 0.32
            dy = v - 0.30
            d2 = dx * dx + dy * dy
            if d2 < 0.045:
                t = 1.0 - d2 / 0.045
                r = min(255, int(r + (255 - r) * t))
                g = min(255, int(g + (241 - g) * t))
                b = min(255, int(b + (118 - b) * t))
            rgba[o : o + 4] = bytes((r, g, b, 255))
    return _encode_png_data_uri(size, size, bytes(rgba))


_QUAD_PNG_16 = _quadrant_png_uri(16)
_PHOTO_PNG_32 = _gradient_photo_png_uri(32)
_BADGE_SVG_URI = "data:image/svg+xml;base64," + base64.b64encode(
    b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
    b'<circle cx="12" cy="12" r="10" fill="#7C3AED"/>'
    b'<path d="M7 12 L10.5 15.5 L17 9" fill="none" stroke="#FFFFFF" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'
    b"</svg>"
).decode("ascii")


FIXTURE_SPECS = [
    # ---- Geometry (P0) ----
    {
        "id": "01_path_all_commands",
        "rel": "geometry/01_path_all_commands.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["path", "M/L/H/V/C/S/Q/T/Z", "relative", "scientific", "compact"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <path d="M12 16 H60 V44 L44 56 h-20 v-12 z" fill="#1E88E5"/>
  <path d="M72 18 C84 6 106 6 116 22 S112 54 92 50 Z" fill="#43A047"/>
  <path d="M14 78 Q34 58 54 78 T94 78 l16 24 -96 0 z" fill="#FB8C00"/>
  <path d="M2.5e1 1.1e2 l25.5.5 25-10.5" fill="none" stroke="#8E24AA" stroke-width="5" stroke-linecap="round"/>
</svg>
""",
    },
    {
        "id": "02_arc_flags_and_rotation",
        "rel": "geometry/02_arc_flags_and_rotation.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["path", "arc", "large-arc", "sweep", "rotation", "radius-scale"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <path d="M20 40 A22 14 0 0 0 56 40" fill="none" stroke="#E53935" stroke-width="4"/>
  <path d="M20 40 A22 14 0 0 1 56 40" fill="none" stroke="#1E88E5" stroke-width="4"/>
  <path d="M72 40 A22 14 0 1 0 108 40" fill="none" stroke="#43A047" stroke-width="4"/>
  <path d="M72 40 A22 14 0 1 1 108 40" fill="none" stroke="#FB8C00" stroke-width="4"/>
  <path d="M22 96 A26 12 35 1 1 86 96 Z" fill="#8E24AA" fill-opacity="0.8"/>
  <path d="M90 108 A5 3 0 01120 108" fill="none" stroke="#00897B" stroke-width="4"/>
  <path d="M16 118 A0 10 20 0 1 60 118" fill="none" stroke="#3949AB" stroke-width="4"/>
</svg>
""",
    },
    {
        "id": "03_basic_shapes_and_rx_ry",
        "rel": "geometry/03_basic_shapes_and_rx_ry.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["rect", "rx!=ry", "circle", "ellipse", "line", "polyline", "polygon"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="8" y="8" width="48" height="32" rx="16" ry="6" fill="#039BE5"/>
  <rect x="68" y="8" width="48" height="32" rx="30" fill="#00ACC1"/>
  <circle cx="32" cy="70" r="20" fill="#FDD835"/>
  <ellipse cx="92" cy="70" rx="26" ry="15" fill="#F4511E"/>
  <line x1="10" y1="108" x2="54" y2="120" stroke="#3949AB" stroke-width="5" stroke-linecap="round"/>
  <polyline points="62,120 74,100 86,118 98,102" fill="none" stroke="#43A047" stroke-width="4" stroke-linejoin="round"/>
  <polygon points="112,96 122,118 102,118" fill="#8E24AA"/>
</svg>
""",
    },
    {
        "id": "04_nested_transforms",
        "rel": "geometry/04_nested_transforms.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["transform", "translate", "scale", "rotate-pivot", "skewX", "skewY", "matrix"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <g transform="translate(16 12)">
    <rect x="0" y="0" width="32" height="24" fill="#1E88E5" transform="rotate(25 16 12)"/>
    <g transform="translate(56 8) scale(1.2 0.8)">
      <rect x="0" y="0" width="30" height="30" fill="#43A047" transform="skewX(15)"/>
    </g>
  </g>
  <rect x="16" y="72" width="36" height="28" fill="#FB8C00" transform="skewY(-12)"/>
  <rect x="0" y="0" width="28" height="28" fill="#E53935" transform="matrix(0.866 0.5 -0.5 0.866 86 72)"/>
</svg>
""",
    },
    {
        "id": "05_viewbox_meet_slice_none",
        "rel": "geometry/05_viewbox_meet_slice_none.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["viewBox", "preserveAspectRatio", "meet", "slice", "none", "nested-svg"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="4" y="4" width="120" height="34" fill="#ECEFF1"/>
  <svg x="4" y="4" width="120" height="34" viewBox="0 0 20 20" preserveAspectRatio="xMidYMid meet">
    <circle cx="10" cy="10" r="9" fill="#1E88E5"/>
  </svg>
  <rect x="4" y="46" width="120" height="34" fill="#ECEFF1"/>
  <svg x="4" y="46" width="120" height="34" viewBox="0 0 20 20" preserveAspectRatio="xMaxYMax slice">
    <circle cx="10" cy="10" r="10" fill="#43A047"/>
  </svg>
  <rect x="4" y="88" width="120" height="34" fill="#ECEFF1"/>
  <svg x="4" y="88" width="120" height="34" viewBox="0 0 20 20" preserveAspectRatio="none">
    <circle cx="10" cy="10" r="9" fill="#FB8C00"/>
  </svg>
</svg>
""",
    },
    {
        "id": "06_units_and_percentages",
        "rel": "geometry/06_units_and_percentages.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["units", "percent", "pt", "mm", "cm", "in"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" width="128px" height="128px" viewBox="0 0 128 128">
  <rect x="10%" y="10%" width="80%" height="25%" fill="#1E88E5"/>
  <rect x="12pt" y="50%" width="36pt" height="18pt" fill="#43A047"/>
  <rect x="20mm" y="50%" width="10mm" height="8mm" fill="#FB8C00"/>
  <circle cx="50%" cy="84%" r="10%" fill="#E53935"/>
</svg>
""",
    },
    {
        "id": "07_fill_rules",
        "rel": "geometry/07_fill_rules.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["fill-rule", "nonzero", "evenodd"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <polygon points="34,12 46,56 10,28 58,28 22,56" fill="#1E88E5" fill-rule="nonzero"/>
  <polygon points="94,12 106,56 70,28 118,28 82,56" fill="#E53935" fill-rule="evenodd"/>
  <path d="M12 72 H56 V116 H12 Z M24 84 H44 V104 H24 Z" fill="#43A047" fill-rule="nonzero"/>
  <path d="M72 72 H116 V116 H72 Z M84 84 H104 V104 H84 Z" fill="#8E24AA" fill-rule="evenodd"/>
</svg>
""",
    },
    {
        "id": "08_display_visibility",
        "rel": "geometry/08_display_visibility.svg",
        "group": "geometry",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["display", "visibility", "inheritance"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="8" y="8" width="48" height="48" fill="#1E88E5"/>
  <g display="none">
    <rect x="72" y="8" width="48" height="48" fill="#E53935"/>
    <circle cx="96" cy="32" r="18" fill="#FDD835" display="inline"/>
  </g>
  <g visibility="hidden">
    <rect x="8" y="72" width="48" height="48" fill="#FB8C00"/>
    <circle cx="96" cy="96" r="22" fill="#43A047" visibility="visible"/>
  </g>
</svg>
""",
    },
    # ---- Paint (P0) ----
    {
        "id": "09_fill_stroke_opacity",
        "rel": "paint/09_fill_stroke_opacity.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["fill-opacity", "stroke-opacity", "opacity"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="8" y="8" width="112" height="112" fill="#FFF3E0"/>
  <circle cx="48" cy="54" r="32" fill="#1E88E5" fill-opacity="0.6" stroke="#0D47A1" stroke-width="10" stroke-opacity="0.8"/>
  <circle cx="80" cy="74" r="32" fill="#E53935" stroke="#B71C1C" stroke-width="10" opacity="0.5"/>
</svg>
""",
    },
    {
        "id": "10_stroke_caps_joins_miter",
        "rel": "paint/10_stroke_caps_joins_miter.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["stroke-linecap", "stroke-linejoin", "stroke-miterlimit", "stroke-width=0"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <line x1="20" y1="18" x2="108" y2="18" stroke="#1E88E5" stroke-width="12" stroke-linecap="butt"/>
  <line x1="20" y1="38" x2="108" y2="38" stroke="#43A047" stroke-width="12" stroke-linecap="round"/>
  <line x1="20" y1="58" x2="108" y2="58" stroke="#FB8C00" stroke-width="12" stroke-linecap="square"/>
  <polyline points="12,114 28,76 44,114" fill="none" stroke="#8E24AA" stroke-width="8" stroke-linejoin="miter" stroke-miterlimit="10"/>
  <polyline points="48,114 64,76 80,114" fill="none" stroke="#E53935" stroke-width="8" stroke-linejoin="miter" stroke-miterlimit="1.5"/>
  <polyline points="84,114 100,76 116,114" fill="none" stroke="#00897B" stroke-width="8" stroke-linejoin="round"/>
  <line x1="10" y1="124" x2="118" y2="124" stroke="#000000" stroke-width="0"/>
</svg>
""",
    },
    {
        "id": "11_stroke_dash_and_dots",
        "rel": "paint/11_stroke_dash_and_dots.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["stroke-dasharray", "odd-dash", "negative-dashoffset", "zero-length-dots"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <line x1="12" y1="22" x2="116" y2="22" stroke="#1E88E5" stroke-width="6" stroke-dasharray="12 6 4"/>
  <line x1="12" y1="48" x2="116" y2="48" stroke="#43A047" stroke-width="6" stroke-dasharray="14 8" stroke-dashoffset="-6"/>
  <line x1="16" y1="78" x2="112" y2="78" stroke="#E53935" stroke-width="8" stroke-dasharray="0 16" stroke-linecap="round"/>
  <line x1="16" y1="104" x2="112" y2="104" stroke="#8E24AA" stroke-width="8" stroke-dasharray="0 16" stroke-linecap="square"/>
</svg>
""",
    },
    {
        "id": "12_linear_gradient_bbox_4to1",
        "rel": "paint/12_linear_gradient_bbox_4to1.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["linearGradient", "objectBoundingBox", "userSpaceOnUse", "spreadMethod", "stop-opacity"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <linearGradient id="g-bbox" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#1FE0F4"/>
      <stop offset="50%" stop-color="#1294EC" stop-opacity="0.7"/>
      <stop offset="100%" stop-color="#0364F7"/>
    </linearGradient>
    <linearGradient id="g-reflect" x1="20" y1="0" x2="52" y2="0" gradientUnits="userSpaceOnUse" spreadMethod="reflect">
      <stop offset="0%" stop-color="#FCD514"/>
      <stop offset="100%" stop-color="#E53935"/>
    </linearGradient>
    <linearGradient id="g-repeat" x1="20" y1="0" x2="52" y2="0" gradientUnits="userSpaceOnUse" spreadMethod="repeat">
      <stop offset="0%" stop-color="#43A047"/>
      <stop offset="50%" stop-color="#43A047"/>
      <stop offset="50%" stop-color="#1E88E5"/>
      <stop offset="100%" stop-color="#1E88E5"/>
    </linearGradient>
  </defs>
  <rect x="8" y="8" width="112" height="28" rx="6" fill="url(#g-bbox)"/>
  <rect x="8" y="48" width="112" height="30" rx="6" fill="url(#g-reflect)"/>
  <rect x="8" y="90" width="112" height="30" rx="6" fill="url(#g-repeat)"/>
</svg>
""",
    },
    {
        "id": "13_radial_gradient_transform",
        "rel": "paint/13_radial_gradient_transform.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["radialGradient", "gradientTransform", "focal", "href-inheritance"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <radialGradient id="base-stops">
      <stop offset="0%" stop-color="#FFF176"/>
      <stop offset="55%" stop-color="#FB8C00"/>
      <stop offset="100%" stop-color="#B71C1C"/>
    </radialGradient>
    <radialGradient id="rad-xf" href="#base-stops" cx="0.5" cy="0.5" r="0.5" fx="0.32" fy="0.32"
      gradientTransform="translate(0.5 0.5) rotate(25) scale(1.2 0.7) translate(-0.5 -0.5)"/>
  </defs>
  <rect x="10" y="10" width="108" height="108" rx="18" fill="url(#rad-xf)"/>
</svg>
""",
    },
    {
        "id": "14_inline_style_and_inheritance",
        "rel": "paint/14_inline_style_and_inheritance.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["inline-style", "inheritance", "colors", "rgba", "fill=none"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <g fill="#1E88E5" stroke="#0D47A1" stroke-width="4">
    <rect x="10" y="10" width="44" height="44"/>
    <rect x="74" y="10" width="44" height="44" style="fill: #E53935; stroke: none;"/>
    <circle cx="32" cy="92" r="22" style="fill: rgba(67, 160, 71, 0.75); stroke-width: 6;"/>
    <circle cx="96" cy="92" r="22" fill="none" style="stroke: rebeccapurple; stroke-width: 8;"/>
  </g>
</svg>
""",
    },
    {
        "id": "15_current_color_icon",
        "rel": "paint/15_current_color_icon.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["currentColor", "color-inheritance"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128" color="#0364F7">
  <rect x="12" y="12" width="104" height="104" rx="24" fill="currentColor" fill-opacity="0.16" stroke="currentColor" stroke-width="6"/>
  <path d="M38 66 L56 84 L92 46" fill="none" stroke="currentColor" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="98" cy="30" r="10" fill="#E53935"/>
</svg>
""",
    },
    {
        "id": "16_group_opacity_overlap",
        "rel": "paint/16_group_opacity_overlap.svg",
        "group": "paint",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["group-opacity", "saveLayer", "overlap"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="0" y="0" width="128" height="128" fill="#FFFFFF"/>
  <g opacity="0.5">
    <circle cx="50" cy="64" r="36" fill="#1E88E5"/>
    <circle cx="78" cy="64" r="36" fill="#E53935"/>
  </g>
</svg>
""",
    },
    # ---- Structure (P0 + P1 preview) ----
    {
        "id": "17_defs_use_two_colors",
        "rel": "structure/17_defs_use_two_colors.svg",
        "group": "structure",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["defs", "symbol", "use", "forward-ref", "xlink:href", "href"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 128 128" width="128" height="128">
  <use href="#star" x="12" y="14" fill="#1E88E5"/>
  <use xlink:href="#star" x="66" y="14" fill="#E53935"/>
  <use href="#badge" x="24" y="68" width="80" height="48"/>
  <defs>
    <polygon id="star" points="25,2 32,18 49,19 36,30 40,47 25,38 10,47 14,30 1,19 18,18"/>
    <symbol id="badge" viewBox="0 0 80 48">
      <rect x="2" y="2" width="76" height="44" rx="12" fill="#43A047"/>
      <circle cx="40" cy="24" r="12" fill="#FDD835"/>
    </symbol>
  </defs>
</svg>
""",
    },
    {
        "id": "18_clip_path_multi_child",
        "rel": "structure/18_clip_path_multi_child.svg",
        "group": "structure",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["clipPath", "multi-child-union", "nested-clip", "clip-rule"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <clipPath id="outer-clip">
      <rect x="16" y="16" width="96" height="96" rx="16"/>
    </clipPath>
    <clipPath id="two-circles">
      <circle cx="46" cy="64" r="34"/>
      <circle cx="82" cy="64" r="34"/>
    </clipPath>
  </defs>
  <g clip-path="url(#outer-clip)">
    <rect x="0" y="0" width="128" height="128" fill="#1E88E5" clip-path="url(#two-circles)"/>
  </g>
</svg>
""",
    },
    {
        "id": "19_clip_path_object_bbox",
        "rel": "structure/19_clip_path_object_bbox.svg",
        "group": "structure",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["clipPath", "objectBoundingBox"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <clipPath id="bbox-clip" clipPathUnits="objectBoundingBox">
      <circle cx="0.5" cy="0.5" r="0.45"/>
    </clipPath>
  </defs>
  <rect x="8" y="28" width="112" height="72" fill="#FB8C00" clip-path="url(#bbox-clip)"/>
</svg>
""",
    },
    {
        "id": "20_nested_svg_clip_overflow",
        "rel": "structure/20_nested_svg_clip_overflow.svg",
        "group": "structure",
        "tier": "P0",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["nested-svg", "viewport-clip"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect x="24" y="24" width="80" height="80" fill="#ECEFF1"/>
  <svg x="24" y="24" width="80" height="80" viewBox="0 0 80 80">
    <circle cx="40" cy="40" r="56" fill="#00897B"/>
    <circle cx="40" cy="40" r="24" fill="#FDD835"/>
  </svg>
</svg>
""",
    },
    {
        "id": "21_mask_luminance_p1",
        "rel": "structure/21_mask_luminance_p1.svg",
        "group": "structure",
        "tier": "P1",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["mask", "luminance-bt709"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <mask id="rgb-mask" maskUnits="userSpaceOnUse" x="0" y="0" width="128" height="128">
      <rect x="8" y="8" width="32" height="112" fill="#FF0000"/>
      <rect x="48" y="8" width="32" height="112" fill="#00FF00"/>
      <rect x="88" y="8" width="32" height="112" fill="#0000FF"/>
    </mask>
  </defs>
  <rect x="0" y="0" width="128" height="128" fill="#111111" mask="url(#rgb-mask)"/>
</svg>
""",
    },
    {
        "id": "22_filter_shadow_p1",
        "rel": "structure/22_filter_shadow_p1.svg",
        "group": "structure",
        "tier": "P1",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["filter", "feGaussianBlur", "feOffset", "feComposite", "feFlood"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <filter id="cast-shadow" x="0" y="0" width="128" height="128"
      filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
      <feGaussianBlur in="SourceAlpha" stdDeviation="4"/>
      <feOffset dx="-2" dy="8" result="shifted"/>
      <feComposite in="shifted" in2="SourceAlpha" operator="out" result="shadow"/>
      <feFlood flood-color="#00225E" flood-opacity="0.45"/>
      <feComposite in2="shadow" operator="in"/>
    </filter>
  </defs>
  <rect x="0" y="0" width="128" height="128" fill="#E3F2FD"/>
  <circle cx="64" cy="56" r="30" fill="#FFFFFF" filter="url(#cast-shadow)"/>
  <circle cx="64" cy="56" r="30" fill="#FCD514"/>
</svg>
""",
    },
    {
        "id": "23_blend_and_paint_order_p1",
        "rel": "paint/23_blend_and_paint_order_p1.svg",
        "group": "paint",
        "tier": "P1",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["mix-blend-mode", "paint-order", "shape-rendering"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <rect width="128" height="128" fill="#FFF8E1"/>
  <circle cx="46" cy="44" r="28" fill="#1E88E5"/>
  <circle cx="76" cy="44" r="28" fill="#F4511E" style="mix-blend-mode: multiply;"/>
  <rect x="18" y="80" width="40" height="32" rx="6" fill="#43A047" stroke="#1B5E20" stroke-width="10" paint-order="stroke fill"/>
  <rect x="74" y="80" width="36" height="32" fill="#8E24AA" shape-rendering="crispEdges"/>
</svg>
""",
    },
    {
        "id": "24_markers_and_non_scaling_stroke_p1",
        "rel": "structure/24_markers_and_non_scaling_stroke_p1.svg",
        "group": "structure",
        "tier": "P1",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["marker", "orient-auto-start-reverse", "non-scaling-stroke"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <marker id="arrow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#E53935"/>
    </marker>
    <marker id="dot" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="5" markerHeight="5">
      <circle cx="5" cy="5" r="4" fill="#43A047"/>
    </marker>
  </defs>
  <polyline points="20,44 64,20 108,44" fill="none" stroke="#1E88E5" stroke-width="4"
    marker-start="url(#arrow)" marker-mid="url(#dot)" marker-end="url(#arrow)"/>
  <g transform="translate(16 74) scale(4 1)">
    <rect x="0" y="0" width="24" height="36" fill="#FFF3E0" stroke="#FB8C00" stroke-width="4" vector-effect="non-scaling-stroke"/>
  </g>
</svg>
""",
    },
    {
        "id": "25_fe_drop_shadow_and_colormatrix_p1",
        "rel": "structure/25_fe_drop_shadow_and_colormatrix_p1.svg",
        "group": "structure",
        "tier": "P1",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": ["filter", "feDropShadow", "feColorMatrix", "feMerge"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <filter id="ds" x="-20%" y="-20%" width="160%" height="160%" color-interpolation-filters="sRGB">
      <feDropShadow dx="4" dy="6" stdDeviation="3" flood-color="#0D47A1" flood-opacity="0.5"/>
    </filter>
    <filter id="gray" color-interpolation-filters="sRGB">
      <feColorMatrix type="saturate" values="0"/>
    </filter>
  </defs>
  <rect width="128" height="128" fill="#FAFAFA"/>
  <rect x="16" y="18" width="44" height="44" rx="10" fill="#1E88E5" filter="url(#ds)"/>
  <circle cx="92" cy="86" r="24" fill="#E53935" filter="url(#gray)"/>
</svg>
""",
    },
    # ---- Phase 2B / Phase 4: <image> and <pattern> ----
    {
        "id": "26_image_embed_and_aspect_p2",
        "rel": "paint/26_image_embed_and_aspect_p2.svg",
        "group": "paint",
        "tier": "P2",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": [
            "image",
            "data-uri-png",
            "data-uri-svg",
            "preserveAspectRatio",
            "meet",
            "slice",
            "none",
            "clipPath",
        ],
        "svg": f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <clipPath id="round-thumb"><rect x="68" y="68" width="52" height="52" rx="14"/></clipPath>
  </defs>
  <rect width="128" height="128" fill="#F1F5F9"/>
  <image x="8" y="8" width="52" height="36" href="{_QUAD_PNG_16}" preserveAspectRatio="xMidYMid meet" image-rendering="pixelated"/>
  <image x="68" y="8" width="52" height="36" href="{_QUAD_PNG_16}" preserveAspectRatio="none" image-rendering="pixelated"/>
  <image x="8" y="54" width="52" height="32" href="{_QUAD_PNG_16}" preserveAspectRatio="xMidYMid slice" image-rendering="pixelated"/>
  <image x="16" y="92" width="32" height="32" href="{_BADGE_SVG_URI}"/>
  <image x="68" y="68" width="52" height="52" href="{_PHOTO_PNG_32}" clip-path="url(#round-thumb)"/>
</svg>
""",
    },
    {
        "id": "27_pattern_vector_and_transform_p2",
        "rel": "paint/27_pattern_vector_and_transform_p2.svg",
        "group": "paint",
        "tier": "P2",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": [
            "pattern",
            "patternUnits",
            "patternTransform",
            "href-inheritance",
            "pattern-stroke",
        ],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <pattern id="base-dots" width="16" height="16" patternUnits="userSpaceOnUse">
      <rect width="16" height="16" fill="#E3F2FD"/>
      <circle cx="8" cy="8" r="3.5" fill="#1E88E5"/>
    </pattern>
    <pattern id="rot-dots" href="#base-dots" patternTransform="rotate(30)"/>
    <pattern id="stripes" width="8" height="8" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
      <rect width="4" height="8" fill="#E53935"/>
      <rect x="4" width="4" height="8" fill="#FFB300"/>
    </pattern>
  </defs>
  <rect x="8" y="8" width="52" height="112" rx="10" fill="url(#base-dots)"/>
  <rect x="68" y="8" width="52" height="68" rx="10" fill="url(#rot-dots)"/>
  <rect x="72" y="88" width="44" height="28" rx="6" fill="#FFFFFF" stroke="url(#stripes)" stroke-width="6"/>
</svg>
""",
    },
    {
        "id": "28_pattern_figma_image_fill_p2",
        "rel": "paint/28_pattern_figma_image_fill_p2.svg",
        "group": "paint",
        "tier": "P2",
        "width": 128,
        "height": 128,
        "expected": "pass",
        "features": [
            "pattern",
            "patternContentUnits",
            "image-in-pattern",
            "figma-image-fill",
            "use-image",
        ],
        "svg": f"""<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 128 128" width="128" height="128">
  <defs>
    <image id="photo0" width="32" height="32" xlink:href="{_PHOTO_PNG_32}"/>
    <image id="tile0" width="16" height="16" xlink:href="{_QUAD_PNG_16}" image-rendering="pixelated"/>
    <pattern id="figma-avatar" patternContentUnits="objectBoundingBox" width="1" height="1">
      <use xlink:href="#photo0" transform="scale(0.03125)"/>
    </pattern>
    <pattern id="tiled-img" width="24" height="24" patternUnits="userSpaceOnUse">
      <image x="4" y="4" width="16" height="16" href="{_QUAD_PNG_16}" image-rendering="pixelated"/>
      <circle cx="12" cy="12" r="4" fill="#FFFFFF" fill-opacity="0.75"/>
    </pattern>
  </defs>
  <rect width="128" height="128" fill="#0F172A"/>
  <rect x="8" y="8" width="56" height="112" rx="16" fill="url(#figma-avatar)"/>
  <rect x="72" y="8" width="48" height="112" rx="12" fill="url(#tiled-img)"/>
</svg>
""",
    },
    # ---- Errors & Security (P0) ----
    {
        "id": "23_malformed_xml",
        "rel": "errors/23_malformed_xml.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "error",
        "features": ["malformed-xml"],
        "svg": '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect x="0" y="0" width="32" height="32"</svg>\n',
    },
    {
        "id": "24_dtd_entity_blocked",
        "rel": "errors/24_dtd_entity_blocked.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "error",
        "features": ["dtd", "xxe-guard"],
        "svg": """<?xml version="1.0"?>
<!DOCTYPE svg [
  <!ENTITY lol "lolololol">
]>
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" fill="#000"/></svg>
""",
    },
    {
        "id": "25_use_cycle",
        "rel": "errors/25_use_cycle.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "diagnostic",
        "features": ["use-cycle"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <defs>
    <g id="a"><use href="#b"/></g>
    <g id="b"><use href="#a"/></g>
  </defs>
  <use href="#a"/>
</svg>
""",
    },
    {
        "id": "26_gradient_href_cycle",
        "rel": "errors/26_gradient_href_cycle.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "diagnostic",
        "features": ["gradient-cycle"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <defs>
    <linearGradient id="g1" href="#g2"/>
    <linearGradient id="g2" href="#g1"/>
  </defs>
  <rect width="64" height="64" fill="url(#g1)"/>
</svg>
""",
    },
    {
        "id": "27_script_and_external_blocked",
        "rel": "errors/27_script_and_external_blocked.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "diagnostic",
        "features": ["script-blocked", "event-blocked", "external-ref-blocked"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <script>alert(1)</script>
  <rect width="64" height="64" fill="#1E88E5" onclick="alert(2)"/>
  <image href="https://example.com/secret.png" width="32" height="32"/>
</svg>
""",
    },
    {
        "id": "28_invalid_numbers_and_dash",
        "rel": "errors/28_invalid_numbers_and_dash.svg",
        "group": "errors",
        "tier": "error",
        "width": 64,
        "height": 64,
        "expected": "diagnostic",
        "features": ["invalid-dash", "invalid-number"],
        "svg": """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <path d="M 8 32 H 56" stroke="#E53935" stroke-width="4" stroke-dasharray="-4 2"/>
  <rect x="abc" y="8" width="24" height="24" fill="#43A047"/>
</svg>
""",
    },
]


def _rsvg_version() -> str:
    out = subprocess.check_output(["rsvg-convert", "--version"], text=True).strip()
    return out


def _render_golden(svg_path: Path, png_path: Path, width: int, height: int) -> None:
    png_path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "rsvg-convert",
            "-w",
            str(width),
            "-h",
            str(height),
            str(svg_path),
            "-o",
            str(png_path),
        ],
        check=True,
    )


def main() -> int:
    FIXTURES_DIR.mkdir(parents=True, exist_ok=True)
    GOLDENS_DIR.mkdir(parents=True, exist_ok=True)

    entries = []
    for spec in FIXTURE_SPECS:
        svg_path = FIXTURES_DIR / spec["rel"]
        svg_path.parent.mkdir(parents=True, exist_ok=True)
        svg_bytes = spec["svg"].encode("utf-8")
        svg_path.write_bytes(svg_bytes)

        golden_rel = None
        if spec["expected"] == "pass":
            golden_path = GOLDENS_DIR / f"{spec['id']}.png"
            _render_golden(svg_path, golden_path, spec["width"], spec["height"])
            golden_rel = golden_path.relative_to(FASTSVG_BENCH).as_posix()

        entries.append(
            {
                "id": spec["id"],
                "path": svg_path.relative_to(ROOT).as_posix(),
                "group": spec["group"],
                "tier": spec["tier"],
                "license": "Apache-2.0 (authored for FastSVG)",
                "width": spec["width"],
                "height": spec["height"],
                "bytes": len(svg_bytes),
                "sha256": hashlib.sha256(svg_bytes).hexdigest(),
                "expected": spec["expected"],
                "features": spec["features"],
                "golden": golden_rel,
            }
        )

    # Also include doc/logo.svg as the P1 hero illustration fixture.
    logo_path = ROOT / "doc" / "logo.svg"
    if logo_path.exists():
        logo_bytes = logo_path.read_bytes()
        logo_golden = GOLDENS_DIR / "repo_logo.png"
        _render_golden(logo_path, logo_golden, 380, 360)
        entries.append(
            {
                "id": "repo_logo",
                "path": "doc/logo.svg",
                "group": "repo",
                "tier": "P1",
                "license": "Apache-2.0 (repository asset)",
                "width": 380,
                "height": 360,
                "bytes": len(logo_bytes),
                "sha256": hashlib.sha256(logo_bytes).hexdigest(),
                "expected": "pass",
                "features": [
                    "linearGradient",
                    "mask",
                    "clipPath",
                    "use",
                    "stroke-dashoffset-negative",
                    "filter",
                    "feGaussianBlur",
                    "feOffset",
                    "feComposite",
                    "feFlood",
                ],
                "golden": logo_golden.relative_to(FASTSVG_BENCH).as_posix(),
            }
        )

    manifest = {
        "schema_version": 1,
        "reference_renderer": _rsvg_version(),
        "fixture_count": len(entries),
        "fixtures": entries,
    }
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Generated {len(entries)} fixtures and goldens ({manifest['reference_renderer']}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
