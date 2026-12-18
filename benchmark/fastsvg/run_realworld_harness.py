#!/usr/bin/env python3
"""Real-world & Stress SVG Render Harness for FastSVG vs rsvg-convert,
flutter_svg (vector_graphics), and jovial_svg.

Runs three benchmark stages sequentially on an idle CPU:
  1. FastSVG Dart AOT + C11 SIMD CPU render on 6 complex stress SVGs + 8 real-world
     heavyweight SVGs + 100-icon production UI grid (and pixel-diffs against rsvg-convert).
  2. rsvg-convert CLI timing + golden generation for stress/real-world accuracy audit.
  3. Flutter GPU head-to-head harness (cold load, steady-state frame record+draw,
     rasterization via toImageSync, 100-icon grid frame, and 2,180-shape currentColor
     theme switch) vs flutter_svg 2.3.2 and jovial_svg 1.1.29.
"""

from __future__ import annotations

import json
import os
import shutil
import statistics
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
STRESS_DIR = ROOT / "benchmark/fastsvg/stress"
PUB_CACHE = Path(os.environ.get("PUB_CACHE") or (Path.home() / ".pub-cache"))
PUB_HOSTED = PUB_CACHE / "hosted/pub.dev"


def find_pub_pkg(prefix: str) -> Path | None:
    if not PUB_HOSTED.is_dir():
        return None
    matches = sorted(
        [p for p in PUB_HOSTED.iterdir() if p.name.startswith(prefix)],
        reverse=True,
    )
    return matches[0] if matches else None


def resolve_pub_asset(prefix: str, rel_path: str) -> Path | None:
    pkg = find_pub_pkg(prefix)
    if pkg is None:
        return None
    p = pkg / rel_path
    return p if p.exists() else None


def run_cmd(cmd: list[str], cwd: Path, check: bool = True) -> subprocess.CompletedProcess:
    proc = subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True)
    if check and proc.returncode != 0:
        sys.stderr.write(f"Command failed: {' '.join(cmd)}\n")
        sys.stderr.write(proc.stdout + "\n" + proc.stderr + "\n")
        raise SystemExit(proc.returncode)
    return proc


def read_raw_rgba(path: Path) -> tuple[int, int, bytes]:
    data = path.read_bytes()
    w, h = struct.unpack_from("<II", data, 0)
    return w, h, data[8:]


def render_rsvg_and_time(svg_path: Path, w: int, h: int, out_png: Path, runs: int = 5) -> float:
    # Preserve aspect ratio (-a) so rsvg-convert matches SVG preserveAspectRatio="xMidYMid meet".
    cmd = ["rsvg-convert", "-a", "-w", str(w), "-h", str(h), str(svg_path), "-o", str(out_png)]
    # Warmup
    run_cmd(cmd, ROOT)
    times = []
    for _ in range(runs):
        t0 = time.perf_counter()
        run_cmd(cmd, ROOT)
        times.append((time.perf_counter() - t0) * 1e6)
    return statistics.median(times)


def diff_raw_vs_png(raw_path: Path, png_path: Path) -> dict[str, float]:
    # Decode PNG via ffmpeg to raw rgba, centered on a transparent w×h canvas when
    # rsvg-convert -a outputs a tighter aspect-preserving bounding box.
    w, h, got = read_raw_rgba(raw_path)
    proc = subprocess.run(
        [
            "ffmpeg",
            "-v",
            "error",
            "-i",
            str(png_path),
            "-vf",
            f"pad={w}:{h}:(ow-iw)/2:(oh-ih)/2:color=0x00000000",
            "-f",
            "rawvideo",
            "-pix_fmt",
            "rgba",
            "-",
        ],
        capture_output=True,
    )
    if proc.returncode != 0 or len(proc.stdout) != w * h * 4:
        return {"error": -1.0}
    ref = proc.stdout
    total_abs = 0
    max_diff = 0
    diff_px = 0
    n = w * h
    for i in range(0, n * 4, 4):
        dr = abs(got[i] - ref[i])
        dg = abs(got[i + 1] - ref[i + 1])
        db = abs(got[i + 2] - ref[i + 2])
        da = abs(got[i + 3] - ref[i + 3])
        m = max(dr, dg, db, da)
        if m > 0:
            total_abs += dr + dg + db + da
            if m > max_diff:
                max_diff = m
            if m > 2:
                diff_px += 1
    return {
        "mean_channel_diff": round(total_abs / (n * 4), 3),
        "max_diff": max_diff,
        "diff_px_gt2_pct": round(diff_px * 100.0 / n, 2),
    }


