<p align="center">
  <img src="doc/logo.svg" alt="FastLottie logo" width="128" />
</p>

<h1 align="center">FastVector, FastLottie &amp; FastSVG</h1>

<p align="center">
  <strong>Modular 2D vector rendering, high-performance Lottie / dotLottie / TGS animation, and SVG rendering stack for Dart &amp; Flutter</strong>
</p>

<p align="center">
  <a href="#packages">Packages</a> ·
  <a href="doc/benchmarks.md">Benchmarks</a> ·
  <a href="doc/architecture.md">Architecture</a> ·
  <a href="doc/ROADMAP.md">Roadmap</a> ·
  <a href="#development">Development</a>
</p>

---

<p align="center">
  <a href="doc/assets/icons/heart.json"><img src="doc/assets/fl-ui-heart.gif" width="102" alt="Pulsing heart" /></a>
  <a href="doc/assets/icons/bell.json"><img src="doc/assets/fl-ui-bell.gif" width="102" alt="Swinging brass bell" /></a>
  <a href="doc/assets/icons/spark.json"><img src="doc/assets/fl-ui-spark.gif" width="102" alt="Lightning bolt" /></a>
  <a href="doc/assets/icons/compass.json"><img src="doc/assets/fl-ui-compass.gif" width="102" alt="Pocket compass" /></a>
</p>

## Overview

This monorepo contains three layered families of packages:

- **FastVector** — A pure-Dart 2D vector geometry and CPU software rasterization engine (with optional native C/FFI and WebAssembly SIMD kernels) plus Flutter `Canvas` / `ui.Image` bridges.
- **FastLottie** — A compile-once 2D Lottie (`.json`), dotLottie v1/v2 (`.lottie`), and Telegram sticker (`.tgs`) engine built on FastVector, paired with off-UI worker rasterization, live styling, and zero-PlatformView Flutter widgets.
- **FastSVG** — A dependency-free, compile-once SVG engine built on FastVector with Secure Static Mode, 90–120 FPS off-UI SIMD rasterization, zero-reparse CSS variables & runtime styling, and vector hit-testing.

For full API guides, code examples, and visual demonstrations, open the individual package READMEs below.

---

## Packages

![Workspace Architecture](doc/assets/workspace-architecture.svg)

| Package | Version | Platform | Summary & Documentation |
| :--- | :--- | :--- | :--- |
| [**`fastvector`**](packages/fastvector/README.md) | `0.2.2` | Pure Dart *(Native + Web)* | 2D vector canvas, portable command recorder, Bézier/boolean geometry, image/pattern shaders, and CPU rasterizer with C FFI & Wasm SIMD kernels. |
| [**`fastvector_flutter`**](packages/fastvector_flutter/README.md) | `0.2.2` | Flutter *(Native + Web)* | `FlutterVectorCanvas`, premultiplied BGRA8888 ↔ `ui.Image` pixel bridge, bounded image cache, and bundled Web Wasm SIMD loader. |
| [**`fastlottie_core`**](packages/fastlottie_core/README.md) | `2.2.0` | Pure Dart *(Native + Web)* | Headless Lottie / dotLottie / TGS decoder, scene compiler, live styling, software sessions, codecs, and worker pool. |
| [**`fastlottie`**](packages/fastlottie/README.md) | `2.2.0` | Flutter *(Native + Web)* | Flutter widgets, `FastLottieComposition`, `FastLottiePlayer`, render modes, live styling, and shared raster/picture caches. |
| [**`fastsvg_core`**](packages/fastsvg_core/README.md) | `0.2.0` | Pure Dart *(Native + Web)* | Dependency-free SVG XML/CSS parser, Secure Static Mode sandbox, immutable scene compiler, SVG morphing, runtime styling, and vector hit-testing. |
| [**`fastsvg`**](packages/fastsvg/README.md) | `0.2.0` | Flutter *(Native + Web)* | `FastSvg` widgets, `FastSvgMorph`, `FastSvgController`, shared off-UI SIMD raster cache, and direct vector rendering. |

- Interactive Flutter showcases: FastLottie gallery ([`example/`](example/README.md)) · FastSVG gallery ([`packages/fastsvg/example/`](packages/fastsvg/example/README.md))
- Head-to-head software & Flutter release benchmarks: **[`doc/benchmarks.md`](doc/benchmarks.md)** (FastLottie) · **[`doc/fastsvg.md`](doc/fastsvg.md#6-ma-trận-tương-thích-tính-năng--benchmark-image--pattern)** (FastSVG)

---

## Documentation

| Document | Topic |
| :--- | :--- |
| [Performance Benchmarks](doc/benchmarks.md) | Standardized comparisons vs `ThorVG 1.2`, `rlottie`, `tlottie`, `dotlottie-android`, `lottie-android`, and `lottie-ios` |
| [Architecture](doc/architecture.md) | End-to-end pipeline, worker sharding, Mini-Strips, and `.flcache` format |
| [User Guide](doc/user-guide.md) | Loading patterns, scroll/visibility tuning, live styling, error handling, and Web deploys |
| [Choosing a Rendering Mode](doc/choosing-a-mode.md) | Decision matrix for `.raster()`, `.poster()`, `.vector()`, `prepareRaster`, and direct `Canvas` |
| [Supported Features](doc/supported-features.md) · [Operator Matrix](doc/supported-ops.md) | Supported 2D Lottie / dotLottie / TGS subset & designer checklist |
| [Migrating from `package:lottie`](doc/migrating-from-lottie.md) | API mapping and behavioral differences for FastLottie |
| [Migrating from `package:flutter_svg`](doc/migrating-from-flutter-svg.md) | API mapping, runtime styling, and behavioral differences for FastSVG |
| [FastSVG Architecture & Benchmarks (Tiếng Việt)](doc/fastsvg.md) | SVG compatibility matrix, conformance gates, and macOS/Android benchmarks |
| [Roadmap (Tiếng Việt)](doc/ROADMAP.md) | Six-month roadmap for FastVector, FastLottie, and FastSVG |

---

## Development

Requires **Dart `^3.11.0`** (pure-Dart packages) and **Flutter `>=3.47.0`** (Flutter packages). This Dart Pub Workspace is managed with **Melos 8** (configured in [`pubspec.yaml`](pubspec.yaml)):

```sh
flutter pub get
dart run melos list --long
dart run melos run analyze
dart run melos run format:check
dart run melos run --no-select test
```

Release workflow (regeneration of checked-in Wasm & Web Worker assets is only needed when preparing a release):

```sh
dart run melos run release:assets
dart run melos run --no-select release:check
dart run melos version
dart run melos publish --dry-run
```

## License

Licensed under the [Apache License 2.0](LICENSE).
