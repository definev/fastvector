import 'package:fastsvg/fastsvg.dart';
import 'package:material_ui/material_ui.dart';

import 'data/prints.dart';
import 'data/symbols.dart';
import 'demos/archive.dart';
import 'demos/editor.dart';
import 'demos/experiments.dart';
import 'demos/icons.dart';
import 'demos/landscape.dart';
import 'demos/morph.dart';
import 'demos/postcard.dart';
import 'demos/wave.dart';
import 'gallery/ui.dart';
import 'services/remote_svg_service.dart';

void main() => runApp(const FastSvgShowcaseApp());

class FastSvgShowcaseApp extends StatefulWidget {
  const FastSvgShowcaseApp({super.key, this.remoteRepository});
  final RemoteSvgRepository? remoteRepository;
  @override
  State<FastSvgShowcaseApp> createState() => _FastSvgShowcaseAppState();
}

class _FastSvgShowcaseAppState extends State<FastSvgShowcaseApp> {
  late final repo = widget.remoteRepository ?? RemoteSvgRepository();
  bool dark = false;
  @override
  void dispose() {
    if (widget.remoteRepository == null) repo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'FastSVG',
    theme: ThemeData(
      fontFamily: 'Outfit',
      scaffoldBackgroundColor: dark ? ink : paper,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: orange,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: dark ? butter : const Color(0xffbc3818),
      ),
    ),
    home: _Gallery(repo, () => setState(() => dark = !dark)),
  );
}

class _Gallery extends StatefulWidget {
  const _Gallery(this.repo, this.toggle);
  final RemoteSvgRepository repo;
  final VoidCallback toggle;
  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int tab = 0;
  static const names = ['Gallery', 'Icons', 'Archive', 'Playground'];
  static const icons = [
    Icons.dashboard_outlined,
    Icons.interests_outlined,
    Icons.collections_outlined,
    Icons.code_rounded,
  ];
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 690;
    return Scaffold(
      bottomNavigationBar: !mobile
          ? null
          : NavigationBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              height: 64,
              indicatorColor: orange.withValues(alpha: .2),
              selectedIndex: tab,
              onDestinationSelected: select,
              destinations: [
                for (int i = 0; i < names.length; i++)
                  NavigationDestination(icon: Icon(icons[i]), label: names[i]),
              ],
            ),
      body: SafeArea(
        child: Column(
          children: [
            Frame(
              SizedBox(
                height: mobile ? 64 : 84,
                child: Row(
                  children: [
                    const FastSvg.string(
                      logo,
                      width: 32,
                      height: 32,
                      renderMode: vector,
                    ),
                    const SizedBox(width: 9),
                    Text('FastSVG', style: heavy.copyWith(fontSize: 25)),
                    Expanded(
                      child: mobile
                          ? const SizedBox()
                          : Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Choices(names, tab, select),
                              ),
                            ),
                    ),
                    IconButton(
                      tooltip: context.dark ? 'Light mode' : 'Dark mode',
                      icon: Icon(
                        context.dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                      onPressed: widget.toggle,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: tab,
                children: [
                  TickerMode(enabled: tab == 0, child: const _Exhibits()),
                  if (_visited.contains(1))
                    IconWall(widget.repo)
                  else
                    const SizedBox(),
                  if (_visited.contains(2))
                    const Archive()
                  else
                    const SizedBox(),
                  if (_visited.contains(3))
                    Editor(repository: widget.repo)
                  else
                    const SizedBox(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  final _visited = <int>{};
  void select(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      tab = index;
      _visited.add(index);
    });
  }
}

class _Exhibits extends StatelessWidget {
  const _Exhibits();
  static final cards =
      <({String title, Color color, Widget picture, Widget page})>[
        (
          title: 'SVG morph',
          color: midnight,
          picture: const MorphCardPreview(),
          page: const MorphDemo(),
        ),
        (
          title: 'Tap to paint',
          color: lilac,
          picture: FastSvg.string(flower, renderMode: vector),
          page: const ColorBook(),
        ),
        (
          title: 'Filters',
          color: midnight,
          picture: FastSvg.string(Experiment.silk.sample(), renderMode: vector),
          page: const Effects(Experiment.silk),
        ),
        (
          title: 'Raster vs vector',
          color: butter,
          picture: Transform.scale(
            scale: 1.34,
            child: FastSvg.asset(
              pathFor('Tiger'),
              renderMode: vector,
              placeholderBuilder: (_) => const SizedBox.shrink(),
            ),
          ),
          page: const Compare('Tiger'),
        ),
        (
          title: 'Patterns',
          color: const Color(0xffffbabb),
          picture: FittedBox(
            fit: BoxFit.cover,
            child: FastSvg.string(
              Experiment.print.sample(),
              renderMode: vector,
              width: 360,
              height: 300,
            ),
          ),
          page: const Effects(Experiment.print),
        ),
        (
          title: 'Palettes',
          color: mint,
          picture: const _IconPrint(),
          page: IconStudio('Palettes', semanticIcons[9].svg),
        ),
        for (final demo in [Experiment.orbits, Experiment.lines])
          (
            title: demo.title,
            color: demo.background,
            picture: FastSvg.string(demo.sample(), renderMode: vector),
            page: Effects(demo),
          ),
        (
          title: 'Image fills',
          color: const Color(0xffffa29e),
          picture: FastSvg.string(stamp(), renderMode: vector),
          page: const Postcard(),
        ),
        (
          title: 'Icon wave',
          color: midnight,
          picture: const _IconPrint(wave: true),
          page: const Wave(),
        ),
      ];
  @override
  Widget build(BuildContext context) => Frame(
    LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth < 600 ? 2 : 3;
        final gap = c.maxWidth < 600 ? 12.0 : 20.0;
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: (c.maxWidth * .31).clamp(222, 385),
                child: const Landscape(compact: true),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: gap * 1.45, bottom: gap * .85),
                child: const Text('Experiments', style: heavy),
              ),
            ),
            SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: gap,
                mainAxisSpacing: gap,
                mainAxisExtent:
                    (c.maxWidth - gap * (cols - 1)) /
                        cols *
                        (cols == 2 ? .88 : .66) +
                    42,
              ),
              itemCount: cards.length,
              itemBuilder: (context, i) {
                final card = cards[i];
                return ArtButton(
                  name: card.title,
                  onTap: () => push(context, card.page),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: ColoredBox(
                            color: card.color,
                            child: SizedBox.expand(child: card.picture),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 42,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: label.copyWith(
                                  fontSize: cols == 2 ? 15 : 18,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_outward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        );
      },
    ),
  );
}

class _IconPrint extends StatelessWidget {
  const _IconPrint({this.wave = false});
  final bool wave;
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -.18,
    child: Transform.scale(
      scale: 1.34,
      child: Column(
        children: [
          for (int y = 0; y < 4; y++)
            Expanded(
              child: Row(
                children: [
                  for (int x = 0; x < 6; x++)
                    Expanded(
                      child: FractionallySizedBox(
                        heightFactor: .68,
                        widthFactor: .68,
                        child: FastSvg.string(
                          semanticIcons[y * 6 + x].svg,
                          currentColor: wave
                              ? [butter, lilac, mint, orange][(x + y) % 4]
                              : const Color(0xff145949),
                          renderMode: vector,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