def run_flutter_stress_bench(tmp: Path) -> dict:
    app_dir = tmp / "flutter_stress"
    (app_dir / "test").mkdir(parents=True)

    pubspec = f"""name: fastsvg_realworld_bench
environment:
  sdk: ^3.10.0
dependencies:
  flutter:
    sdk: flutter
  fastsvg:
    path: {ROOT / 'packages/fastsvg'}
  fastsvg_core:
    path: {ROOT / 'packages/fastsvg_core'}
  fastvector:
    path: {ROOT / 'packages/fastvector'}
  fastvector_flutter:
    path: {ROOT / 'packages/fastvector_flutter'}
  flutter_svg: ^2.3.2
  vector_graphics: ^1.1.0
  jovial_svg: ^1.1.29
dependency_overrides:
  fastsvg:
    path: {ROOT / 'packages/fastsvg'}
  fastsvg_core:
    path: {ROOT / 'packages/fastsvg_core'}
  fastvector:
    path: {ROOT / 'packages/fastvector'}
  fastvector_flutter:
    path: {ROOT / 'packages/fastvector_flutter'}
dev_dependencies:
  flutter_test:
    sdk: flutter
"""
    (app_dir / "pubspec.yaml").write_text(pubspec, encoding="utf-8")

    test_dart = rf"""import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:fastsvg/fastsvg.dart';
import 'package:fastsvg_core/fastsvg_core.dart';
import 'package:fastvector/fastvector.dart';
import 'package:fastvector_flutter/fastvector_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jovial_svg/jovial_svg.dart';

double _p50(List<int> us) {{
  us.sort();
  return us[us.length ~/ 2].toDouble();
}}

Map<String, Object> _bench(int warmup, int runs, void Function() fn) {{
  for (var i = 0; i < warmup; i++) fn();
  final times = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {{
    sw..reset()..start();
    fn();
    sw.stop();
    times.add(sw.elapsedMicroseconds);
  }}
  times.sort();
  return {{
    'min_us': times.first,
    'p50_us': _p50(times),
    'p95_us': times[((times.length - 1) * 0.95).round()].toDouble(),
  }};
}}

Future<Map<String, Object>> _benchAsync(int warmup, int runs, Future<void> Function() fn) async {{
  for (var i = 0; i < warmup; i++) await fn();
  final times = <int>[];
  final sw = Stopwatch();
  for (var i = 0; i < runs; i++) {{
    sw..reset()..start();
    await fn();
    sw.stop();
    times.add(sw.elapsedMicroseconds);
  }}
  times.sort();
  return {{
    'min_us': times.first,
    'p50_us': _p50(times),
    'p95_us': times[((times.length - 1) * 0.95).round()].toDouble(),
  }};
}}

void main() {{
  TestWidgetsFlutterBinding.ensureInitialized();

  test('real-world and stress flutter gpu benchmark', () async {{
    const root = '{ROOT}';
    const pubHosted = '{PUB_HOSTED}';
    String? findPkg(String prefix) {{
      final dir = Directory(pubHosted);
      if (!dir.existsSync()) return null;
      final matches = dir
          .listSync()
          .whereType<Directory>()
          .where((d) => d.path.split(Platform.pathSeparator).last.startsWith(prefix))
          .toList()
        ..sort((a, b) => b.path.compareTo(a.path));
      return matches.isEmpty ? null : matches.first.path;
    }}
    final fsvgPkg = findPkg('flutter_svg-');
    final mapPkg = findPkg('map_launcher-');
    final flagPkg = findPkg('country_flags-');
    final jovPkg = findPkg('jovial_svg-');
    final specs = <({{String id, String path, int w, int h}})>[
      (id: 'stress_dense_map_512', path: '$root/benchmark/fastsvg/stress/stress_dense_map_512.svg', w: 512, h: 512),
      (id: 'stress_glass_ui_filters_512', path: '$root/benchmark/fastsvg/stress/stress_glass_ui_filters_512.svg', w: 512, h: 512),
      (id: 'stress_particle_chart_512', path: '$root/benchmark/fastsvg/stress/stress_particle_chart_512.svg', w: 512, h: 512),
      (id: 'stress_nested_clips_masks_512', path: '$root/benchmark/fastsvg/stress/stress_nested_clips_masks_512.svg', w: 512, h: 512),
      (id: 'stress_hero_illustration_512', path: '$root/benchmark/fastsvg/stress/stress_hero_illustration_512.svg', w: 512, h: 512),
      (id: 'stress_patterns_and_images_512', path: '$root/benchmark/fastsvg/stress/stress_patterns_and_images_512.svg', w: 512, h: 512),
      if (fsvgPkg != null) (id: 'real_ghostscript_tiger', path: '$fsvgPkg/example/assets/wikimedia/Ghostscript_Tiger.svg', w: 512, h: 512),
      if (fsvgPkg != null) (id: 'real_firefox_logo', path: '$fsvgPkg/example/assets/wikimedia/Firefox_Logo_2017.svg', w: 512, h: 512),
      if (fsvgPkg != null) (id: 'real_blend_devil', path: '$fsvgPkg/example/assets/simple/blend_mode_devil.svg', w: 512, h: 512),
      if (mapPkg != null) (id: 'real_app_copilot', path: '$mapPkg/assets/icons/copilot.svg', w: 512, h: 512),
      if (jovPkg != null) (id: 'real_jovial_ornamental', path: '$jovPkg/demo/assets/svg/ornamental.svg', w: 512, h: 512),
    ].where((s) => File(s.path).existsSync()).toList();

    final caseOut = <String, Object>{{}};
    for (final s in specs) {{
      final src = File(s.path).readAsStringSync();
      final rect = Rect2D.fromLTWH(0, 0, s.w.toDouble(), s.h.toDouble());

      // 1. Cold parse + compile (+ decode embedded raster images for Flutter GPU)
      final imageCache = FlutterVectorImageCache();
      final pinnedHandles = <FlutterVectorImageHandle>[];
      final decodedImages = <int, VectorImage>{{}};
      late FastSvgScene fsScene;
      final fsLoad = await _benchAsync(1, 5, () async {{
        for (final h in pinnedHandles) {{
          h.unpin();
        }}
        pinnedHandles.clear();
        decodedImages.clear();
        imageCache.clear();
        fsScene = FastSvgDocument.parse(src);
        if (fsScene.hasRasterImages) {{
          for (var i = 0; i < fsScene.images.length; i++) {{
            final bytes = fsScene.images[i].encodedBytes;
            if (bytes == null) continue;
            final h = await imageCache.decodeGpu(bytes);
            if (h != null) {{
              h.pin();
              pinnedHandles.add(h);
              decodedImages[i] = h.vectorImage;
            }}
          }}
        }}
      }});
      final drawCtx = decodedImages.isEmpty
          ? const FastSvgDrawContext()
          : FastSvgDrawContext(resolvedImages: decodedImages);

      Map<String, Object>? fsvgLoad;
      PictureInfo? fsvgPic;
      try {{
        fsvgLoad = await _benchAsync(1, 5, () async {{
          svg.cache.clear();
          fsvgPic?.picture.dispose();
          fsvgPic = await vg.loadPicture(SvgStringLoader(src), null);
        }});
      }} catch (e) {{
        fsvgLoad = {{'error': e.toString()}};
      }}

      Map<String, Object>? jovLoad;
      ScalableImage? jovSi;
      try {{
        jovLoad = _bench(1, 5, () {{
          jovSi = ScalableImage.fromSvgString(src, warnF: (_) {{}});
        }});
      }} catch (e) {{
        jovLoad = {{'error': e.toString()}};
      }}

      // 2. Steady-state Flutter Canvas record (direct vector)
      final fsRecord = _bench(2, 15, () {{
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final vc = FlutterVectorCanvas(c, imageCache: imageCache);
        fsScene.draw(vc, viewport: rect, context: drawCtx);
        vc.dispose();
        rec.endRecording().dispose();
      }});

      // 3. Full Flutter frame: record + Skia rasterize to 512x512 GPU/Impeller image
      final fsFullFrame = _bench(1, 6, () {{
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        final vc = FlutterVectorCanvas(c, imageCache: imageCache);
        fsScene.draw(vc, viewport: rect, context: drawCtx);
        vc.dispose();
        final pic = rec.endRecording();
        final img = pic.toImageSync(s.w, s.h);
        img.dispose();
        pic.dispose();
      }});

      Map<String, Object>? fsvgFullFrame;
      if (fsvgPic != null) {{
        final p = fsvgPic!;
        fsvgFullFrame = _bench(1, 6, () {{
          final rec = ui.PictureRecorder();
          final c = Canvas(rec);
          final sx = s.w / (p.size.width > 0 ? p.size.width : s.w);
          final sy = s.h / (p.size.height > 0 ? p.size.height : s.h);
          c.scale(sx, sy);
          c.drawPicture(p.picture);
          final pic = rec.endRecording();
          final img = pic.toImageSync(s.w, s.h);
          img.dispose();
          pic.dispose();
        }});
      }}

      Map<String, Object>? jovRecord;
      Map<String, Object>? jovFullFrame;
      if (jovSi != null) {{
        final si = jovSi!;
        jovRecord = _bench(2, 15, () {{
          final rec = ui.PictureRecorder();
          final c = Canvas(rec);
          si.paint(c);
          rec.endRecording().dispose();
        }});
        jovFullFrame = _bench(1, 6, () {{
          final rec = ui.PictureRecorder();
          final c = Canvas(rec);
          final vp = si.viewport;
          if (vp.width > 0 && vp.height > 0) {{
            c.scale(s.w / vp.width, s.h / vp.height);
          }}
          si.paint(c);
          final pic = rec.endRecording();
          final img = pic.toImageSync(s.w, s.h);
          img.dispose();
          pic.dispose();
        }});
      }}

      fsvgPic?.picture.dispose();
      for (final h in pinnedHandles) {{
        h.unpin();
      }}
      imageCache.clear();
      caseOut[s.id] = {{
        'source_bytes': src.length,
        'load': {{
          'fastsvg': fsLoad,
          'flutter_svg': fsvgLoad,
          'jovial_svg': jovLoad,
        }},
        'record_only': {{
          'fastsvg': fsRecord,
          if (jovRecord != null) 'jovial_svg': jovRecord,
        }},
        'full_frame_record_and_raster': {{
          'fastsvg': fsFullFrame,
          if (fsvgFullFrame != null) 'flutter_svg_cached_pic': fsvgFullFrame,
          if (jovFullFrame != null) 'jovial_svg': jovFullFrame,
        }},
      }};
    }}

    // Stress dynamic theme switch (currentColor) on 2,180-shape particle chart
    final chartSrc = File('$root/benchmark/fastsvg/stress/stress_particle_chart_512.svg').readAsStringSync();
    final chartFs = FastSvgDocument.parse(chartSrc);
    final chartJov = ScalableImage.fromSvgString(chartSrc, warnF: (_) {{}});
    final themeColors = [const Color32(0xFF2563EB), const Color32(0xFFDC2626), const Color32(0xFF059669), const Color32(0xFF7C3AED)];
    final flutterColors = [const Color(0xFF2563EB), const Color(0xFFDC2626), const Color(0xFF059669), const Color(0xFF7C3AED)];
    final fsThemeSwitch = _bench(2, 12, () {{
      for (var i = 0; i < 4; i++) {{
        final rec = ui.PictureRecorder();
        final vc = FlutterVectorCanvas(Canvas(rec));
        chartFs.draw(vc, viewport: const Rect2D.fromLTWH(0, 0, 512, 512), context: FastSvgDrawContext(currentColor: themeColors[i]));
        rec.endRecording().dispose();
      }}
    }});
    final jovThemeSwitch = _bench(2, 12, () {{
      for (var i = 0; i < 4; i++) {{
        final mod = chartJov.modifyCurrentColor(flutterColors[i]);
        final rec = ui.PictureRecorder();
        mod.paint(Canvas(rec));
        rec.endRecording().dispose();
      }}
    }});
    final fsvgThemeSwitch = await _benchAsync(1, 5, () async {{
      for (var i = 0; i < 4; i++) {{
        svg.cache.clear();
        final p = await vg.loadPicture(
          SvgStringLoader(chartSrc, theme: SvgTheme(currentColor: flutterColors[i])),
          null,
        );
        final rec = ui.PictureRecorder();
        Canvas(rec).drawPicture(p.picture);
        rec.endRecording().dispose();
        p.picture.dispose();
      }}
    }});

    // 100-icon real-world UI grid drawn onto a single 512x512 frame (10x10 @ 48px)
    final iconSources = <String>[];
    if (flagPkg != null) {{
      final flagDir = Directory('$flagPkg/res/svg');
      if (flagDir.existsSync()) {{
        final files = flagDir.listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        for (final f in files) {{
          if (iconSources.length >= 75) break;
          final txt = f.readAsStringSync();
          if (!txt.contains('<!DOCTYPE') && !txt.contains('<!ENTITY')) iconSources.add(txt);
        }}
      }}
    }}
    if (mapPkg != null) {{
      final mapDir = Directory('$mapPkg/assets/icons');
      if (mapDir.existsSync()) {{
        final files = mapDir.listSync().whereType<File>().where((f) => f.path.endsWith('.svg')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        for (final f in files) {{
          if (iconSources.length >= 100) break;
          final txt = f.readAsStringSync();
          if (!txt.contains('<!DOCTYPE') && !txt.contains('<!ENTITY')) iconSources.add(txt);
        }}
      }}
    }}

    final fsIcons = [for (final s in iconSources) FastSvgDocument.parse(s)];
    final jovIcons = <ScalableImage>[];
    for (final s in iconSources) {{
      try {{
        jovIcons.add(ScalableImage.fromSvgString(s, warnF: (_) {{}}));
      }} catch (_) {{}}
    }}
    final fsvgIcons = <PictureInfo>[];
    for (final s in iconSources) {{
      try {{
        fsvgIcons.add(await vg.loadPicture(SvgStringLoader(s), null));
      }} catch (_) {{}}
    }}

    final fsGrid100 = _bench(2, 10, () {{
      final rec = ui.PictureRecorder();
      final vc = FlutterVectorCanvas(Canvas(rec));
      for (var i = 0; i < fsIcons.length; i++) {{
        final x = (i % 10) * 50.0;
        final y = (i ~/ 10) * 50.0;
        fsIcons[i].draw(vc, viewport: Rect2D.fromLTWH(x, y, 48, 48));
      }}
      rec.endRecording().dispose();
    }});
    final jovGrid100 = _bench(2, 10, () {{
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (var i = 0; i < jovIcons.length; i++) {{
        final x = (i % 10) * 50.0;
        final y = (i ~/ 10) * 50.0;
        c.save();
        c.translate(x, y);
        final vp = jovIcons[i].viewport;
        if (vp.width > 0 && vp.height > 0) c.scale(48 / vp.width, 48 / vp.height);
        jovIcons[i].paint(c);
        c.restore();
      }}
      rec.endRecording().dispose();
    }});
    final fsvgGrid100 = _bench(2, 10, () {{
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (var i = 0; i < fsvgIcons.length; i++) {{
        final x = (i % 10) * 50.0;
        final y = (i ~/ 10) * 50.0;
        c.save();
        c.translate(x, y);
        final sz = fsvgIcons[i].size;
        if (sz.width > 0 && sz.height > 0) c.scale(48 / sz.width, 48 / sz.height);
        c.drawPicture(fsvgIcons[i].picture);
        c.restore();
      }}
      rec.endRecording().dispose();
    }});
    for (final p in fsvgIcons) {{
      p.picture.dispose();
    }}

    final out = {{
      'cases': caseOut,
      'stress_particle_chart_theme_switch_4x': {{
        'fastsvg': fsThemeSwitch,
        'jovial_svg': jovThemeSwitch,
        'flutter_svg': fsvgThemeSwitch,
      }},
      'real_world_100_icon_grid_record': {{
        'icon_counts': {{
          'fastsvg': fsIcons.length,
          'jovial_svg': jovIcons.length,
          'flutter_svg': fsvgIcons.length,
        }},
        'fastsvg': fsGrid100,
        'jovial_svg': jovGrid100,
        'flutter_svg_cached_pic': fsvgGrid100,
      }},
    }};
    File('{tmp / "flutter_stress_out.json"}').writeAsStringSync(jsonEncode(out));
  }});
}}
"""
    (app_dir / "test/bench_test.dart").write_text(test_dart, encoding="utf-8")
    run_cmd(["flutter", "pub", "get", "--offline"], app_dir)
    run_cmd(["flutter", "test", "--no-pub", "test/bench_test.dart"], app_dir)
    return json.loads((tmp / "flutter_stress_out.json").read_text(encoding="utf-8"))


