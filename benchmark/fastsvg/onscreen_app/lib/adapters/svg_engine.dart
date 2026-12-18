import 'dart:async';

import 'package:fastsvg/fastsvg.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jovial_svg/jovial_svg.dart';

import '../bench_config.dart';

enum BenchEngine {
  fastsvgRaster('fastsvg_raster', 'FastSVG (raster/default)'),
  fastsvgVector('fastsvg_vector', 'FastSVG (vector)'),
  flutterSvg('flutter_svg', 'flutter_svg (SVG)'),
  flutterSvgVec('flutter_svg_vec', 'flutter_svg (.vec)'),
  flutterSvgColorFilter('flutter_svg_colorfilter', 'flutter_svg (ColorFilter)'),
  jovialSvg('jovial_svg', 'jovial_svg (SI)');

  const BenchEngine(this.id, this.label);
  final String id;
  final String label;

  static BenchEngine parse(String id) {
    for (final e in values) {
      if (e.id == id) return e;
    }
    throw ArgumentError('Unknown engine: $id');
  }
}

/// Zero-copy precompiled `.vec` loader returning a [SynchronousFuture] from
/// already-loaded binary bytes (eliminates filesystem I/O variance).
@immutable
final class PrecompiledVecBytesLoader extends BytesLoader {
  const PrecompiledVecBytesLoader(this.id, this.bytes);

  final String id;
  final Uint8List bytes;

