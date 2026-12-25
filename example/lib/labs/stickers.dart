import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../gallery/ui.dart';
import '../models/sample_catalog.dart';
import 'player.dart';

class Stickers extends StatefulWidget {
  const Stickers({super.key, required this.saved});
  final Set<String> saved;
  @override
  State<Stickers> createState() => _StickersState();
}

class _StickersState extends State<Stickers> {
  final cache = FastLottieRasterCache(
    maximumBytes: 96 * 1024 * 1024,
    maximumCompressedMemoryBytes: 96 * 1024 * 1024,
    maximumPendingFrames: 256,
    maximumFrameRate: 24,
    resolutionScale: 1,
    allowUiVectorFallback: false,
  );
  final search = TextEditingController();
  Set<String> get saved => widget.saved;
  bool favorites = false, poster = false, large = false;
  @override
  void dispose() {
    cache.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = search.text.trim().toLowerCase();
    final items = sampleAnimations
        .where(
          (s) =>
              s.isTgs &&
              (!favorites || saved.contains(s.id)) &&
              s.title.toLowerCase().contains(query),
        )
        .toList();
    final mode = poster
        ? FastLottieRenderMode.poster(cache: cache)
        : FastLottieRenderMode.raster(cache: cache);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear',
                            onPressed: () => setState(search.clear),
                            icon: const Icon(Icons.close),
                          ),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: const OutlineInputBorder(
                      borderRadius: radius,
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Favorites',
                onPressed: () => setState(() => favorites = !favorites),
                icon: Icon(
                  favorites ? Icons.favorite : Icons.favorite_border_rounded,
                  color: favorites ? accent : ink,
                ),
              ),
              IconButton(
                tooltip: large ? 'Small tiles' : 'Large tiles',
                onPressed: () => setState(() => large = !large),
                icon: Icon(
                  large ? Icons.grid_on_rounded : Icons.grid_view_rounded,
                ),
              ),
              IconButton(
                tooltip: poster ? 'Animate' : 'Poster',
                onPressed: () => setState(() => poster = !poster),
                icon: Icon(
                  poster ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    favorites && saved.isEmpty
                        ? 'Hold a sticker to save'
                        : 'No matches',
                    style: note,
                  ),
                )
              : GridView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  // ignore: deprecated_member_use
                  cacheExtent: 120,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: large ? 205 : 116,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final s = items[i];
                    void save() => setState(() {
                      if (!saved.add(s.id)) saved.remove(s.id);
                    });
                    return GestureDetector(
                      key: ValueKey(s.id),
                      onLongPress: save,
                      onSecondaryTap: save,
                      child: Pressable(
                        description: s.title,
                        onTap: () => unawaited(
                          openLab(context, 'Timeline', PlayerLab(initial: s)),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FractionallySizedBox(
                                widthFactor: .73,
                                heightFactor: .73,
                                child: FastLottie.asset(
                                  s.assetPath,
                                  mode: mode,
                                  repaintBoundary: true,
                                  excludeFromSemantics: true,
                                  errorBuilder: failed,
                                ),
                              ),
                              if (saved.contains(s.id))
                                const Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Icon(
                                    Icons.favorite,
                                    color: accent,
                                    size: 16,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