def main() -> None:
    tmp = Path(tempfile.mkdtemp(prefix="fastsvg_realworld_"))
    raw_dir = tmp / "raw"
    rsvg_dir = tmp / "rsvg"
    rsvg_dir.mkdir(parents=True)
    try:
        # 1. Build & run FastSVG AOT real-world + stress benchmark
        aot_out = ROOT / "build/bench/fastsvg_realworld_aot"
        run_cmd(
            [
                "dart",
                "build",
                "cli",
                "--target=benchmark/fastsvg/bench_realworld_aot.dart",
                "-o",
                str(aot_out),
            ],
            ROOT,
        )
        aot_proc = run_cmd(
            [
                str(aot_out / "bundle/bin/bench_realworld_aot"),
                "--dump-raw",
                str(raw_dir),
            ],
            ROOT,
        )
        aot_data = json.loads(aot_proc.stdout)

        # 2. rsvg-convert CLI timing + pixel parity check on stress + key real-world SVGs
        rsvg_targets = [
            ("stress_dense_map_512", STRESS_DIR / "stress_dense_map_512.svg", 512, 512),
            ("stress_glass_ui_filters_512", STRESS_DIR / "stress_glass_ui_filters_512.svg", 512, 512),
            ("stress_particle_chart_512", STRESS_DIR / "stress_particle_chart_512.svg", 512, 512),
            ("stress_nested_clips_masks_512", STRESS_DIR / "stress_nested_clips_masks_512.svg", 512, 512),
            ("stress_hero_illustration_512", STRESS_DIR / "stress_hero_illustration_512.svg", 512, 512),
            ("stress_patterns_and_images_512", STRESS_DIR / "stress_patterns_and_images_512.svg", 512, 512),
            ("real_ghostscript_tiger", resolve_pub_asset("flutter_svg-", "example/assets/wikimedia/Ghostscript_Tiger.svg"), 512, 512),
            ("real_firefox_logo", resolve_pub_asset("flutter_svg-", "example/assets/wikimedia/Firefox_Logo_2017.svg"), 512, 512),
            ("real_blend_devil", resolve_pub_asset("flutter_svg-", "example/assets/simple/blend_mode_devil.svg"), 512, 512),
            ("real_app_copilot", resolve_pub_asset("map_launcher-", "assets/icons/copilot.svg"), 512, 512),
            # rs.svg has viewBox="0 0 640 480" (4:3) -> 512x384 preserves aspect ratio.
            ("real_flag_serbia", resolve_pub_asset("country_flags-", "res/svg/rs.svg"), 512, 384),
            ("real_jovial_ornamental", resolve_pub_asset("jovial_svg-", "demo/assets/svg/ornamental.svg"), 512, 512),
            ("real_jovial_mask2", resolve_pub_asset("jovial_svg-", "demo/assets/svg/mask2.svg"), 512, 512),
            ("real_jovial_swiss_xvii", resolve_pub_asset("jovial_svg-", "demo/assets/svg/swiss-xvii.svg"), 512, 512),
        ]
        rsvg_results = {}
        for cid, svg_path, w, h in rsvg_targets:
            if svg_path is None or not svg_path.exists():
                continue
            png_path = rsvg_dir / f"{cid}.png"
            t_us = render_rsvg_and_time(svg_path, w, h, png_path, runs=3)
            raw_path = raw_dir / f"{cid}.raw"
            diff = diff_raw_vs_png(raw_path, png_path) if raw_path.exists() else {}
            rsvg_results[cid] = {
                "rsvg_cli_p50_us": round(t_us, 1),
                "fastsvg_vs_rsvg_diff": diff,
            }

        # 3. Flutter GPU real-world + stress head-to-head
        flutter_data = run_flutter_stress_bench(tmp)

        combined = {
            "aot_cpu": aot_data,
            "rsvg_and_accuracy": rsvg_results,
            "flutter_gpu": flutter_data,
        }
        print(json.dumps(combined, indent=2))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