  @override
  Future<ByteData> loadBytes(BuildContext? context) {
    return SynchronousFuture<ByteData>(ByteData.sublistView(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is PrecompiledVecBytesLoader && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'PrecompiledVecBytesLoader($id)';
}

/// Pre-parsed / pre-warmed assets for steady-state scenarios (S1–S5).
final class PreparedEngineAssets {
  PreparedEngineAssets({required this.engine, required this.entries});

  final BenchEngine engine;
  final List<SvgAssetEntry> entries;

  final Map<String, FastSvgScene> fastScenes = <String, FastSvgScene>{};
  final Map<String, ScalableImage> jovialImages = <String, ScalableImage>{};
  final Map<String, BytesLoader> fsvgLoaders = <String, BytesLoader>{};
  final List<PictureInfo> _pinnedPictures = <PictureInfo>[];

  Future<void> prepare() async {
    // Allow flutter_svg's ByteData cache to hold the full active scenario set.
    svg.cache.maximumSize = 256;
    switch (engine) {
      case BenchEngine.fastsvgRaster:
      case BenchEngine.fastsvgVector:
        for (final e in entries) {
          fastScenes[e.id] = FastSvgDocument.parse(e.svgText);
        }
      case BenchEngine.jovialSvg:
        for (final e in entries) {
          jovialImages[e.id] = ScalableImage.fromSvgString(
            e.svgText,
            warnF: (_) {},
          );
        }
      case BenchEngine.flutterSvg:
      case BenchEngine.flutterSvgColorFilter:
        for (final e in entries) {
          final loader = SvgStringLoader(e.svgText);
          fsvgLoaders[e.id] = loader;
          // Pre-compile into svg.cache & pre-decode once before warmup starts.
          final info = await vg.loadPicture(loader, null);
          _pinnedPictures.add(info);
        }
      case BenchEngine.flutterSvgVec:
        for (final e in entries) {
          final loader = PrecompiledVecBytesLoader(e.id, e.vecBytes);
          fsvgLoaders[e.id] = loader;
          final info = await vg.loadPicture(loader, null);
          _pinnedPictures.add(info);
        }
    }
  }

  void dispose() {
    for (final p in _pinnedPictures) {
      p.picture.dispose();
    }
    _pinnedPictures.clear();
  }

  Widget buildWidget(
    SvgAssetEntry entry, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Color? currentColor,
  }) {
    switch (engine) {
      case BenchEngine.fastsvgRaster:
        return FastSvg.scene(
          fastScenes[entry.id]!,
          width: width,
          height: height,
          fit: fit,
          currentColor: currentColor,
          renderMode: FastSvgRenderMode.raster,
        );
      case BenchEngine.fastsvgVector:
        return FastSvg.scene(
          fastScenes[entry.id]!,
          width: width,
          height: height,
          fit: fit,
          currentColor: currentColor,
          renderMode: FastSvgRenderMode.vector,
        );
      case BenchEngine.jovialSvg:
        final base = jovialImages[entry.id]!;
        final si = currentColor == null
            ? base
            : base.modifyCurrentColor(currentColor);
        return SizedBox(
          width: width,
          height: height,
          child: ScalableImageWidget(si: si, fit: fit),
        );
      case BenchEngine.flutterSvg:
        if (currentColor != null) {
          return SvgPicture(
            SvgStringLoader(
              entry.svgText,
              theme: SvgTheme(currentColor: currentColor),
            ),
            width: width,
            height: height,
            fit: fit,
          );
        }
        return SvgPicture(
          fsvgLoaders[entry.id]!,
          width: width,
          height: height,
          fit: fit,
        );
      case BenchEngine.flutterSvgVec:
        return SvgPicture(
          fsvgLoaders[entry.id]!,
          width: width,
          height: height,
          fit: fit,
          colorFilter: currentColor == null
              ? null
              : ColorFilter.mode(currentColor, BlendMode.srcIn),
        );
      case BenchEngine.flutterSvgColorFilter:
        return SvgPicture(
          fsvgLoaders[entry.id]!,
          width: width,
          height: height,
          fit: fit,
          colorFilter: currentColor == null
              ? null
              : ColorFilter.mode(currentColor, BlendMode.srcIn),
        );
    }
  }
}

/// Builds a cold-start widget (no pre-parsed cache) for S6 Cold Launch Storm.
class ColdSvgTile extends StatefulWidget {
  const ColdSvgTile({
    super.key,
    required this.engine,
    required this.entry,
    required this.onReady,
  });

  final BenchEngine engine;
  final SvgAssetEntry entry;
  final VoidCallback onReady;

  @override
  State<ColdSvgTile> createState() => _ColdSvgTileState();
}

class _ColdSvgTileState extends State<ColdSvgTile> {
  FastSvgScene? _fastScene;
  ScalableImage? _jovialSi;
  BytesLoader? _loader;
  bool _reported = false;

  void _markReady() {
    if (_reported) return;
    _reported = true;
    widget.onReady();
  }

  @override
  void initState() {
    super.initState();
    switch (widget.engine) {
      case BenchEngine.fastsvgRaster:
        _fastScene = FastSvgDocument.parse(widget.entry.svgText);
      case BenchEngine.fastsvgVector:
        _fastScene = FastSvgDocument.parse(widget.entry.svgText);
        _markReady();
      case BenchEngine.jovialSvg:
        _jovialSi = ScalableImage.fromSvgString(
          widget.entry.svgText,
          warnF: (_) {},
        );
        _markReady();
      case BenchEngine.flutterSvg:
      case BenchEngine.flutterSvgColorFilter:
        _loader = SvgStringLoader(widget.entry.svgText);
      case BenchEngine.flutterSvgVec:
        _loader = PrecompiledVecBytesLoader(
          widget.entry.id,
          widget.entry.vecBytes,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.engine) {
      case BenchEngine.fastsvgRaster:
        return FastSvg.scene(
          _fastScene!,
          fit: BoxFit.contain,
          renderMode: FastSvgRenderMode.raster,
          onReady: _markReady,
        );
      case BenchEngine.fastsvgVector:
        return FastSvg.scene(
          _fastScene!,
          fit: BoxFit.contain,
          renderMode: FastSvgRenderMode.vector,
        );
      case BenchEngine.jovialSvg:
        return ScalableImageWidget(si: _jovialSi!, fit: BoxFit.contain);
      case BenchEngine.flutterSvg:
      case BenchEngine.flutterSvgVec:
      case BenchEngine.flutterSvgColorFilter:
        return SvgPicture(
          _loader!,
          fit: BoxFit.contain,
          imageBuilder: (_, child) {
            _markReady();
            return child;
          },
          errorBuilder: (_, error, _) {
            debugPrint(
              'S6 error [${widget.engine.id}/${widget.entry.id}]: $error',
            );
            _markReady();
            return const SizedBox.shrink();
          },
        );
    }
  }
}
