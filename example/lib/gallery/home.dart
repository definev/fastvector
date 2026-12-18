import 'dart:async';

import 'package:fastlottie/fastlottie.dart';
import 'package:material_ui/material_ui.dart';

import '../labs/cache.dart';
import '../labs/operators.dart';
import '../labs/player.dart';
import '../labs/remix.dart';
import '../labs/scope.dart';
import '../labs/source.dart';
import '../labs/trail.dart';
import '../tabs/dotlottie_tab.dart';
import 'groove.dart';
import 'reef.dart';
import 'ui.dart';

class Home extends StatelessWidget {
  const Home({super.key, required this.labs, required this.select});
  final bool labs;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) {
    void open(String title, Widget page) =>
        unawaited(openLab(context, title, page));
    final cards = [
      if (!labs) ...[
        _Cover('Stickers', yellow, () => select(1), const _Stickers()),
        _Cover('Motion icons', lilac, () => select(2), const _Icons()),
      ] else
        _Cover(
          'Funky Chick',
          bubblegum,
          () => open('Funky Chick', const Remix()),
          const _Dancer(),
          api: 'LottieTarget · withStyle',
        ),
      _Cover(
        'dotLottie',
        const Color(0xff126aaa),
        () => open('dotLottie', const DotLottieTab()),
        CustomPaint(
          painter: const Reef(),
          child: Align(
            alignment: const Alignment(0, -.35),
            child: FractionallySizedBox(
              widthFactor: .74,
              heightFactor: .70,
              child: FastLottie.asset(
                DotLottieTab.asset,
                mode: vector,
                excludeFromSemantics: true,
                repaintBoundary: true,
              ),
            ),
          ),
        ),
        fullBleed: true,
        api: 'DotLottieManifest',
        dark: true,
      ),
      _Cover(
        'Timeline',
        const Color(0xfffce5c5),
        () => open('Timeline', const PlayerLab()),
        const _Film(),
        dark: true,
        fullBleed: true,
        api: 'FastLottiePlayer · FastLottieView',
      ),
      _Cover(
        'Shape mixer',
        flowerPaper,
        () => open('Shape mixer', const Operators()),
        const _Flower(),
        api: 'Round · Trim · Merge · Repeater',
      ),
      _Cover(
        'Layers',
        pond,
        () => open('Layers', const Operators(composite: true)),
        const PondArt(),
        api: 'Blend · Mask · Matte',
      ),
      _Cover(
        'Canvas trail',
        const Color(0xff383085),
        () => open('Canvas trail', const TrailLab()),
        const _Art('tgs/emoji_u1f680.tgs', fraction: .84),
        api: 'FastLottiePlayer.draw',
        dark: true,
      ),
      _Cover(
        'Shared cache',
        sky,
        () => open('Shared cache', const CacheLab()),
        const _Tiles(),
        api: 'RasterCache · PictureCache',
      ),
      _Cover(
        'Playback scope',
        const Color(0xffffcfe2),
        () => open('Playback scope', const ScopeLab()),
        const _Art('illustrations/dog.json', fraction: .88),
        api: 'FastLottiePlaybackScope',
      ),
      _Cover(
        'Source lab',
        const Color(0xffe3e6fd),
        () => open('Source lab', const SourceLab()),
        const _Art('illustrations/me_at_office.json'),
        api: 'FastLottieOptions · loadNetwork',
      ),
    ];
    if (labs) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final card = cards[i];
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Pressable(
                onTap: card.open,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: line),
                    borderRadius: radius,
                  ),
                  child: Row(
                    spacing: 14,
                    children: [
                      Container(
                        width: 84,
                        height: 78,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: card.color,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: card.art,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              card.title,
                              style: heading.copyWith(fontSize: 20),
                            ),
                            Text(card.api, style: note),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    return LayoutBuilder(
      builder: (context, bounds) {
        final mobile = bounds.maxWidth < 680;
        final columns = mobile ? 2 : 3;
        final gap = mobile ? 12.0 : 18.0;
        final height = mobile
            ? (bounds.maxWidth * .51).clamp(166.0, 260.0)
            : (bounds.maxWidth * .24).clamp(202.0, 294.0);
        return CustomScrollView(
          key: PageStorageKey(labs),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                mobile ? 16 : 28,
                0,
                mobile ? 16 : 28,
                gap,
              ),
              sliver: SliverToBoxAdapter(
                child: SizedBox(
                  height: mobile ? 252 : height * 1.19,
                  child: Row(
                    spacing: gap,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _Feature(
                          () => open('Funky Chick', const Remix()),
                        ),
                      ),
                      if (!mobile) Expanded(child: cards.first),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                mobile ? 16 : 28,
                0,
                mobile ? 16 : 28,
                28,
              ),
              sliver: SliverGrid.count(
                crossAxisCount: columns,
                mainAxisSpacing: gap,
                crossAxisSpacing: gap,
                childAspectRatio:
                    (bounds.maxWidth -
                        (mobile ? 32 : 56) -
                        gap * (columns - 1)) /
                    columns /
                    height,
                children: cards.skip(mobile ? 0 : 1).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.onTap);
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: radius,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final small = bounds.maxWidth < 530;
          final inset = small ? 20.0 : 32.0;
          return Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: Groove(poster: true)),
              Align(
                alignment: const Alignment(.89, 0),
                child: FractionallySizedBox(
                  widthFactor: small ? .56 : .54,
                  heightFactor: .96,
                  child: const _Dancer(),
                ),
              ),
              Positioned(
                left: inset,
                top: inset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.tune_rounded, color: ink, size: 17),
                        SizedBox(width: 6),
                        Text(
                          'LIVE STYLE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: ink,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Funky\nChick',
                      textScaler: TextScaler.noScaling,
                      style: heading.copyWith(
                        color: ink,
                        fontSize: (bounds.maxWidth * .125).clamp(
                          36,
                          bounds.maxHeight * .218,
                        ),
                        height: 1.02,
                        letterSpacing: -2,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: inset,
                left: inset,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(borderRadius: radius, color: ink),
                  child: Row(
                    children: [
                      Text('Remix', style: label.copyWith(color: Colors.white)),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.arrow_outward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Dancer extends StatelessWidget {
  const _Dancer();
  @override
  Widget build(BuildContext context) => FastLottie.asset(
    chickenPath,
    mode: vector,
    repaintBoundary: true,
    excludeFromSemantics: true,
    errorBuilder: failed,
  );
}

class _Cover extends StatelessWidget {
  const _Cover(
    this.title,
    this.color,
    this.open,
    this.art, {
    this.dark = false,
    this.fullBleed = false,
    this.api = '',
  });
  final String title, api;
  final Color color;
  final VoidCallback open;
  final Widget art;
  final bool dark, fullBleed;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: open,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: radius, color: color),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final small = bounds.maxWidth < 240;
          final fg = dark ? Colors.white : ink;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (fullBleed) art,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: fullBleed ? const SizedBox() : art),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      small ? 13 : 20,
                      2,
                      small ? 12 : 18,
                      small ? 14 : 18,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              child: Text(
                                title,
                                style: heading.copyWith(
                                  color: fg,
                                  fontSize: small ? 18 : 23,
                                  letterSpacing: -.65,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          color: fg,
                          size: small ? 18 : 23,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Art extends StatelessWidget {
  const _Art(this.path, {this.fraction = 1});
  final String path;
  final double fraction;
  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    heightFactor: fraction,
    child: FastLottie.asset(
      'assets/$path',
      mode: vector,
      repaintBoundary: true,
      excludeFromSemantics: true,
    ),
  );
}

class _Stickers extends StatelessWidget {
  const _Stickers();
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (final (id, x, y, size, angle) in [
        ('1f525', -.84, -.62, .36, -.18),
        ('1f496', .79, -.74, .36, .19),
        ('1f98a', -.76, .88, .4, -.23),
        ('1f389', .8, .85, .38, .1),
        ('1f929', 0.0, 0.0, .55, .1),
      ])
        Align(
          alignment: Alignment(x, y),
          child: FractionallySizedBox(
            widthFactor: size,
            heightFactor: size,
            child: Transform.rotate(
              angle: angle,
              child: _Art('tgs/emoji_u$id.tgs'),
            ),
          ),
        ),
    ],
  );
}

class _Icons extends StatelessWidget {
  const _Icons();
  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      child: SizedBox(
        width: 340,
        height: 200,
        child: Stack(
          children: [
            for (final (id, x, y, rotation, paper, ink) in [
              ('camera', 20.0, 78.0, -.24, 0xffecf2ff, 0xff365ae6),
              ('crown', 207.0, 76.0, .22, 0xffffefb5, 0xffd9670a),
              ('heart', 112.0, 22.0, .03, 0xffffe6ee, 0xffe8225a),
            ])
              Positioned(
                left: x,
                top: y,
                child: Transform.rotate(
                  angle: rotation,
                  child: Container(
                    width: 116,
                    height: 116,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Color(paper),
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Color(ink).withValues(alpha: .27),
                          offset: const Offset(0, 7),
                        ),
                        const BoxShadow(
                          color: Color(0x18182152),
                          blurRadius: 16,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: FastLottie.asset(
                      'assets/motion/ui-$id.json.gz',
                      mode: vector,
                      style: FastLottieStyle(
                        values: [
                          LottieTarget.slot('color.primary').color(Color(ink)),
                        ],
                      ),
                      repaintBoundary: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Film extends StatelessWidget {
  const _Film();
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const DecoratedBox(decoration: fieldBackdrop),
      Transform.scale(
        scale: 1.26,
        child: FastLottie.asset(
          'assets/illustrations/tractor.json',
          mode: vector,
          fit: BoxFit.cover,
          repaintBoundary: true,
          excludeFromSemantics: true,
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.transparent, Color(0x99291710)],
            stops: [0, .68, 1],
          ),
        ),
      ),
    ],
  );
}

class _Tiles extends StatelessWidget {
  const _Tiles();
  @override
  Widget build(BuildContext context) => LoadSample(
    'assets/tgs/emoji_u1f438.tgs',
    (comp) => Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          for (var y = 0; y < 3; y++)
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var x = 0; x < 5; x++)
                    Flexible(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: FastLottie(
                          composition: comp,
                          mode: vector,
                          excludeFromSemantics: true,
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

class _Flower extends StatelessWidget {
  const _Flower();
  static final flower = bloom();
  @override
  Widget build(BuildContext context) => FastLottie(
    composition: flower,
    mode: vector,
    repaintBoundary: true,
    excludeFromSemantics: true,
  );
}
