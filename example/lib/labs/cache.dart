import 'dart:async';
import 'dart:math' as math;

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/sample_catalog.dart';

class CacheLab extends StatefulWidget {
  const CacheLab({super.key});
  @override
  State<CacheLab> createState() => _CacheLabState();
}

class _CacheLabState extends State<CacheLab> {
  final raster = FastLottieRasterCache(maximumBytes: 32 << 20);
  final pictures = FastLottiePictureCache();
  int count = 24, mode = 0;
  double resolution = .75, fps = 30;
  String sticker = '1f438';
  @override
  void dispose() {
    raster.dispose();
    pictures.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final render = switch (mode) {
      0 => FastLottieRenderMode.raster(
        cache: raster,
        resolutionScale: resolution,
        maximumFrameRate: fps,
      ),
      1 => FastLottieRenderMode.vector(pictureCache: pictures),
      _ => FastLottieRenderMode.poster(
        cache: raster,
        resolutionScale: resolution,
      ),
    };
    return Studio(
      stage: ColoredBox(
        color: sky,
        child: LoadSample(
          'assets/tgs/emoji_u$sticker.tgs',
          (comp) => LayoutBuilder(
            builder: (context, bounds) {
              final columns = math
                  .sqrt(count * bounds.maxWidth / bounds.maxHeight)
                  .ceil();
              final side = math.min(
                bounds.maxWidth / columns,
                bounds.maxHeight / (count / columns).ceil(),
              );
              return Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < count; i++)
                      SizedBox.square(
                        dimension: side - .1,
                        child: FastLottie(
                          composition: comp,
                          mode: render,
                          excludeFromSemantics: true,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      controls: [
        Options(
          const {'1f47b': 'Ghost', '1f438': 'Frog', '1f916': 'Robot'},
          sticker,
          (v) => setState(() => sticker = v),
        ),
        Options(
          const {24: '24', 64: '64', 144: '144'},
          count,
          (v) => setState(() => count = v),
        ),
        Options(
          const {0: 'Raster', 1: 'Vector', 2: 'Poster'},
          mode,
          (v) => setState(() => mode = v),
        ),
        if (mode != 1)
          Options(
            {.25: '¼ res', .5: '½ res', .75: '¾ res', 1.0: 'Full'},
            resolution,
            (v) => setState(() => resolution = v),
          ),
        if (mode == 0)
          Options(
            {12.0: '12 fps', 30.0: '30 fps', 60.0: '60 fps'},
            fps,
            (v) => setState(() => fps = v),
          ),
        const Divider(),
        StreamBuilder(
          stream: Stream.periodic(const Duration(milliseconds: 500), (i) => i),
          builder: (context, _) {
            final stats = mode == 1
                ? {
                    'Pictures': '${pictures.cachedFrames}',
                    'Hits': '${pictures.hits}',
                    'Misses': '${pictures.misses}',
                  }
                : {
                    'GPU': formatBytes(raster.gpuBytes),
                    'Entries': '${raster.entries}',
                    'Hits': '${raster.hits}',
                    'Misses': '${raster.misses}',
                  };
            return Wrap(
              alignment: WrapAlignment.spaceAround,
              spacing: 8,
              children: [
                for (final item in stats.entries)
                  Column(
                    children: [
                      Text(item.value, style: label),
                      Text(item.key, style: note),
                    ],
                  ),
              ],
            );
          },
        ),
        TextButton.icon(
          onPressed: () {
            if (mode == 1) {
              pictures.clear();
            } else {
              raster.clear();
            }
          },
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Clear cache'),
        ),
      ],
    );
  }
}
